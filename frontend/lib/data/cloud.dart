import 'dart:convert';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sqflite/sqflite.dart';
import '../domain/models.dart';
import 'repository.dart';

const emulator = bool.fromEnvironment('FIREBASE_EMULATOR');
const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _googleServerId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
const _googleIosId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

class Cloud {
  bool active = false;
  bool _authenticating = false;
  bool get googleAvailable =>
      active &&
      (kIsWeb ||
          (_googleServerId.isNotEmpty &&
              (defaultTargetPlatform == TargetPlatform.android ||
                  (defaultTargetPlatform == TargetPlatform.iOS &&
                      _googleIosId.isNotEmpty))));
  bool get usesGoogle =>
      active &&
      (auth.currentUser?.providerData.any(
            (provider) => provider.providerId == 'google.com',
          ) ??
          false);

  // The native SDK must be initialized only once, even across account changes.
  static final _googleReady = GoogleSignIn.instance.initialize(
    serverClientId: _googleServerId,
    clientId: defaultTargetPlatform == TargetPlatform.iOS ? _googleIosId : null,
  );
  FirebaseAuth get auth => FirebaseAuth.instance;
  late final Stream<User?> sessions = auth.authStateChanges();
  Stream<String> get accountChanges =>
      sessions.map((user) => user?.uid ?? '').distinct();
  FirebaseFirestore get db => FirebaseFirestore.instance;
  FirebaseFunctions get server => FirebaseFunctions.instance;
  String get uid => active ? auth.currentUser?.uid ?? '' : '';
  String get email => active ? auth.currentUser?.email ?? '' : '';
  bool admin = false;
  Future<bool> checkAdmin({bool refresh = false}) async {
    admin = false;
    if (uid.isEmpty) return false;
    final user = auth.currentUser!;
    try {
      final token = await user.getIdTokenResult(refresh);
      admin = uid == user.uid && token.claims?['admin'] == true;
    } catch (_) {
      return false;
    }
    return admin;
  }

  Future<Json> request(String method, [Json data = const {}]) async {
    if (uid.isEmpty) throw const Problem('Vui lòng đăng nhập lại.');
    try {
      final result = await server.httpsCallable(method).call(data);
      return Json.from(result.data);
    } on FirebaseFunctionsException catch (e) {
      throw Problem(switch (e.code) {
        'unauthenticated' ||
        'permission-denied' => 'Không có quyền truy cập. Hãy đăng nhập lại.',
        'aborted' => 'Danh mục vừa thay đổi. Hãy đóng và tải lại.',
        'failed-precondition' => 'Không thể thay đổi tài khoản này.',
        'invalid-argument' => 'Kiểm tra lại thông tin đã nhập.',
        _ => 'Chưa xác nhận được kết quả. Hãy tải lại và kiểm tra kết nối.',
      });
    }
  }

  Future<int> refreshCatalog(Database local) async {
    final doc = await db
        .doc('public/catalog')
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return 0;
    await applyCatalog(local, doc.data()!);
    return doc.get('revision') as int;
  }

