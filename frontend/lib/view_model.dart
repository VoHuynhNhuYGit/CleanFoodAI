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
  final Cloud cloud;
  StreamSubscription<String>? _sessions;
  int _generation = 0;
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
  JournalModel({Cloud? service}) : cloud = service ?? Cloud() {
    WidgetsBinding.instance.addObserver(this);
  }
  Future<void> init() async {
    failed = false;
    if (data == null) notifyListeners();
    try {
      database ??= await openJournal();
      await cloud.init();
      if (disposed) return;
      if (cloud.active) {
        _sessions ??= cloud.accountChanges.listen((id) {
          if (!disposed && id != account && id == cloud.uid) {
            unawaited(changeAccount(id));
          }
        });
      }
      await changeAccount(cloud.uid);
      if (cloud.active) unawaited(refreshCatalog().catchError((_) => 0));
      if (!disposed) {
        timer ??= Timer.periodic(const Duration(seconds: 45), (_) => sync());
      }
    } catch (e) {
      failed = true;
      if (!disposed) notifyListeners();
    }
  }

  Future<int> refreshCatalog() async {
    final revision = await cloud.refreshCatalog(database!);
    if (!disposed && data != null) await reload();
    return revision;
  }

  Future<void> changeAccount(String user) async {
    final generation = ++_generation;
    data = null;
    account = user;
    cloud.admin = false;
    failed = false;
    date = DateTime.now();
    syncing = false;
    syncError = null;
    if (!disposed) notifyListeners();
    try {
      final next = await LocalJournal.forUser(database!, user);
      final journal = await next.load();
      if (disposed || generation != _generation) return;
      repo = next;
      data = journal;
      notifyListeners();
      unawaited(reminders.restore(journal.reminders));
      unawaited(sync());
      if (user.isNotEmpty) {
        await cloud.checkAdmin();
        if (!disposed && generation == _generation) notifyListeners();
      }
    } catch (_) {
      if (disposed || generation != _generation) return;
      failed = true;
      notifyListeners();
    }
  }

  Future<void> reload() async {
    final generation = _generation;
    final current = repo;
    final result = await current.load();
    if (!disposed && generation == _generation && current == repo) {
      data = result;
      notifyListeners();
    }
  }

  void selectDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  Future<void> save(Future<void> Function(JournalRepository) action) async {
    if (disposed ||
        data == null ||
        account != cloud.uid ||
        repo.account != account) {
      throw const Problem('Phiên đã thay đổi. Hãy mở lại hồ sơ.');
    }
    final generation = _generation;
    final current = repo;
    await action(current);
    if (!disposed && generation == _generation && current == repo) {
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
    final generation = _generation;
    final current = repo;
    syncing = true;
    notifyListeners();
    try {
      await cloud.sync(current, force: force);
      if (generation == _generation) syncError = null;
    } catch (_) {
      if (generation == _generation) {
        syncError = 'Đang chờ kết nối hoặc xác thực. Dữ liệu vẫn còn trên máy.';
      }
    } finally {
      if (!disposed && generation == _generation && current == repo) {
        syncing = false;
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
    _sessions?.cancel();
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
