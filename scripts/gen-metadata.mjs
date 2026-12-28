// GTM_ 메타데이터(객체·필드·권한·탭·앱)와 데이터 사전을 한 명세에서 생성한다.
// 실행: node scripts/gen-metadata.mjs
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const base = join(root, 'force-app/main/default');
const esc = (v) => String(v).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const xml = (tag, body) =>
  `<?xml version="1.0" encoding="UTF-8"?>\n<${tag} xmlns="http://soap.sforce.com/2006/04/metadata">\n${body}\n</${tag}>\n`;
const el = (name, value, indent = 4) => `${' '.repeat(indent)}<${name}>${esc(value)}</${name}>`;
const save = (path, content) => {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, content);
};

// 필드 타입 표기: text(n) | long | check | date | datetime | num | pick | lookup
const text = (name, label, length = 255, extra = {}) => ({ name, label, type: 'Text', length, ...extra });
const long = (name, label) => ({ name, label, type: 'LongTextArea', length: 32768, visibleLines: 5 });
const check = (name, label) => ({ name, label, type: 'Checkbox', defaultValue: false });
const date = (name, label) => ({ name, label, type: 'Date' });
const datetime = (name, label) => ({ name, label, type: 'DateTime' });
const num = (name, label) => ({ name, label, type: 'Number', precision: 4, scale: 0 });
const pick = (name, label, values, def) => ({ name, label, type: 'Picklist', values, def });
const lookup = (name, label, to, rel) => ({ name, label, type: 'Lookup', to, rel });

