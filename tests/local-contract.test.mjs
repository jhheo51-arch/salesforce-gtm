import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const readProjectFile = (relativePath) =>
  readFile(new URL(`../${relativePath}`, import.meta.url), 'utf8');

test('acceptance matrix covers the end-to-end marketing and presales evidence', async () => {
  const acceptance = await readProjectFile('docs/ACCEPTANCE.md');
  for (const id of ['A01', 'A02', 'A03', 'A04', 'A05', 'A06', 'A07', 'A08', 'A09', 'A10', 'A11', 'A12', 'A13', 'A14', 'A15', 'A16', 'A17', 'A18', 'A19', 'A20']) {
    assert.match(acceptance, new RegExp(`\\| ${id} \\|`));
  }
});

test('Apex acceptance tests cover consent, known routing, and fail-closed inputs', async () => {
  const apexTests = await readProjectFile('force-app/main/default/classes/CampaignPilotRoutingTest.cls');
  assert.match(apexTests, /deniesDraftWithoutConsent/);
  assert.match(apexTests, /routesSupportedConsentedLead/);
  assert.match(apexTests, /unsupportedInputsFailClosed/);
  assert.match(apexTests, /nullRequestFailsClosed/);
});

test('routing service defaults to human review and allows AI drafts only after fixed checks', async () => {
  const service = await readProjectFile('force-app/main/default/classes/CampaignPilotRouting.cls');
  assert.match(service, /out\.route = 'HUMAN_REVIEW'/);
  assert.match(service, /out\.aiDraftEligible = false/);
  assert.match(service, /req\.marketingConsent == true/);
  assert.match(service, /equalsIgnoreCase\('Korea'\)/);
  assert.match(service, /'Content', 'Events', 'Demand Gen'/);
  assert.match(service, /out\.route = 'KOREA_PRESALES'/);
  assert.match(service, /out\.aiDraftEligible = true/);
  assert.match(service, /does not generate an AI draft/);
});

test('the routing class does not send messages or perform external callouts', async () => {
  const service = await readProjectFile('force-app/main/default/classes/CampaignPilotRouting.cls');
  assert.doesNotMatch(service, /Messaging\.sendEmail|HttpRequest|Http\.send|Database\.executeBatch/);
  assert.doesNotMatch(service, /insert\s+|update\s+|delete\s+/i);
});

test('project scope excludes existing org data and fabricated adoption results', async () => {
  const brief = await readProjectFile('docs/PROJECT-BRIEF.md');
  const prd = await readProjectFile('docs/PRD.md');
  const playbook = await readProjectFile('docs/ENABLEMENT-PLAYBOOK.md');
  assert.match(brief, /합성 데이터/);
  assert.match(prd, /synthetic-only/);
  assert.match(prd, /Aurora Owners 360/);
  assert.match(playbook, /synthetic/);
});

test('PRD includes enterprise requirements and a documented multi-persona desk review', async () => {
  const prd = await readProjectFile('docs/PRD.md');
  const review = await readProjectFile('docs/PRD-REVIEW.md');
  for (const section of ['## 4. 사용자와 페르소나', '## 6. 기능 요구사항', '## 7. 데이터 모델·출처', '## 8. 아키텍처와 제품 라이선스 경계', '## 9. 비기능·보안·AI 통제', '## 11. 범위·단계 게이트']) {
    assert.ok(prd.includes(section), `Missing PRD section: ${section}`);
  }
  for (const reviewer of ['CMO/Revenue Operations', 'Marketing Operations', 'PreSales Consultant', 'Enterprise Architect/Security', 'SI Delivery Manager/QA', 'AI Adoption Lead']) {
    assert.ok(review.includes(reviewer), `Missing review persona: ${reviewer}`);
  }
  assert.match(review, /실제 고객 인터뷰가 아닌/);
  assert.match(review, /남은 검증/);
});

