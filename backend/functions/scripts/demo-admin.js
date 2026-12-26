'use strict';
// Deliberately pin every connection to the local Auth emulator.
process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';
const {initializeApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {randomBytes} = require('node:crypto');
const auth = getAuth(initializeApp({projectId: 'demo-cleanfoodai'}));

async function seed() {
  const password = randomBytes(12).toString('base64url');
  const email = 'admin@example.test';
  let admin;
  try {
    admin = await auth.createUser({email, password, displayName: 'Quản trị viên', emailVerified: true});
  } catch (e) {
    if (e.code !== 'auth/email-already-exists') throw e;
    admin = await auth.getUserByEmail(email);
    if (!admin.customClaims?.admin) throw new Error('Email mẫu đã được sử dụng. Hãy khởi động lại Emulator trống.');
    await auth.updateUser(admin.uid, {password});
  }
  await auth.setCustomUserClaims(admin.uid, {admin: true});
  console.log('Firebase Emulator · '+email+' · Mật khẩu dùng thử '+password);
  if (process.argv.includes('--serve')) {
    console.log('http://127.0.0.1:5000/admin · Ctrl+C để dừng');
    setInterval(() => {}, 60000);
  }
}
seed().catch(e => {console.error(e.message); process.exitCode = 1;});