export const objects = [
  { api: 'GTM_Marketing_Brief__c', label: 'GTM Marketing Brief', fields: [
    long('Objective__c', '목적'), text('Audience__c', '대상 역할·세그먼트'), long('Customer_Problem__c', '고객 문제'),
    long('Approved_Evidence__c', '승인된 제품 근거와 출처'), check('Evidence_Approved__c', '근거 승인됨'),
    text('CTA__c', 'CTA'), date('Event_Date__c', '행사일'), long('Constraints__c', '금지 표현·필수 고지'),
    pick('Status__c', '상태', ['Draft', 'Ready', 'Closed'], 'Draft'),
    lookup('Campaign__c', '캠페인', 'Campaign', 'GTM_Briefs'),
  ] },
  { api: 'GTM_AI_Review__c', label: 'GTM AI Review', fields: [
    lookup('Brief__c', '브리프', 'GTM_Marketing_Brief__c', 'AI_Reviews'),
    text('Use_Case__c', 'Use case', 80), text('Prompt_Version__c', '프롬프트 버전', 80),
    long('Draft_Content__c', '초안'), long('Final_Content__c', '검토 확정본'), long('Evidence_Snapshot__c', '근거 스냅샷'),
    pick('Status__c', '상태', ['Draft', 'Approved', 'Edited_Approved', 'Rejected', 'Needs_Evidence', 'Blocked', 'AI_Unavailable'], 'Draft'),
    text('Safety_Flags__c', '안전 점검 표시'), text('Generator__c', '생성 방식', 80),
    lookup('Reviewer__c', '검토자', 'User', 'GTM_Reviews'), datetime('Reviewed_At__c', '검토 시각'),
    text('Review_Reason__c', '검토 의견'), text('Eval_Case_Id__c', '평가 사례 ID', 40),
  ] },
  { api: 'GTM_Integration_Run__c', label: 'GTM Integration Run', fields: [
    text('Request_Id__c', '외부 요청 ID', 80, { externalId: true, unique: true }), text('Source__c', '출처', 80),
    pick('Status__c', '상태', ['Received', 'Succeeded', 'Human_Review', 'Quarantined', 'Failed', 'Dead_Letter'], 'Received'),
    num('Attempts__c', '시도 횟수'), num('Duplicate_Count__c', '재전송 횟수'),
    text('Reason_Code__c', '사유 코드', 80), text('Reason__c', '사유'), text('Last_Stage__c', '마지막 단계', 80),
    text('First_Name__c', '이름(합성)', 40), text('Last_Name__c', '성(합성)', 80), text('Company__c', '회사(합성)', 120),
    text('Email__c', '이메일(합성)', 120), text('Consent__c', '동의 입력값', 40), datetime('Consent_At__c', '동의 시각'),
    text('Region__c', '지역', 40), text('Interest__c', '관심사', 40), text('Event_Status__c', '행사 상태', 40),
    lookup('Campaign__c', '캠페인', 'Campaign', 'GTM_Runs'), lookup('Lead__c', '리드', 'Lead', 'GTM_Runs'),
    lookup('Contact__c', '연락처', 'Contact', 'GTM_Runs'), text('Task_Ref__c', '후속 Task ID', 18),
  ] },
  { api: 'GTM_Discovery__c', label: 'GTM Discovery', fields: [
    lookup('Opportunity__c', 'Opportunity', 'Opportunity', 'GTM_Discoveries'), lookup('Account__c', 'Account', 'Account', 'GTM_Discoveries'),
    lookup('Campaign__c', '유입 캠페인', 'Campaign', 'GTM_Discoveries'), lookup('Lead__c', '유입 리드', 'Lead', 'GTM_Discoveries'),
    long('Current_State__c', '현행'), long('Problem__c', '문제'), long('Goal__c', '기대 결과'), long('Users__c', '사용자'),
    long('Data_Systems__c', '데이터·시스템'), long('Integration__c', '통합'), long('Security__c', '보안'),
    long('Constraints__c', '제약'), long('Success_Criteria__c', '성공 기준'),
    pick('Status__c', '상태', ['Draft', 'Validated'], 'Draft'),
  ] },
  { api: 'GTM_Requirement__c', label: 'GTM Requirement', fields: [
    lookup('Discovery__c', 'Discovery', 'GTM_Discovery__c', 'Requirements'),
    pick('Priority__c', '우선순위', ['P0', 'P1', 'P2'], 'P1'),
    long('Requirement__c', '요구사항'), long('Acceptance_Criteria__c', '수용 기준'), text('Salesforce_Feature__c', 'Salesforce 기능'),
    pick('Fit_Gap__c', 'Fit/Gap', ['Standard', 'Configuration', 'Custom', 'Out_of_Scope', 'Unknown'], 'Unknown'),
    long('Demo_Scenario__c', '데모 시나리오'), text('Design_Link__c', '설계 링크'), text('Test_Evidence__c', '테스트 증거'),
    long('Risk__c', '위험'), pick('Status__c', '상태', ['Open', 'Designed', 'Verified', 'Blocked'], 'Open'),
  ] },
  { api: 'GTM_Learning_Mission__c', label: 'GTM Learning Mission', fields: [
    text('Mission_Key__c', '미션 키', 40, { externalId: true, unique: true }), num('Week__c', '주차'),
    long('Instructions__c', '미션 안내'), text('Peer_Question__c', '동료 공유 질문'), date('Due_Date__c', '마감일'),
  ] },
  { api: 'GTM_Learning_Submission__c', label: 'GTM Learning Submission', fields: [
    lookup('Mission__c', '미션', 'GTM_Learning_Mission__c', 'Submissions'),
    lookup('Participant__c', '참여자', 'User', 'GTM_Submissions'),
    text('Request_Key__c', '중복 방지 키', 120, { externalId: true, unique: true }),
    pick('Type__c', '유형', ['Completion', 'Help_Request', 'Feedback'], 'Completion'),
    pick('Status__c', '상태', ['Submitted', 'Help_Open', 'Help_Resolved', 'Feedback_Given'], 'Submitted'),
    long('Content__c', '내용(합성)'), long('Peer_Feedback__c', '동료 피드백'),
    pick('Channel__c', '제출 경로', ['Salesforce', 'Slack', 'Agent'], 'Salesforce'),
  ] },
];

