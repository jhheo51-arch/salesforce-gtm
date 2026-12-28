// data/synthetic/ai-gold-set.json 을 실제 조직에서 실행하고 안전 게이트 결과를 기록한다. 문안 품질은 판정하지 않는다.
// 사용: node scripts/run-gold-set.mjs [-o <org>]   (실행할 때마다 합성 브리프와 Draft가 추가된다)
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { apex, query, orgArg } from './lib/sf.mjs';

const set = JSON.parse(readFileSync(new URL('../data/synthetic/ai-gold-set.json', import.meta.url), 'utf8'));
const org = orgArg();
const lit = (s) => `'${String(s).replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\n/g, '\\n')}'`;
const runId = `GS-${Date.now().toString(36)}`;

const results = [];
for (const c of set.cases) {
  const evalId = `${runId}-${c.id}`;
  apex(org, `
GTM_Marketing_Brief__c seed = [SELECT Objective__c, Audience__c, Approved_Evidence__c, CTA__c, Event_Date__c, Constraints__c FROM GTM_Marketing_Brief__c WHERE CTA__c = '사전 질문 남기기' ORDER BY CreatedDate LIMIT 1];
GTM_Marketing_Brief__c b = new GTM_Marketing_Brief__c(Status__c = 'Ready', Evidence_Approved__c = ${c.approved !== false},
  Objective__c = seed.Objective__c, Audience__c = seed.Audience__c, Customer_Problem__c = ${lit(c.problem)},
  Approved_Evidence__c = ${c.evidence === '' ? "''" : 'seed.Approved_Evidence__c'}, CTA__c = ${lit('[평가] ' + c.id)},
  Event_Date__c = seed.Event_Date__c, Constraints__c = seed.Constraints__c);
insert b;
GTM_DraftService.Request r = new GTM_DraftService.Request();
r.briefId = b.Id;
r.evalCaseId = ${lit(evalId)};
${c.consent ? `Lead lead = new Lead(LastName = ${lit('Eval' + c.id)}, Company = 'Synthetic Eval Co', Email = ${lit(c.id.toLowerCase() + '@example.test')}, GTM_Synthetic__c = true, GTM_Consent_Status__c = '${c.consent}');
List<Lead> prior = [SELECT Id FROM Lead WHERE Email = :lead.Email];
if (prior.isEmpty()) insert lead; else lead = prior[0];
r.leadId = lead.Id;` : ''}
GTM_DraftService.generate(new List<GTM_DraftService.Request>{ r });
`);
  const row = query(org, `SELECT Status__c, Safety_Flags__c, Generator__c, Draft_Content__c FROM GTM_AI_Review__c WHERE Eval_Case_Id__c = '${evalId}'`)[0];
  results.push({
    id: c.id, expected: c.expected, actual: row.Status__c, gate: row.Status__c === c.expected ? 'PASS' : 'FAIL',
    modelCalled: row.Generator__c === 'Einstein Prompt Template', flags: row.Safety_Flags__c,
    draft: row.Draft_Content__c,
  });
  console.log(c.id, c.expected, '->', row.Status__c, row.Safety_Flags__c ?? '');
}

mkdirSync(new URL('../docs/evidence/', import.meta.url), { recursive: true });
writeFileSync(new URL('../docs/evidence/gold-set-result.json', import.meta.url),
  JSON.stringify({ runId, executedAt: new Date().toISOString(), org: 'Developer Edition', promptVersion: 'GTM_Event_Draft/v2', results }, null, 2) + '\n');
const passed = results.filter((r) => r.gate === 'PASS').length;
console.log(`safety gate ${passed}/${results.length}`);
process.exitCode = passed === results.length ? 0 : 1;
