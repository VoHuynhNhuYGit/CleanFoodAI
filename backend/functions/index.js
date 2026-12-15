'use strict';
const {onCall,HttpsError}=require('firebase-functions/v2/https');
const {initializeApp}=require('firebase-admin/app');
const {getFirestore,FieldValue}=require('firebase-admin/firestore');
const {getAuth}=require('firebase-admin/auth');
const {validate}=require('./validate');
const {createHash}=require('node:crypto');
initializeApp();
const db=getFirestore();
function owner(req){
 if(!req.auth)throw new HttpsError('unauthenticated','Đăng nhập lại.');
 return db.collection('users').doc(req.auth.uid);
}
exports.mutate=onCall(async req=>{
 const root=owner(req);
 if(!validate(req.data))throw new HttpsError('invalid-argument','Dữ liệu chưa hợp lệ.');
 const {id,key,value,base}=req.data;
 const [collection,entity]=key.split('_');
 const ref=root.collection(collection).doc(entity);
 const tomb=root.collection('tombstones').doc(key);
 const receipt=root.collection('mutationReceipts').doc(id);
 const hash=createHash('sha256').update(JSON.stringify(req.data)).digest('hex');
 return db.runTransaction(async t=>{
 const [user,r,live,dead]=await t.getAll(root,receipt,ref,tomb);
 if(!user.exists) {
   try { await getAuth().getUser(req.auth.uid); } catch { throw new HttpsError('unauthenticated','Tài khoản không còn hoạt động.'); }
 }
 if(user.get('deleting'))throw new HttpsError('failed-precondition','Đang xóa tài khoản.');
 if(r.exists){
 if(r.get('hash')!==hash)throw new HttpsError('invalid-argument','Yêu cầu đã thay đổi.');
 return {revision:r.get('revision')};
 }
 const revision=live.get('revision')??dead.get('revision')??0;
 if(revision!==base||(dead.exists&&value!==null&&collection==='meals'))return {conflict:true};
 const window=Math.floor(Date.now()/60000);
 const writes=user.get('window')===window?user.get('writes')||0:0;
 if(writes>=120)throw new HttpsError('resource-exhausted','Thử lại sau.');
 t.set(root,{window,writes:writes+1},{merge:true});
 const data={revision:revision+1,updatedAt:FieldValue.serverTimestamp()};
 if(value===null){t.delete(ref);t.set(tomb,{...data,deleted:true});}
 else{t.set(ref,{...data,value});t.delete(tomb);}
 t.create(receipt,{...data,hash});
 return {revision:revision+1};
 });
});
exports.eraseAccount=onCall({timeoutSeconds:300},async req=>{
 const root=owner(req);
 if(!req.auth.token.auth_time||Date.now()/1000-req.auth.token.auth_time>300)throw new HttpsError('unauthenticated','Vui lòng xác thực lại.');
 await root.set({deleting:true},{merge:true});
 for(const col of await root.listCollections())await db.recursiveDelete(col);
 if((await root.listCollections()).length)throw new HttpsError('internal','Chưa hoàn tất xóa.');
 await getAuth().deleteUser(req.auth.uid);
 await root.delete();
 return {deleted:true};
});
