// GTM_MetricsService 값과 SOQL 원본 레코드의 독립 재계산을 대조한다(A11·A12). 값은 합성 데이터이며 성과가 아니다.
import { mkdirSync, writeFileSync } from 'node:fs';
import { apex, query, orgArg } from './lib/sf.mjs';

const org = orgArg();
const service = Object.fromEntries(apex(org, `
for (GTM_MetricsService.Metric m : GTM_MetricsService.compute(Date.newInstance(2026, 1, 1), Date.today())) {
  System.debug('KPI,' + m.key + ',' + m.numerator + ',' + m.denominator);
}`).filter((l) => l.startsWith('KPI,')).map((l) => l.trim().split(',')).map(([, k, n, d]) => [k, [Number(n), Number(d)]]));

const runs = query(org, 'SELECT Status__c, Reason_Code__c, Duplicate_Count__c FROM GTM_Integration_Run__c');
const consent = (r) => ['CONSENT_DENIED', 'CONSENT_UNKNOWN'].includes(r.Reason_Code__c);
const replays = runs.reduce((s, r) => s + (r.Duplicate_Count__c || 0), 0);
const reqs = query(org, "SELECT Design_Link__c, Test_Evidence__c FROM GTM_Requirement__c WHERE Priority__c IN ('P0','P1')");
const recomputed = {
  consent_exception: [runs.filter(consent).length, runs.length],
  intake_error: [runs.filter((r) => ['Failed', 'Dead_Letter'].includes(r.Status__c) || (r.Status__c === 'Quarantined' && !consent(r))).length, runs.length],
  replay: [replays, runs.length + replays],
  requirement_trace: [reqs.filter((r) => r.Design_Link__c && r.Test_Evidence__c).length, reqs.length],
};
const byStatus = {};
for (const r of runs) byStatus[r.Status__c] = (byStatus[r.Status__c] || 0) + 1;
const reconciliation = { received: runs.length, byStatus, sumOfStatuses: Object.values(byStatus).reduce((a, b) => a + b, 0) };

let mismatch = 0;
for (const [key, value] of Object.entries(recomputed)) {
  const ok = String(service[key]) === String(value);
  if (!ok) mismatch++;
  console.log(ok ? 'MATCH   ' : 'MISMATCH', key, 'service', service[key], 'soql', value);
}
console.log('other service metrics', Object.fromEntries(Object.entries(service).filter(([k]) => !(k in recomputed))));
console.log('reconciliation', reconciliation);
mkdirSync(new URL('../docs/evidence/', import.meta.url), { recursive: true });
writeFileSync(new URL('../docs/evidence/kpi.json', import.meta.url),
  JSON.stringify({ executedAt: new Date().toISOString(), note: 'synthetic data only', service, recomputed, reconciliation }, null, 2) + '\n');
process.exitCode = mismatch ? 1 : 0;