test('PRD v1.3 fixes one synthetic MVP slice, golden cases, and live Agentforce/Slack goals', async () => {
  const prd = await readProjectFile('docs/PRD.md');
  const review = await readProjectFile('docs/PRD-REVIEW.md');
  assert.match(prd, /Product Requirements Document \(PRD\) v1\.3/);
  assert.match(prd, /MVP vertical slice/);
  assert.match(prd, /이벤트 참석자 CSV.*PreSales Discovery 및 Requirement/s);
  for (const id of ['G01', 'G02', 'G03', 'G04', 'G05', 'G06', 'G07', 'G08', 'G09', 'G10', 'G11', 'G12']) {
    assert.match(prd, new RegExp(`\\| ${id} \\|`));
  }
  assert.match(prd, /실제 Salesforce Korea 내부 프로세스라고 주장하지 않는다/);
  assert.match(prd, /실제 사용자 인터뷰를 하지 않았으며|실제 인터뷰 전/);
  assert.match(prd, /최종 시연에 포함할 목표 기능/);
  assert.match(review, /PRD\.md` v1\.3/);
  assert.match(review, /실제 고객 인터뷰가 아닌/);
});

test('enablement scope includes live Agentforce, Slack workflows, Ohana learning, and Flow automation', async () => {
  const prd = await readProjectFile('docs/PRD.md');
  const playbook = await readProjectFile('docs/ENABLEMENT-PLAYBOOK.md');
  const acceptance = await readProjectFile('docs/ACCEPTANCE.md');
  assert.match(prd, /FR-17 \| P0/);
  assert.match(prd, /FR-18 \| P0/);
  assert.match(prd, /FR-19 \| P0/);
  assert.match(playbook, /4주 Ohana 러닝 챌린지/);
  assert.match(playbook, /반복 마케팅 작업 자동화 후보/);
  for (const id of ['A16', 'A17', 'A18', 'A19']) assert.match(acceptance, new RegExp(`\\| ${id} \\|`));
  assert.match(acceptance, /Agentforce-enabled org에서 실제 prompt\/agent 호출/);
  assert.match(acceptance, /Agentforce in Slack/);
  const implementation = await readProjectFile('docs/AGENTFORCE-SLACK-IMPLEMENTATION.md');
  assert.match(implementation, /Slack에서 같은 Agentforce Employee Agent/);
  assert.match(implementation, /Salesforce Flow가 Slack/);
  assert.match(implementation, /E2E 완료 조건/);
});

test('workshop guidebook specification is required and maps to PRD/acceptance', async () => {
  const prd = await readProjectFile('docs/PRD.md');
  const acceptance = await readProjectFile('docs/ACCEPTANCE.md');
  const guidebook = await readProjectFile('docs/GUIDEBOOK-SPEC.md');
  const claude = await readProjectFile('CLAUDE.md');
  assert.match(prd, /Product Requirements Document \(PRD\) v1\.3/);
  assert.match(prd, /FR-20 \| P0/);
  assert.match(acceptance, /\| A20 \|/);
  for (const section of ['## 차시 구성', '## 차시 페이지 공통 템플릿', '## 가이드북 인수 조건']) {
    assert.ok(guidebook.includes(section), `Missing guidebook section: ${section}`);
  }
  assert.match(guidebook, /Agentforce\/Slack은 이 프로젝트의 필수 최종 기능/);
  assert.match(guidebook, /Bypass \(trust all\)/);
  assert.match(claude, /Build the Korean workshop-style guidebook site/);
});

test('acceptance counts quoted in documents match the acceptance table', async () => {
  const acceptance = await readProjectFile('docs/ACCEPTANCE.md');
  const statuses = [...acceptance.matchAll(/^\| A\d\d \|.*\| (PASS|PARTIAL|BLOCKED)[:\s]/gm)].map((m) => m[1]);
  assert.equal(statuses.length, 20);
  const count = (name) => statuses.filter((s) => s === name).length;
  for (const path of ['README.md', 'docs/ACCEPTANCE.md', 'docs/IMPLEMENTATION-STATUS.md']) {
    const quoted = [...(await readProjectFile(path)).matchAll(/PASS (\d+)\D{1,4}PARTIAL (\d+)\D{1,4}BLOCKED (\d+)/g)];
    assert.ok(quoted.length > 0, `${path} quotes no counts`);
    for (const [, pass, partial, blocked] of quoted) {
      assert.deepEqual([+pass, +partial, +blocked], [count('PASS'), count('PARTIAL'), count('BLOCKED')], path);
    }
  }
});
