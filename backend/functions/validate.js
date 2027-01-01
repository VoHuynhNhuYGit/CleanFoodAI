'use strict';
const uuid=x=>typeof x==='string'&&/^[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}$/.test(x);
const foodId=x=>uuid(x)||(typeof x==='string'&&/^\d{6,7}$/.test(x));
const str=(s,max=128)=>typeof s==='string'&&s.length<=max;
const fields=(v,keys)=>v&&typeof v==='object'&&!Array.isArray(v)&&Object.keys(v).sort().join(' ')===keys.split(' ').sort().join(' ');
const values=(a,min)=>Array.isArray(a)&&a.length===4&&a.every(n=>n===null||Number.isFinite(n)&&n>=min);
const food=f=>fields(f,'id name category prep icon source values')&&foodId(f.id)&&str(f.name)&&!!f.name.trim()&&str(f.category)&&str(f.prep,256)&&str(f.icon,16)&&str(f.source)&&!!f.source&&values(f.values,0);
const entry=e=>fields(e,'id op grams food method')&&uuid(e.id)&&uuid(e.op)&&Number.isFinite(e.grams)&&e.grams>0&&['scan','manual','library'].includes(e.method)&&food(e.food)&&e.food.values.every(v=>v===null||Number.isFinite(e.grams*v));
exports.validFood=food;
const calendarDay=s=>str(s,10)&&/^\d{4}-\d{2}-\d{2}$/.test(s)&&Number.isFinite(Date.parse(s))&&new Date(s).toISOString().startsWith(s);
const dish=d=>fields(d,'type food grams')&&['breakfast','lunch','dinner','snack'].includes(d.type)
 &&Number.isFinite(d.grams)&&d.grams>0&&food(d.food)
 &&d.food.values.every(v=>v===null||Number.isFinite(v*d.grams));
exports.validate=data=>{
 if(!fields(data,'id key base value')||!uuid(data.id)||!Number.isSafeInteger(data.base)||data.base<0||!str(data.key)||JSON.stringify(data).length>200000)return false;
 const [type,id,...tail]=data.key.split('_');
 if(!id||tail.length)return false;
 const v=data.value;
 switch(type){
 case 'menus':return uuid(id)&&(v===null||fields(v,'id name date dishes')&&v.id===id
   &&str(v.name,100)&&!!v.name.trim()&&(v.date===null||calendarDay(v.date))
   &&Array.isArray(v.dishes)&&v.dishes.length>0&&v.dishes.every(dish));
 case 'meals':return uuid(id)&&(v===null||fields(v,'id type note utc offset items')&&v.id===id&&['breakfast','lunch','dinner','snack'].includes(v.type)&&str(v.note,300)&&Number.isSafeInteger(v.utc)&&Math.abs(v.utc)<8e12&&Number.isInteger(v.offset)&&Math.abs(v.offset)<=840&&Array.isArray(v.items)&&v.items.length>0&&v.items.every(entry)&&new Set(v.items.map(e=>e.id)).size===v.items.length&&new Set(v.items.map(e=>e.op)).size===v.items.length);
 case 'customFoods':return uuid(id)&&food(v)&&v.id===id&&v.category==='Tự nhập';
 case 'goals':return calendarDay(id)&&fields(v,'values')&&(v.values===null||values(v.values,Number.MIN_VALUE)&&v.values.some(n=>n!==null));
 case 'favorites':return foodId(id)&&(v===null||fields(v,'id')&&v.id===id);
 case 'settings':return id==='preferences'&&fields(v,'name dark')&&str(v.name,64)&&typeof v.dark==='boolean';
 default:return false;
 }
};
