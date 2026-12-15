import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'domain/models.dart';
import 'data/repository.dart';
import 'data/cloud.dart';
import 'data/reminders.dart';

final vm = ChangeNotifierProvider((ref) => JournalModel()..init());

class JournalModel extends ChangeNotifier with WidgetsBindingObserver {
  final Cloud cloud = Cloud();
  Database? database;
  late LocalJournal repo;
  Journal? data;
  Journal get j => data!;
  bool failed = false, syncing = false;
  String? syncError;
  String account = '';
  DateTime date = DateTime.now();
  Timer? timer;
  bool disposed = false;
  JournalModel() {
    WidgetsBinding.instance.addObserver(this);
  }
  Future<void> init() async {
    failed = false;
    if (data == null) notifyListeners();
    try {
      database ??= await openJournal();
      await cloud.init();
      await changeAccount(cloud.uid);
      timer ??= Timer.periodic(const Duration(seconds: 45), (_) => sync());
    } catch (e) {
      failed = true;
      if (!disposed) notifyListeners();
    }
  }

  Future<void> changeAccount(String user) async {
    data = null;
    account = user;
    syncError = null;
    if (!disposed) notifyListeners();
    repo = await LocalJournal.forUser(database!, user);
    await reload();
    if (data != null) {
      await reminders.restore(j.reminders);
    }
    unawaited(sync());
  }

  Future<void> reload() async {
    final current = repo;
    final result = await current.load();
    if (!disposed && current == repo) {
      data = result;
      notifyListeners();
    }
  }

  void selectDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  Future<void> save(Future<void> Function(JournalRepository) action) async {
    final current = repo;
    await action(current);
    if (current == repo) {
      await reload();
      unawaited(sync());
    }
  }

  Future<void> sync({bool force = false}) async {
    if (syncing ||
        data == null ||
        j.settings['sync'] != true ||
        account.isEmpty) {
      return;
    }
    final current = repo;
    syncing = true;
    notifyListeners();
    try {
      await cloud.sync(current, force: force);
      syncError = null;
    } catch (_) {
      syncError = 'Đang chờ kết nối hoặc xác thực. Dữ liệu vẫn còn trên máy.';
    } finally {
      syncing = false;
      if (!disposed && current == repo) {
        await reload();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && data != null) {
      unawaited(reminders.restore(j.reminders));
      unawaited(sync());
    }
  }

  @override
  void dispose() {
    disposed = true;
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
