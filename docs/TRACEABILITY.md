# 요구사항 추적표

PASS/PARTIAL/BLOCKED의 판정 근거는 `ACCEPTANCE.md`, 실행 기록은 `IMPLEMENTATION-STATUS.md`.

| FR | 설계·구현 | 테스트·증거 | 인수 | 상태 |
|---|---|---|---|---|
| FR-01 CRM 관계·출처 | GTM_RegistrationService | g01, 골든 재조회 | A01 | PASS |
| FR-02 동의 통제 | 같은 서비스, GTM_DraftService | g02, g03, E11, E12 | A03 | PASS |
| FR-03 멱등 | Request_Id__c unique | g06, g09, REST 테스트 | A02 | PASS |
| FR-04 결정적 라우팅 | CampaignPilotRouting | g05, 라우팅 테스트 4 | A04 | PASS |
| FR-05 인계 Task | createTasks | g01, Task 재조회 | A05 | PASS |
| FR-06 Discovery/Requirement | GTM_Discovery__c, GTM_Requirement__c | 시드 재조회 | A06 | PASS |
| FR-07 접근 | 권한 세트, 사용자 모드 | GTM_MetricsAccessTest, 권한 CSV | A10 | PARTIAL |
| FR-08 데이터·대사 | data/synthetic, 데이터 사전 | 골든 10건 대사 | A11 | PASS |
| FR-09 지표 | METRICS.md, GTM_MetricsService | kpi.json | A12 | PARTIAL |
| FR-10 반복 검증 | manifest, npm test, ci.yml | validate 성공, CI는 Node 검사만 실행 | A14 | PARTIAL |
| FR-11 브리프→자산 요청 | Marketing_Brief, AI_Review | DraftService·ReviewService 테스트 | A07, A08 | PARTIAL |
| FR-12 오류·재처리 | Integration_Run, retry | g09, g12 | A09 | PASS |
| FR-13 대시보드·Playbook | Playbook, Runbook (대시보드 없음) | 문서 | A15 | PARTIAL |
| FR-14 Agentforce 초안·검토 | GTM_Marketing_Agent, GTM_Review_Draft | Agent 실행, 사람 검토 대기 | A07, A18 | PARTIAL |
| FR-15 Slack 자동화 | SLACK-SETUP.md | Slack 제출 1경로 (evidence/slack-workflow-run.json), 예약 공지 (evidence/slack-weekly-announce.json) | A17 | PARTIAL |
| FR-16 AI 평가 | ai-gold-set.json | 게이트 12/12, 품질 평가 대기 | A08 | PARTIAL |
| FR-17 Flow 반복 업무 | GTM_Registration_Intake, GTM_Brief_Review_Task | 골든, 테스트 | A16 | PASS |
| FR-18 Slack 러닝 챌린지 | 미션 객체, `GTM_Submit_Mission`, `GTM_Resolve_Help`, Slack 워크플로 | Slack 제출·도움 요청·피드백 기록, Slack 도움 해결·완료 DM 회신 (evidence/slack-help-feedback.json) | A17 | PARTIAL |
| FR-19 Slack의 Employee Agent | GTM_Employee_Assistant | Salesforce preview, Slack 채널 호출 | A19 | PARTIAL |
| FR-20 가이드북 | guidebook/ | guidebook.test.mjs, 브라우저 확인 | A20 | PASS |
