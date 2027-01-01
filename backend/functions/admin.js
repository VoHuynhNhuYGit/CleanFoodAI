'use strict';
const {onCall, HttpsError} = require('firebase-functions/v2/https');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore, FieldValue} = require('firebase-admin/firestore');
const {validFood} = require('./validate');

const db = getFirestore();
const catalog = db.doc('public/catalog');
const invalid = () => { throw new HttpsError('invalid-argument', 'Dữ liệu không hợp lệ.'); };
const label = s => typeof s === 'string' && s.trim() && s.length <= 128;
const isoTime = value => value ? new Date(value).toISOString() : null;

function privileged(handler) {
  return onCall(async req => {
    if (!req.auth) throw new HttpsError('unauthenticated', 'Hãy đăng nhập.');
    const deny = () => { throw new HttpsError('permission-denied', 'Cần quyền quản trị.'); };
    if (req.auth.token.admin !== true) deny();
    // Recheck current claims so removing a role takes effect even with an old token.
    const actor = await getAuth().getUser(req.auth.uid);
    if (actor.disabled || actor.customClaims?.admin !== true) deny();
    return handler(req.data ?? {}, actor.uid);
  });
}

exports.adminUsers = privileged(async ({query = '', status = 'all', page = 0}) => {
  if (typeof query !== 'string' || query.length > 128 ||
      !['all', 'enabled', 'disabled', 'admin'].includes(status) ||
      !Number.isSafeInteger(page) || page < 0) invalid();
  const term = query.trim().toLowerCase();
  let token, total = 0, disabled = 0, matched = 0;
  const users = [];
  // Auth has no substring search. Return only the requested slice to the client.
  do {
    const batch = await getAuth().listUsers(1000, token);
    token = batch.pageToken;
    for (const user of batch.users) {
      total++;
      if (user.disabled) disabled++;
      const admin = user.customClaims?.admin === true;
      if ((status === 'enabled' && user.disabled) || (status === 'disabled' && !user.disabled) ||
          (status === 'admin' && !admin)) continue;
      const {uid, email = '', displayName = '', metadata} = user;
      if (![uid, email, displayName].some(s => s.toLowerCase().includes(term))) continue;
      if (Math.floor(matched++ / 10) !== page) continue;
      users.push({uid, email, displayName, admin, disabled: user.disabled,
        verified: user.emailVerified, created: isoTime(metadata.creationTime),
        last: isoTime(metadata.lastSignInTime)});
    }
  } while (token);
  return {users, total, disabled, matched};
});

exports.adminSetDisabled = privileged(async ({uid, disabled}, actor) => {
  if (!label(uid) || uid.includes('/') || typeof disabled !== 'boolean') invalid();
  const auth = getAuth();
  const target = await auth.getUser(uid);
  if (actor === uid || target.customClaims?.admin === true) {
    throw new HttpsError('failed-precondition', 'Không thể khóa quản trị viên.');
  }
  const root = db.collection('users').doc(uid);
  // Block Firestore reads from existing sessions before disabling new logins.
  if (disabled) await root.set({blocked: true}, {merge: true});
  try {
    await auth.updateUser(uid, {disabled});
    if (disabled) await auth.revokeRefreshTokens(uid);
  } finally {
    // Reconcile even if Auth returned an error after applying the change.
    const current = await auth.getUser(uid);
    await root.set({blocked: current.disabled}, {merge: true});
  }
  return {disabled: (await auth.getUser(uid)).disabled};
});

exports.adminStats = privileged(async () => {
  const meals = db.collectionGroup('meals');
  const [all, scanned, reports] = await Promise.all([
    meals.count().get(),
    meals.where('hasScan', '==', true).count().get(),
    db.collectionGroup('aiReports').count().get(),
  ]);
  return {meals: all.data().count, scanned: scanned.data().count, reports: reports.data().count};
});

exports.adminReports = privileged(async () => {
  const data = await db.collectionGroup('aiReports').orderBy('sent', 'desc').limit(100).get();
  return {reports: data.docs.map(doc => {
    const {prediction, correction, model, sent} = doc.data();
    return {prediction, correction, model, sent};
  })};
});

// One optional, replaceable report per account. Account deletion removes it too.
exports.reportPrediction = onCall(async ({auth, data}) => {
  if (!auth) throw new HttpsError('unauthenticated', 'Hãy đăng nhập.');
  if ((await getAuth().getUser(auth.uid)).disabled) {
    throw new HttpsError('permission-denied', 'Tài khoản tạm ngưng.');
  }
  const root = db.collection('users').doc(auth.uid);
  const ref = root.collection('aiReports').doc('latest');
  await db.runTransaction(async t => {
    const user = await t.get(root);
    if (user.get('blocked') || user.get('deleting')) throw new HttpsError('permission-denied', 'Tài khoản tạm ngưng.');
    if (data?.withdraw === true) {
      t.delete(ref);
      return;
    }
    const {prediction, correction, model} = data ?? {};
    if (![prediction, correction, model].every(label) || prediction === correction ||
        Object.keys(data).length !== 3) invalid();
    t.set(ref, {prediction, correction, model, sent: Date.now()});
  });
  return {ok: true};
});

exports.adminPublishFood = privileged(async ({id, food, revision}) => {
  if (typeof id !== 'string' || !/^(?:\d{6,7}|[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12})$/.test(id) ||
      !Number.isSafeInteger(revision)) invalid();
  if (food !== null && (!validFood(food) || food.id !== id || !label(food.category) ||
      food.category.trim() === 'Tự nhập' || !label(food.source) ||
      !food.values.some(v => v !== null) ||
      food.values.some((v, i) => v !== null && v > (i === 0 ? 1000 : 100)))) invalid();
  return db.runTransaction(async t => {
    const snapshot = await t.get(catalog);
    if ((snapshot.get('revision') ?? 0) !== revision) {
      throw new HttpsError('aborted', 'Danh mục vừa thay đổi. Hãy tải lại.');
    }
    const changes = {...snapshot.get('changes'), [id]: food};
    if (Buffer.byteLength(JSON.stringify(changes)) > 700000) {
      throw new HttpsError('resource-exhausted', 'Danh mục đã đầy.');
    }
    t.set(catalog, {changes, revision: revision + 1, updatedAt: FieldValue.serverTimestamp()});
    return {revision: revision + 1};
  });
});
