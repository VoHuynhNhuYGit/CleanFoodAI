'use strict';
const test=require('node:test');
const assert=require('node:assert/strict');
const {randomUUID}=require('node:crypto');
const {initializeTestEnvironment,assertSucceeds,assertFails}=require('@firebase/rules-unit-testing');
const {doc,getDoc,setDoc,deleteDoc}=require('firebase/firestore');
const {validate}=require('../validate');
function menuMutation(){
 const id=randomUUID();
 const food={id:randomUUID(),name:'Bún',category:'Tự nhập',prep:'',icon:'',source:'Tự nhập',values:[100,2,12,1]};
 return {id:randomUUID(),key:'menus_'+id,base:0,value:{id,name:'Bữa sáng',date:'2027-02-05',dishes:[{type:'breakfast',food,grams:150}]}};
}
test('named menus and plans validate dates, portions and fields',()=>{
 const p=menuMutation();
 assert.ok(validate(p));
 const change=patch=>validate({...p,value:{...p.value,...patch}});
 assert.ok(change({date:null}));
 for(const patch of [{date:'2027-02-29'},{name:' '},{dishes:[]},{dishes:[{...p.value.dishes[0],grams:0}]},{photo:'x'}])assert.ok(!change(patch));
});
test('schema',()=>{
 const goal={id:randomUUID(),key:'goals_2026-02-03',base:0,value:{values:[1800,null,null,40]}};
 assert.ok(validate(goal));
 assert.ok(!validate({...goal,value:{values:[-1,0,null,null]}}));
 assert.ok(!validate({...goal,value:{photo:'a'}}));
 assert.ok(!validate({...goal,key:'settings_preferences'}));
});
test('owner, guest, cross profile, write access',async()=>{
 const env=await initializeTestEnvironment({projectId:'demo-cleanfoodai'});
 try{
 const path='users/a/meals/meal';
 await env.withSecurityRulesDisabled(async ctx=>{
   const store=ctx.firestore();
   await setDoc(doc(store,'users/a'),{blocked:false});
   await setDoc(doc(store,path),{revision:1});
 });
 const a=env.authenticatedContext('a').firestore(), b=env.authenticatedContext('b').firestore();
 await assertSucceeds(getDoc(doc(a,path)));
 await assertSucceeds(getDoc(doc(a,'users/a/menus/plan')));
 await assertFails(getDoc(doc(b,'users/a/menus/plan')));
 await assertFails(setDoc(doc(a,'users/a/menus/plan'),{}));
 await assertFails(setDoc(doc(a,path),{revision:2}));
 await assertFails(getDoc(doc(b,path)));
 await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(),path)));
 await assertSucceeds(getDoc(doc(env.unauthenticatedContext().firestore(),'public/catalog')));
 await assertFails(setDoc(doc(a,'public/catalog'),{revision:1}));
 await assertFails(getDoc(doc(a,'users/a/aiReports/latest')));
 await env.withSecurityRulesDisabled(async ctx=>setDoc(doc(ctx.firestore(),'users/a'),{blocked:true}));
 await assertFails(getDoc(doc(a,path)));
 await env.withSecurityRulesDisabled(async ctx=>{
   const store=ctx.firestore();
   await deleteDoc(doc(store,path));
   await deleteDoc(doc(store,'users/a'));
 });
 }finally{await env.cleanup();}
});
test('account, sync, conflict, deletion and retry',async()=>{
 const response=await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email:randomUUID()+'@example.org',password:randomUUID(),returnSecureToken:true})});
 const session=await response.json();
 assert.ok(session.idToken);
 async function call(name,data){
 const res=await fetch('http://127.0.0.1:5001/demo-cleanfoodai/us-central1/'+name,{method:'POST',headers:{'Content-Type':'application/json',Authorization:'Bearer '+session.idToken},body:JSON.stringify({data})});
 const json=await res.json();
 assert.ok(res.ok,JSON.stringify(json.error));return json.result;
 }
 const p={id:randomUUID(),key:'favorites_168935',base:0,value:{id:'168935'}};
 const menu=menuMutation();
 await assert.rejects(call('mutate',{...menu,owner:'another-user'}),/PERMISSION_DENIED/);
 assert.equal((await call('mutate',{...menu,owner:session.localId})).revision,1);
 assert.equal((await call('mutate',{...menu,id:randomUUID(),base:1,value:null})).revision,2);
 assert.equal((await call('mutate',{...menu,id:randomUUID(),base:2})).conflict,true);
 assert.equal((await call('mutate',p)).revision,1);
 assert.equal((await call('mutate',p)).revision,1);
 assert.equal((await call('mutate',{...p,id:randomUUID()})).conflict,true);
 assert.equal((await call('mutate',{...p,id:randomUUID(),value:null,base:1})).revision,2);
 assert.equal((await call('mutate',p)).revision,1);
 assert.equal((await call('eraseAccount',{})).deleted,true);
 const admin=require('firebase-admin');
 const app=admin.initializeApp({projectId:'demo-cleanfoodai'});
 try {
   const root=admin.firestore().collection('users').doc(session.localId);
   assert.equal((await root.get()).exists,false);
   assert.equal((await root.listCollections()).length,0);
   await assert.rejects(admin.auth().getUser(session.localId),{code:'auth/user-not-found'});
 }finally{await app.delete();}
});