  Future<void> init() async {
    if (active || (!emulator && project.isEmpty)) return;
    try {
      const host = String.fromEnvironment(
        'EMULATOR_HOST',
        defaultValue: '127.0.0.1',
      );
      final id = emulator ? 'demo-cleanfoodai' : project;
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: FirebaseOptions(
            projectId: id,
            authDomain: '$id.firebaseapp.com',
            apiKey: emulator
                ? 'demo-key'
                : const String.fromEnvironment('FIREBASE_API_KEY'),
            appId: emulator
                ? '1:123456789:web:abc123'
                : const String.fromEnvironment('FIREBASE_APP_ID'),
            messagingSenderId: emulator
                ? '123456789'
                : const String.fromEnvironment('FIREBASE_SENDER_ID'),
          ),
        );
      }
      db.settings = const Settings(persistenceEnabled: false);
      if (emulator) {
        await auth.useAuthEmulator(host, 9099, automaticHostMapping: false);
        db.useFirestoreEmulator(host, 8080, automaticHostMapping: false);
        server.useFunctionsEmulator(host, 5001, automaticHostMapping: false);
      }
      await auth.authStateChanges().first;
      active = true;
    } catch (_) {
      active = false;
    }
  }

  Future<void> _authenticate(Future<void> Function() action) async {
    if (!active) {
      throw const Problem('Cần cấu hình Firebase để sử dụng tài khoản.');
    }
    if (_authenticating) {
      throw const Problem('Đang xác thực. Vui lòng chờ.');
    }
    _authenticating = true;
    try {
      await action();
    } finally {
      _authenticating = false;
    }
  }

  Future<void> signInWithGoogle() => _authenticate(() => _googleAuth());

  Future<void> _googleAuth({User? reauthenticate}) async {
    if (!googleAvailable) {
      throw const Problem('Chưa cấu hình đăng nhập Google trên thiết bị này.');
    }
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});
        if (reauthenticate == null) {
          await auth.signInWithPopup(provider);
        } else {
          await reauthenticate.reauthenticateWithPopup(provider);
        }
      } else {
        await _googleReady;
        final account = await GoogleSignIn.instance.authenticate();
        final token = account.authentication.idToken;
        if (token == null) {
          throw const Problem('Chưa xác minh được tài khoản Google.');
        }
        final credential = GoogleAuthProvider.credential(idToken: token);
        if (reauthenticate == null) {
          await auth.signInWithCredential(credential);
        } else {
          await reauthenticate.reauthenticateWithCredential(credential);
        }
      }
    } on GoogleSignInException catch (e) {
      throw Problem(switch (e.code) {
        GoogleSignInExceptionCode.canceled => 'Đã hủy xác thực Google.',
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError =>
          'Cấu hình đăng nhập Google trên thiết bị chưa hợp lệ.',
        _ => 'Không thể mở Google. Hãy thử lại.',
      });
    } on FirebaseAuthException catch (e) {
      throw Problem(switch (e.code) {
        'popup-closed-by-user' ||
        'cancelled-popup-request' => 'Đã hủy xác thực Google.',
        'popup-blocked' =>
          'Hãy cho phép cửa sổ bật lên trên trang này rồi thử lại.',
        'unauthorized-domain' =>
          'Tên miền này chưa được phép đăng nhập Google.',
        'operation-not-allowed' => 'Dự án chưa bật đăng nhập Google.',
        'account-exists-with-different-credential' =>
          'Email này đã đăng ký bằng phương thức khác. Hãy đăng nhập theo cách cũ.',
        'user-mismatch' => 'Hãy chọn đúng tài khoản Google đang đăng nhập.',
        'user-disabled' => 'Tài khoản đã bị khóa.',
        'network-request-failed' => 'Kiểm tra kết nối mạng rồi thử lại.',
        _ => 'Chưa xác thực được với Google. Hãy thử lại.',
      });
    }
  }

  Future<void> logIn(int mode, String email, String pass) =>
      _authenticate(() async {
        try {
          if (mode == 2) {
            await auth.sendPasswordResetEmail(email: email);
            return;
          }
          if (mode == 1) {
            await auth.createUserWithEmailAndPassword(
              email: email,
              password: pass,
            );
          } else {
            await auth.signInWithEmailAndPassword(email: email, password: pass);
          }
        } on FirebaseAuthException catch (e) {
          throw Problem(switch (e.code) {
            'invalid-email' => 'Email chưa hợp lệ.',
            'weak-password' => 'Hãy chọn mật khẩu mạnh hơn.',
            'email-already-in-use' =>
              'Email này đã có tài khoản. Hãy đăng nhập hoặc đặt lại mật khẩu.',
            'too-many-requests' => 'Bạn đã thử quá nhiều lần. Hãy thử lại sau.',
            'network-request-failed' => 'Kiểm tra kết nối mạng rồi thử lại.',
            _ => 'Chưa xác thực được. Kiểm tra email và mật khẩu.',
          });
        }
      });

  Future<void> logout() async {
    try {
      if (!kIsWeb && googleAvailable && usesGoogle) {
        await _googleReady;
        await GoogleSignIn.instance.signOut();
      }
    } on GoogleSignInException {
      // A native session cleanup failure must not keep Firebase signed in.
    } finally {
      await auth.signOut();
    }
  }

  Future<void> erase(String password) async {
    final user = auth.currentUser!;
    if (usesGoogle) {
      await _authenticate(() => _googleAuth(reauthenticate: user));
    } else {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    }
    if (uid != user.uid) throw const Problem('Phiên đăng nhập đã thay đổi.');
    await server.httpsCallable('eraseAccount').call();
    await logout();
  }

  Future<void> enable(LocalJournal r, Journal j) async {
    if (uid != r.account || uid.isEmpty || j.profile != r.profile) {
      throw const Problem('Vui lòng đăng nhập lại.');
    }
    await r.db.transaction((t) async {
      final prefs = await r.prefs(t);
      await t.update(
        'settings',
        {
          'data': jsonEncode({...prefs, 'sync': true}),
          'updated_at': now,
        },
        where: 'profile_id=?',
        whereArgs: [r.profile],
      );
      final existing = {
        for (final row in await r.mine(t, 'sync_outbox')) row['entity'],
      };
      Future<void> add(String key, Json payload) async {
        if (!existing.contains(key)) {
          await r.queue(t, key, payload, force: true);
        }
      }

      for (final f in j.foods.where((f) => f.category == 'Tự nhập')) {
        await add('customFoods_${f.id}', f.json);
      }
      for (final m in j.meals) {
        await add('meals_${m.id}', r.cloudMeal(m));
      }
      for (final menu in j.menus) {
        await add('menus_${menu.id}', menu.json);
      }
      for (final g in j.goals.entries) {
        await add('goals_${g.key}', {'values': g.value?.values});
      }
      for (final f in j.favorites) {
        await add('favorites_$f', {'id': f});
      }
      if (prefs.containsKey('name') || prefs.containsKey('dark')) {
        await add('settings_preferences', {
          'name': prefs['name'] ?? '',
          'dark': prefs['dark'] ?? false,
        });
      }
    });
  }

  Future<void> sync(LocalJournal r, {bool force = false}) async {
    final owner = r.account;
    Future<bool> allowed() async =>
        owner.isNotEmpty &&
        (await r.prefs(r.db))['sync'] == true &&
        uid == owner;
    if (!await allowed()) return;
    final rows = await r.mine(r.db, 'sync_outbox', orderBy: 'created_at');
    for (final row in rows) {
      if (!await allowed()) return;
      final tries = row['attempts'] as int;
      if (row['status'] == 'conflict' ||
          !force &&
              (tries >= 5 ||
                  now <
                      (row['created_at'] as int) +
                          (tries == 0 ? 0 : 5000 * (1 << tries)))) {
        continue;
      }
      try {
        final result = await server.httpsCallable('mutate').call({
          'owner': owner,
          'id': row['id'],
          'key': row['entity'],
          'base': row['base_revision'],
          'value': row['payload'] == null ? null : decode(row['payload']),
        });
        if (!await allowed()) return;
        await r.db.transaction((t) async {
          final key = row['entity'] as String;
          if (result.data['conflict'] == true) {
            await t.update(
              'sync_outbox',
              {'status': 'conflict'},
              where: 'entity=? AND profile_id=?',
              whereArgs: [key, r.profile],
            );
            return;
          }
          final version = result.data['revision'] as int;
          await mark(t, r, key, version, row['payload'] == null);
          await t.delete(
            'sync_outbox',
            where: 'id=? AND profile_id=?',
            whereArgs: [row['id'], r.profile],
          );
          await t.update(
            'sync_outbox',
            {'base_revision': version},
            where: 'profile_id=? AND entity=?',
            whereArgs: [r.profile, key],
          );
        });
      } catch (e) {
        final permanent =
            e is FirebaseFunctionsException &&
            [
              'invalid-argument',
              'permission-denied',
              'unauthenticated',
            ].contains(e.code);
        await r.db.update(
          'sync_outbox',
          {
            'attempts': permanent ? 5 : tries + 1,
            'created_at': now,
            'status': 'failed',
          },
          where: 'id=?',
          whereArgs: [row['id']],
        );
        rethrow;
      }
    }
    for (final collection in [
      'customFoods',
      'meals',
      'menus',
      'goals',
      'favorites',
      'settings',
      'tombstones',
    ]) {
      if (!await allowed()) return;
      final docs = await db
          .collection('users')
          .doc(owner)
          .collection(collection)
          .get(const GetOptions(source: Source.server));
      if (!await allowed()) return;
      for (final doc in docs.docs) {
        final key = collection == 'tombstones'
            ? doc.id
            : '${collection}_${doc.id}';
        await reconcile(r, key, doc.data());
      }
    }
  }

  Future<void> resolve(LocalJournal r, RowData row, bool local) async {
    if (uid != r.account) throw const Problem('Sai tài khoản.');
    final key = row['entity'] as String;
    final root = db.collection('users').doc(uid);
    final parts = key.split('_');
    const opts = GetOptions(source: Source.server);
    final data =
        (await root.collection(parts.first).doc(parts.last).get(opts)).data() ??
        (await root.collection('tombstones').doc(key).get(opts)).data();
    if (data == null || uid != r.account) {
      throw const Problem('Chưa lấy được phiên bản mới nhất.');
    }
    if (local &&
        data['deleted'] == true &&
        ['meals', 'menus'].contains(parts.first)) {
      throw const Problem(
        'Bản trên đám mây đã bị xóa. Chọn bản đám mây để xác nhận.',
      );
    }
    await reconcile(r, key, data, keep: local, expected: row['id'] as String);
  }
}

