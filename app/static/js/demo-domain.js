(function(root,factory){const api=factory();if(typeof module==="object"&&module.exports)module.exports=api;root.FinControlDemoDomain=api;})(typeof globalThis!=="undefined"?globalThis:this,function(){
"use strict";
const KEY="fincontrol.demo.transactions.v1";
function createDemoTransactions(year,month){return [
{id:"demo-1",year,month,item:"Nómina",type:"income",category:"Salario",amount:2450,date:new Date(year,month-1,1).toISOString()},
{id:"demo-2",year,month,item:"Alquiler",type:"expense",category:"Hogar",amount:850,date:new Date(year,month-1,3).toISOString()},
{id:"demo-3",year,month,item:"Compra semanal",type:"expense",category:"Alimentación",amount:126.4,date:new Date(year,month-1,8).toISOString()},
{id:"demo-4",year,month,item:"Electricidad",type:"expense",category:"Hogar",amount:48.75,date:new Date(year,month-1,12).toISOString()},
{id:"demo-5",year,month,item:"Ahorro mensual",type:"expense",category:"Ahorro",amount:300,date:new Date(year,month-1,15).toISOString()}
];}
function calculateSummary(transactions){const income=transactions.filter(t=>t.type==="income").reduce((n,t)=>n+Number(t.amount||0),0);const expenses=transactions.filter(t=>t.type!=="income").reduce((n,t)=>n+Number(t.amount||0),0);return {income,expenses,balance:income-expenses,incomeCount:transactions.filter(t=>t.type==="income").length,expenseCount:transactions.filter(t=>t.type!=="income").length};}
function saveTransactions(storage,transactions){storage.setItem(KEY,JSON.stringify(transactions));return transactions;}
function loadTransactions(storage,year,month){const raw=storage.getItem(KEY);if(raw){try{const data=JSON.parse(raw);if(Array.isArray(data))return data;}catch(_){}}const initial=createDemoTransactions(year,month);saveTransactions(storage,initial);return initial;}
return {KEY,createDemoTransactions,calculateSummary,saveTransactions,loadTransactions};
});