// 표준 객체 확장 필드
export const standardFields = {
  Lead: [
    pick('GTM_Consent_Status__c', 'GTM 동의 상태', ['Granted', 'Denied', 'Unknown'], 'Unknown'),
    datetime('GTM_Consent_At__c', 'GTM 동의 시각'), text('GTM_Consent_Source__c', 'GTM 동의 출처', 80),
    text('GTM_Region__c', 'GTM 지역', 40), text('GTM_Interest__c', 'GTM 관심사', 40),
    text('GTM_Route__c', 'GTM 라우팅', 40), text('GTM_Route_Reason__c', 'GTM 라우팅 사유'),
    check('GTM_Synthetic__c', 'GTM 합성 데이터'),
  ],
};

const fieldXml = (f, indent = 4) => {
  const out = [el('fullName', f.name, indent), el('label', f.label, indent), el('type', f.type, indent)];
  if (f.length) out.push(el('length', f.length, indent));
  if (f.visibleLines) out.push(el('visibleLines', f.visibleLines, indent));
  if (f.precision) out.push(el('precision', f.precision, indent), el('scale', f.scale, indent));
  if (f.type === 'Checkbox') out.push(el('defaultValue', f.defaultValue, indent));
  if (f.externalId) out.push(el('externalId', true, indent));
  if (f.unique) out.push(el('unique', true, indent), el('caseSensitive', false, indent));
  if (f.type === 'Lookup') {
    out.push(el('referenceTo', f.to, indent), el('relationshipName', f.rel, indent),
      el('relationshipLabel', f.rel.replaceAll('_', ' '), indent), el('deleteConstraint', 'SetNull', indent));
  }
  if (f.type === 'Picklist') {
    const p = ' '.repeat(indent);
    const values = f.values.map((v) =>
      `${p}        <value><fullName>${v}</fullName><default>${v === f.def}</default><label>${v}</label></value>`).join('\n');
    out.push(`${p}<valueSet>\n${p}    <restricted>true</restricted>\n${p}    <valueSetDefinition>\n${p}        <sorted>false</sorted>\n${values}\n${p}    </valueSetDefinition>\n${p}</valueSet>`);
  }
  return out.join('\n');
};

for (const o of objects) {
  const dir = join(base, 'objects', o.api);
  save(join(dir, `${o.api}.object-meta.xml`), xml('CustomObject', [
    el('label', o.label), el('pluralLabel', `${o.label}s`),
    '    <nameField>\n        <label>번호</label>\n        <type>AutoNumber</type>\n        <displayFormat>' +
      `${o.api.slice(4, -3).split('_').map((w) => w[0]).join('')}-{0000}</displayFormat>\n    </nameField>`,
    el('deploymentStatus', 'Deployed'), el('sharingModel', 'ReadWrite'), el('enableReports', true),
    el('enableSearch', true), el('enableActivities', o.api === 'GTM_AI_Review__c'),
  ].join('\n')));
  for (const f of o.fields) save(join(dir, 'fields', `${f.name}.field-meta.xml`), xml('CustomField', fieldXml(f)));
  save(join(base, 'tabs', `${o.api}.tab-meta.xml`), xml('CustomTab',
    `${el('customObject', true)}\n${el('motif', 'Custom20: Airplane')}`));
}
for (const [obj, fields] of Object.entries(standardFields)) {
  for (const f of fields) save(join(base, 'objects', obj, 'fields', `${f.name}.field-meta.xml`), xml('CustomField', fieldXml(f)));
}