Future<void> mark(
  DatabaseExecutor t,
  LocalJournal r,
  String key,
  int revision,
  bool deleted,
) async {
  final values = {'profile_id': r.profile, 'entity': key, 'revision': revision};
  await t.insert(
    'revisions',
    values,
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
  if (deleted) {
    await t.insert(
      'tombstones',
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

Future<void> reconcile(
  LocalJournal r,
  String key,
  Json remote, {
  bool? keep,
  String? expected,
}) => r.db.transaction((t) async {
  final args = [r.profile, key];
  const where = 'profile_id=? AND entity=?';
  final prior =
      (await t.query(
            'revisions',
            where: where,
            whereArgs: args,
          )).firstOrNull?['revision']
          as int? ??
      0;
  final version = remote['revision'] as int;
  if (version <= prior && keep == null) return;
  final pending = (await t.query(
    'sync_outbox',
    where: where,
    whereArgs: args,
  )).firstOrNull;
  if (expected != null && pending?['id'] != expected) {
    throw const Problem('Bản trên máy vừa thay đổi.');
  }
  if (pending != null && keep == null) {
    await t.update(
      'sync_outbox',
      {'status': 'conflict'},
      where: where,
      whereArgs: args,
    );
    return;
  }
  if (keep == true) {
    await t.update(
      'sync_outbox',
      {
        'id': uid(),
        'base_revision': version,
        'attempts': 0,
        'status': 'pending',
      },
      where: where,
      whereArgs: args,
    );
    await mark(t, r, key, version, false);
    return;
  }
  if (keep == false) {
    await t.delete('sync_outbox', where: where, whereArgs: args);
  }
  final id = key.split('_').last;
  final value = remote['value'] == null ? null : Json.from(remote['value']);
  switch (key.split('_').first) {
    case 'meals':
      if (value == null) {
        await t.delete(
          'meals',
          where: 'id=? AND profile_id=?',
          whereArgs: [id, r.profile],
        );
      } else {
        await r.writeMeal(t, Meal.from(value), remote: true);
      }
    case 'favorites':
      // Old accounts may still reference a food removed from the catalog.
      if (value != null && !await r.hasFood(t, id)) return;
      await r.applyFavorite(t, id, value != null);
    case 'menus':
      await r.applyMenu(t, id, value == null ? null : FoodMenu.from(value));
    case 'customFoods':
      if (value != null) await putFood(t, Food.from(value), r.profile);
    case 'goals':
      await r.applyGoal(
        t,
        id,
        value?['values'] == null ? null : Nutrition.from(value!['values']),
      );
    case 'settings':
      if (value != null) {
        final s = await r.prefs(t)
          ..addAll(value);
        await t.update(
          'settings',
          {'data': jsonEncode(s), 'updated_at': now},
          where: 'profile_id=?',
          whereArgs: [r.profile],
        );
      }
  }
  await mark(t, r, key, version, value == null);
});
