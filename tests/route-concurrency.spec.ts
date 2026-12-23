import { test, expect } from '@playwright/test';

test('public workspace route remains responsive at staged request concurrency',async({request})=>{
 const stages=[10,25,50,100,200];
 const report:{concurrency:number;ok:number;failed:number;elapsedMs:number}[]=[];
 for(const concurrency of stages){
  const started=Date.now();
  const responses=await Promise.all(Array.from({length:concurrency},()=>request.get('/studio')));
  const ok=responses.filter(r=>r.ok()).length;
  report.push({concurrency,ok,failed:concurrency-ok,elapsedMs:Date.now()-started});
  expect(ok,JSON.stringify(report)).toBe(concurrency);
 }
 console.log('FRONTEND_ROUTE_CONCURRENCY_REPORT '+JSON.stringify(report));
});