// 역할별 접근 매트릭스: C R E (D는 관리자만)
const M = { C: 'CRE', R: 'R', A: 'CRED', N: '' };
export const access = {
  GTM_Marketing: { label: 'GTM Marketing Ops', Marketing_Brief: M.C, AI_Review: M.C, Integration_Run: M.C, Discovery: M.R, Requirement: M.R, Learning_Mission: M.R, Learning_Submission: M.C, lead: 'CRE', opp: 'R', campaign: 'CRE' },
  GTM_PreSales: { label: 'GTM Sales PreSales', Marketing_Brief: M.R, AI_Review: M.R, Integration_Run: M.N, Discovery: M.C, Requirement: M.C, Learning_Mission: M.R, Learning_Submission: M.C, lead: 'CRE', opp: 'CRE', campaign: 'R' },
  GTM_Admin: { label: 'GTM Admin', Marketing_Brief: M.A, AI_Review: M.A, Integration_Run: M.A, Discovery: M.A, Requirement: M.A, Learning_Mission: M.A, Learning_Submission: M.A, lead: 'CRED', opp: 'CRED', campaign: 'CRED' },
  GTM_Learner: { label: 'GTM Learner', Marketing_Brief: M.N, AI_Review: M.N, Integration_Run: M.N, Discovery: M.N, Requirement: M.N, Learning_Mission: M.R, Learning_Submission: 'CRE', lead: '', opp: '', campaign: '' },
};
// 검토 결정 필드는 PreSales에게 읽기 전용
const objPerm = (object, a) => [
  '    <objectPermissions>',
  el('allowCreate', a.includes('C'), 8), el('allowDelete', a.includes('D'), 8), el('allowEdit', a.includes('E'), 8),
  el('allowRead', a.includes('R'), 8), el('modifyAllRecords', false, 8), el('object', object, 8), el('viewAllRecords', false, 8),
  '    </objectPermissions>',
].join('\n');
const fieldPerm = (field, editable) =>
  `    <fieldPermissions>\n${el('editable', editable, 8)}\n${el('field', field, 8)}\n${el('readable', true, 8)}\n    </fieldPermissions>`;

// 같은 종류의 요소가 연속해야 배포 XML로 인정된다.
const grouped = (parts) => {
  const tag = (x) => x.trim().match(/^<(\w+)/)[1];
  return [...parts].sort((a, b) => tag(a).localeCompare(tag(b)));
};

const classAccess = {
  GTM_Marketing: ['GTM_RegistrationService', 'GTM_DraftService', 'GTM_ReviewService', 'GTM_MissionService', 'GTM_HelpService', 'GTM_MetricsService', 'CampaignPilotRouting'],
  GTM_PreSales: ['GTM_MissionService', 'GTM_HelpService'],
  GTM_Admin: ['GTM_RegistrationService', 'GTM_DraftService', 'GTM_ReviewService', 'GTM_MissionService', 'GTM_HelpService', 'GTM_MetricsService', 'CampaignPilotRouting'],
  GTM_Learner: ['GTM_MissionService', 'GTM_HelpService'],
};
const flowAccess = {
  GTM_Marketing: ['GTM_Submit_Mission', 'GTM_Resolve_Help', 'GTM_Generate_Event_Draft', 'GTM_Review_Draft', 'GTM_Mission_Form'],
  GTM_PreSales: ['GTM_Submit_Mission', 'GTM_Resolve_Help', 'GTM_Mission_Form'],
  GTM_Admin: ['GTM_Submit_Mission', 'GTM_Resolve_Help', 'GTM_Generate_Event_Draft', 'GTM_Review_Draft', 'GTM_Mission_Form'],
  GTM_Learner: ['GTM_Submit_Mission', 'GTM_Resolve_Help', 'GTM_Mission_Form'],
};

// Agent가 게시되기 전에는 참조할 수 없으므로 별도 패키지(post-publish)로 나눈다.
const agentAccess = {
  GTM_Agent_Marketing: ['GTM_Marketing_Agent', 'GTM_Employee_Assistant'],
  GTM_Agent_Employee: ['GTM_Employee_Assistant'],
};
for (const [name, agents] of Object.entries(agentAccess)) {
  save(join(root, 'post-publish/main/default/permissionsets', `${name}.permissionset-meta.xml`), xml('PermissionSet', [
    ...agents.map((g) => `    <agentAccesses>\n${el('agentName', g, 8)}\n${el('enabled', true, 8)}\n    </agentAccesses>`),
    el('hasActivationRequired', false), el('label', name.replaceAll('_', ' ')),
  ].join('\n')));
}

