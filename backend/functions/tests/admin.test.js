'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {randomUUID} = require('node:crypto');
const {initializeApp, deleteApp} = require('firebase-admin/app');
const {getAuth} = require('firebase-admin/auth');
const {getFirestore} = require('firebase-admin/firestore');

async function call(name, data, token) {
  const headers = {'Content-Type': 'application/json'};
  if (token) headers.Authorization = 'Bearer ' + token;
  const res = await fetch('http://127.0.0.1:5001/demo-cleanfoodai/us-central1/' + name,
    {method:'POST', headers, body:JSON.stringify({data})});
  const json = await res.json();
  return json.error?.status ?? json.result;
}

test('admin permissions, status, catalog and voluntary reports', async t => {
  assert.ok(process.env.FIREBASE_AUTH_EMULATOR_HOST && process.env.FIRESTORE_EMULATOR_HOST);
  const app = initializeApp({projectId:'demo-cleanfoodai'});
  const auth = getAuth(app);
  const db = getFirestore(app);
  async function account(admin) {
    const email = randomUUID()+'@example.test', password = randomUUID();
    const {uid} = await auth.createUser({email, password});
    if (admin) await auth.setCustomUserClaims(uid, {admin:true});
    const res = await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-key',
      {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:true})});
    const {idToken} = await res.json();
    assert.ok(idToken);
    return {uid, email, token:idToken};
  }
  const user = await account(false), admin = await account(true), other = await account(true);
  t.after(async () => {
    for (const person of [user,admin,other]) {
      await db.recursiveDelete(db.doc('users/'+person.uid));
      await auth.deleteUser(person.uid);
    }
    await deleteApp(app);
  });
  const run = (name, data = {}) => call(name, data, admin.token);
  assert.equal(await call('adminUsers', {}), 'UNAUTHENTICATED');
  for (const name of ['adminUsers','adminStats','adminSetDisabled','adminPublishFood','adminReports']) {
    assert.equal(await call(name, {admin:true}, user.token), 'PERMISSION_DENIED');
  }
  const result = await run('adminUsers', {query:user.email.toUpperCase()});
  assert.equal(result.matched, 1);
  assert.equal(result.users[0].uid, user.uid);
  assert.match(result.users[0].created, /^\d{4}-\d\d-\d\dT/);
  assert.match(result.users[0].last, /^\d{4}-\d\d-\d\dT/);
  assert.ok(!('passwordHash' in result.users[0]));
  for (const uid of [admin.uid, other.uid]) {
    assert.equal(await run('adminSetDisabled', {uid,disabled:true}), 'FAILED_PRECONDITION');
  }
  const set = disabled => run('adminSetDisabled', {uid:user.uid, disabled});
  assert.equal(await set('false'), 'INVALID_ARGUMENT');
  assert.equal((await set(true)).disabled, true);
  assert.ok((await auth.getUser(user.uid)).disabled);
  const change = {id:randomUUID(),key:'favorites_168935',base:0,value:{id:'168935'}};
  assert.equal(await call('reportPrediction',{withdraw:true},user.token),'PERMISSION_DENIED');
  assert.equal(await call('mutate',change,user.token),'PERMISSION_DENIED');
  assert.equal((await set(false)).disabled,false);
  assert.equal((await call('mutate',change,user.token)).revision,1);
  const report = {prediction:'Bún',correction:'Phở',model:'v1'};
  assert.equal(await call('reportPrediction',{...report,photo:'x'},user.token),'INVALID_ARGUMENT');
  assert.ok((await call('reportPrediction',report,user.token)).ok);
  assert.equal((await run('adminStats')).reports,1);
  const feedback = (await run('adminReports')).reports[0];
  assert.equal(feedback.correction,'Phở');
  assert.ok(!('uid' in feedback));
  assert.ok((await call('reportPrediction',{withdraw:true},user.token)).ok);
  assert.equal((await run('adminStats')).reports,0);
  const id = randomUUID();
  const food = {id,name:'Món thử',category:'Món chính',prep:'',source:'Test',icon:'🍚',values:[100,5,null,2]};
  const publish = (revision,food) => run('adminPublishFood',{id,food,revision});
  const base = (await db.doc('public/catalog').get()).get('revision') ?? 0;
  assert.equal(await publish(base,{...food,values:[-1,2,3,4]}),'INVALID_ARGUMENT');
  assert.equal((await publish(base,food)).revision,base+1);
  assert.equal(await publish(base,null),'ABORTED');
  assert.equal((await publish(base+1,null)).revision,base+2);
  assert.equal((await db.doc('public/catalog').get()).get('changes')[id],null);
  await auth.setCustomUserClaims(admin.uid,{});
  assert.equal(await run('adminUsers'),'PERMISSION_DENIED');
});
