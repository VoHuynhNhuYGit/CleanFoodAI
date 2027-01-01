'use strict';
// Operator-only CLI. No role assignment endpoint is exposed to clients.
const {initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
async function main() {
  const [projectId, uid, action] = process.argv.slice(2);
  if (!projectId || !uid || !['grant','revoke'].includes(action)) {
    throw new Error('node set-role.js PROJECT_ID UID grant|revoke');
  }
  if (process.env.FIREBASE_AUTH_EMULATOR_HOST || projectId.startsWith('demo-')) {
    throw new Error('Dùng demo-admin.js cho Firebase Emulator.');
  }
  const auth = getAuth(initializeApp({projectId}));
  const user = await auth.getUser(uid);
  const claims = {...user.customClaims};
  if (action === 'grant') {
    if (user.disabled || !user.emailVerified) throw new Error('Cần tài khoản đang mở với email đã xác minh.');
    claims.admin = true;
  } else {
    delete claims.admin;
  }
  await auth.setCustomUserClaims(uid, claims);
  console.log('Đã cập nhật quyền. Hãy đăng nhập lại.');
}
main().catch(e => {console.error(e.message); process.exitCode = 1;});
