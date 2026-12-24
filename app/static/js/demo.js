(() => {
"use strict";
const domain=window.FinControlDemoDomain;
const now=new Date();
const year=now.getFullYear(),month=now.getMonth()+1;
const currency=new Intl.NumberFormat("es-ES",{style:"currency",currency:"EUR"});
const dateFmt=new Intl.DateTimeFormat("es-ES",{day:"numeric",month:"short"});
let transactions=domain.loadTransactions(window.localStorage,year,month);
const $=id=>document.getElementById(id);
$("month-label").textContent=new Intl.DateTimeFormat("es-ES",{month:"long",year:"numeric"}).format(now);
function render(){const summary=domain.calculateSummary(transactions);$("balance-value").textContent=currency.format(summary.balance);$("income-value").textContent=currency.format(summary.income);$("expense-value").textContent=currency.format(summary.expenses);$("income-count").textContent=summary.incomeCount+" "+(summary.incomeCount===1?"ingreso":"ingresos");$("expense-count").textContent=summary.expenseCount+" "+(summary.expenseCount===1?"gasto":"gastos");$("entry-count").textContent=transactions.length+" "+(transactions.length===1?"movimiento":"movimientos");$("empty-state").hidden=transactions.length>0;
const list=$("transaction-list");list.replaceChildren();[...transactions].reverse().forEach(t=>{const row=document.createElement("div");row.className="transaction";const ico=document.createElement("span");ico.className="transaction-icon";ico.textContent=t.type==="income"?"↗":"↘";const info=document.createElement("div");info.className="transaction-info";const title=document.createElement("strong");title.textContent=t.item;const meta=document.createElement("small");meta.textContent=t.category+" · "+dateFmt.format(new Date(t.date));info.append(title,meta);const amount=document.createElement("span");amount.className="transaction-amount "+(t.type==="income"?"income":"expense");amount.textContent=(t.type==="income"?"+":"−")+currency.format(t.amount);const remove=document.createElement("button");remove.className="remove-button";remove.type="button";remove.textContent="×";remove.setAttribute("aria-label","Eliminar "+t.item);remove.addEventListener("click",()=>{transactions=transactions.filter(x=>x.id!==t.id);persist("Movimiento eliminado y guardado");render();});row.append(ico,info,amount,remove);list.append(row);});}
function persist(message){domain.saveTransactions(window.localStorage,transactions);$("save-state").innerHTML='<span class="save-dot"></span>'+message;}
$("transaction-form").addEventListener("submit",event=>{event.preventDefault();const form=event.currentTarget;const data=new FormData(form);const amount=Number(String(data.get("amount")).replace(",","."));if(!Number.isFinite(amount)||amount<=0)return;transactions.push({id:"txn-"+Date.now(),year,month,item:String(data.get("concept")).trim(),type:data.get("type"),category:data.get("category"),amount,date:new Date().toISOString()});persist("Guardado en este dispositivo");form.reset();render();});
$("reset-demo").addEventListener("click",()=>{transactions=domain.createDemoTransactions(year,month);persist("Demo restaurada en este dispositivo");render();});
render();
if("serviceWorker"in navigator)window.addEventListener("load",()=>navigator.serviceWorker.register("/service-worker.js").catch(()=>{}));
})();
