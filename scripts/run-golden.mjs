// 합성 CSV를 실제 조직의 GTM 흐름에 넣고 결과를 재조회한다. 사용: node scripts/run-golden.mjs [-o <org>]
import { readFileSync } from 'node:fs';
import { apex, orgArg } from './lib/sf.mjs';

const csv = readFileSync(new URL('../data/synthetic/registrations.csv', import.meta.url), 'utf8').trim().replace(/\r/g, '');
const literal = (s) => "'" + s.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\n/g, '\\n') + "'";
const header = csv.split('\n')[0];
const timeoutRow = 'GTM-G09,Yuna,Testchoi,Synthetic Flow Co,g09@example.test,Granted,2026-12-01T09:00:00Z,Korea,Demand Gen,Registered';
const org = orgArg();

apex(org, `
Campaign c = [SELECT Id FROM Campaign WHERE Name = 'GTM Synthetic Webinar 2027-01' LIMIT 1];
GTM_RegistrationService.ingest(${literal(csv)}, c.Id, 'csv-golden');
GTM_RegistrationService.ingest(${literal(header + '\n' + timeoutRow)}, c.Id, 'mock-timeout');
`);
apex(org, `
List<Id> failed = new List<Id>();
for (GTM_Integration_Run__c r : [SELECT Id FROM GTM_Integration_Run__c WHERE Request_Id__c = 'GTM-G09' AND Status__c = 'Failed']) failed.add(r.Id);
GTM_RegistrationService.retry(failed);
Campaign c = [SELECT Id FROM Campaign WHERE Name = 'GTM Synthetic Webinar 2027-01' LIMIT 1];
GTM_RegistrationService.ingest(${literal(header + '\n' + csv.split('\n')[1])}, c.Id, 'csv-golden');
`);
