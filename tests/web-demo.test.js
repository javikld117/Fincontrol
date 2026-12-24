const test=require("node:test");
const assert=require("node:assert/strict");
const domain=require("../app/static/js/demo-domain.js");
function storage(){const data=new Map();return {getItem:key=>data.has(key)?data.get(key):null,setItem:(key,value)=>data.set(key,String(value))};}
test("calcula ingresos, gastos y saldo con datos demo",()=>{const tx=domain.createDemoTransactions(2025,5);const summary=domain.calculateSummary(tx);assert.equal(summary.income,2450);assert.equal(summary.expenses,1325.15);assert.equal(summary.balance,1124.85);assert.equal(summary.incomeCount,1);assert.equal(summary.expenseCount,4);});
test("el movimiento añadido modifica ingresos y saldo",()=>{const tx=domain.createDemoTransactions(2025,5);tx.push({type:"income",amount:100,item:"Reembolso"});const summary=domain.calculateSummary(tx);assert.equal(summary.income,2550);assert.equal(summary.balance,1224.85);});
test("guarda y carga movimientos localmente sin perder datos",()=>{const store=storage();const first=domain.createDemoTransactions(2025,5);first.push({id:"extra",type:"expense",amount:9.99,item:"Café"});domain.saveTransactions(store,first);const loaded=domain.loadTransactions(store,2025,6);assert.equal(loaded.length,6);assert.equal(loaded.find(x=>x.id==="extra").amount,9.99);assert.equal(domain.calculateSummary(loaded).balance,1114.86);});
test("inicializa demo ficticia cuando el dispositivo aún no tiene datos",()=>{const store=storage();const loaded=domain.loadTransactions(store,2025,5);assert.equal(loaded.length,5);assert.equal(JSON.parse(store.getItem(domain.KEY)).length,5);});