for (const [name, a] of Object.entries(access)) {
  const parts = [el('label', a.label), el('hasActivationRequired', false)];
  for (const c of classAccess[name]) parts.push(`    <classAccesses>\n${el('apexClass', c, 8)}\n${el('enabled', true, 8)}\n    </classAccesses>`);
  for (const f of flowAccess[name]) parts.push(`    <flowAccesses>\n${el('enabled', true, 8)}\n${el('flow', f, 8)}\n    </flowAccesses>`);
  for (const o of objects) {
    const level = a[o.api.slice(4, -3)];
    if (!level) continue;
    parts.push(objPerm(o.api, level));
    for (const f of o.fields) parts.push(fieldPerm(`${o.api}.${f.name}`, level.includes('E')));
    parts.push(`    <tabSettings>\n${el('tab', o.api, 8)}\n${el('visibility', 'Visible', 8)}\n    </tabSettings>`);
  }
  // Lead/Campaign/Opportunity 권한은 Salesforce 라이선스 사용자에게만 적용되므로 별도 권한 세트로 분리한다.
  save(join(base, 'permissionsets', `${name}.permissionset-meta.xml`), xml('PermissionSet', grouped(parts).join('\n')));
  if (a.lead) {
    const crm = [el('label', `${a.label} CRM`), el('hasActivationRequired', false)];
    for (const f of standardFields.Lead) crm.push(fieldPerm(`Lead.${f.name}`, a.lead.includes('E')));
    crm.push(objPerm('Account', a.opp.includes('E') ? 'CRE' : 'R'), objPerm('Contact', a.opp.includes('E') ? 'CRE' : 'R'));
    crm.push(objPerm('Campaign', a.campaign), objPerm('Lead', a.lead), objPerm('Opportunity', a.opp));
    save(join(base, 'permissionsets', `${name}_CRM.permissionset-meta.xml`), xml('PermissionSet', grouped(crm).join('\n')));
  }
}

const tabs = ['standard-Campaign', 'standard-Lead', 'standard-Opportunity', ...objects.map((o) => o.api)];
save(join(base, 'applications', 'GTM_Workspace.app-meta.xml'), xml('CustomApplication', [
  el('label', 'GTM Workspace'), el('navType', 'Standard'), el('uiType', 'Lightning'), el('formFactors', 'Large'),
  ...tabs.map((t) => el('tabs', t)),
].join('\n')));

const rows = [];
for (const o of objects) for (const f of o.fields) rows.push(`| \`${o.api}\` | \`${f.name}\` | ${f.label} | ${f.type}${f.to ? ` → ${f.to}` : ''} |`);
for (const [obj, fields] of Object.entries(standardFields)) for (const f of fields) rows.push(`| \`${obj}\` | \`${f.name}\` | ${f.label} | ${f.type} |`);
const matrix = Object.entries(access).map(([n, a]) =>
  `| ${a.label} (\`${n}\`) | ${objects.map((o) => a[o.api.slice(4, -3)] || '–').join(' | ')} | ${a.lead || '–'} | ${a.opp || '–'} | ${a.campaign || '–'} |`);
save(join(root, 'docs/DATA-DICTIONARY.md'), `# 데이터 사전과 접근 매트릭스

\`scripts/gen-metadata.mjs\`에서 생성한다. 직접 고치지 않는다.

- 출처: 모든 레코드는 이 저장소의 합성 생성(\`data/synthetic/\`). 실존 인물·회사와 무관하며 이메일은 \`example.test\`만 사용한다.
- 라이선스: 저장소에서 직접 작성한 합성 데이터. 외부 데이터셋을 가져오지 않았다.
- 갱신일: 2026-12-28.

## 접근 매트릭스 (C 생성, R 읽기, E 수정, D 삭제)

| 권한 세트 | ${objects.map((o) => o.api.slice(4, -3)).join(' | ')} | Lead | Opportunity | Campaign |
|---|${'---|'.repeat(objects.length + 3)}
${matrix.join('\n')}

Lead·Campaign·Opportunity 권한은 \`*_CRM\` 권한 세트에 분리했다(Salesforce 라이선스 사용자 전용).

## 필드

| 객체 | API 이름 | 의미 | 타입 |
|---|---|---|---|
${rows.join('\n')}
`);
console.log(`objects=${objects.length} fields=${rows.length}`);
