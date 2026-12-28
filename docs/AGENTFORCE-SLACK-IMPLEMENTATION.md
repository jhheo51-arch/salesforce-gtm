# Agentforce + Slack 구현 계약

이 문서는 프로젝트에서 Agentforce 생성과 Slack 자동화를 실제 완료 기능으로 만들기 위한 타깃 설계/인수 기준이다. 현재 Developer Edition에서 기능이 활성화됐다는 뜻은 아니다. 실제 org/workspace 설정과 테스트 증거가 생길 때까지 상태는 `NOT BUILT` 또는 `BLOCKED`로 기록한다.

> 2026-12-28 갱신: Agentforce 구간은 실제 조직에서 실행했고 Slack 구간은 BLOCKED다. 현재 상태는 [`IMPLEMENTATION-STATUS.md`](IMPLEMENTATION-STATUS.md)가 기준이며, 아래는 목표 계약이다. 실제 구현은 `Marketing_Asset__c` 없이 `GTM_AI_Review__c`에 초안을 저장한다.

## 목표 데모

1. Marketing Ops가 승인 제품 근거·대상·목적이 입력된 합성 `Marketing_Brief__c`를 연다.
2. Salesforce Flow가 동의/데이터 경계와 승인된 근거를 확인하고 Agentforce Marketing Enablement Agent를 호출한다.
3. Agentforce가 이벤트 초안을 생성하고 Salesforce에 `Draft` 상태로 저장한다. 근거가 부족하면 생성하지 않고 확인 질문/사람 검토로 보낸다.
4. 담당자가 초안을 수정/승인한다. 외부 이메일·캠페인 발송은 이 데모에서 자동화하지 않는다.
5. Salesforce Flow가 Slack의 내부 `#ai-learning-challenge` 테스트 채널에 주간 미션/검토 알림을 보낸다.
6. Slack Workflow Builder form으로 미션 제출·도움 요청을 받고 Salesforce Screen Flow를 실행해 `Learning_Submission__c`를 기록한다.
7. Slack에서 같은 Agentforce Employee Agent를 호출해 승인된 프로젝트 Playbook 질문에 답하게 한다. 허용된 경우에만 사전 정의된 Screen Flow를 실행하며, 레코드 접근 권한은 Salesforce 사용자 권한을 따른다.
8. Salesforce/Slack 양쪽에서 미션 상태·검토 결과·오류·재시도 증거를 재조회한다.

## 구성요소

| 레이어 | 구성 후보 | 책임 |
|---|---|---|
| CRM 데이터 | Campaign, CampaignMember, Lead, Task, `Marketing_Brief__c`, `Marketing_Asset__c`, `AI_Review__c`, `Learning_Mission__c`, `Learning_Submission__c`, `Integration_Run__c` | 합성 입력, 승인 근거, 초안/검토, 미션 상태와 오류 추적 |
| 결정적 업무 규칙 | Salesforce Record-Triggered/Screen Flow, 기존 routing Apex는 필요 시 재사용 | consent/data validation, 중복 방지, task/상태, 사람 승인 |
| AI | Prompt Builder template + Agentforce Marketing Enablement Agent/Employee Agent | 근거 기반 초안·요약, 부족한 근거 확인, 사람이 승인할 Draft 생성 |
| Slack | Salesforce↔Slack connection, Salesforce Flow Slack core actions, Slack Workflow Builder | 내부 공지, 미션 form, 리마인더, 제출/도움 요청, Agentforce in Slack |
| 검증 | Apex/Flow tests, synthetic gold-set, Slack test channel, E2E acceptance | 권한, safety, retry/idempotency, 상태·메시지 재조회 |

## 반드시 확보할 실행 조건

- 이전에 Agentforce Vibes 화면의 비활성이 기록됐으나, 2026-12-28 같은 org에서 Agent 게시와 모델 호출을 확인했다. 이 조직에 관련 라이선스가 없으면 기존 Aurora 데이터/앱에 손대지 말고 전용 Agentforce-enabled Developer Edition을 사용한다.
- Agentforce Developer Edition은 Salesforce가 별도로 제공하지만 Agentforce/Data Cloud 설정과 생성 요청 한도가 있다. Agentforce Slack 연결은 Agentforce/Einstein 설정, Slack 연결, 관련 agent entitlement와 사용자 권한을 요구할 수 있다.
- Salesforce는 Slack Guided Setup을 Developer Edition에서 제공한다. 연결은 Salesforce 관리자 승인과 Slack Workspace 관리자 승인 후에만 활성화한다.
- Slack Workflow Builder는 Slack 유료 플랜에서 제공된다. Salesforce help 문서상 Agentforce Employee Agent의 Slack 배포에는 Pro/Business+ 또는 Enterprise 워크스페이스가 필요하다. 실제 시점의 구독/기능은 설정 시점에 재확인한다.
- Marketing Cloud/Data Cloud가 없어도 이 프로젝트의 core CRM/Flow demo는 돌아가게 하되, Agentforce의 knowledge grounding에 Data Cloud가 실제 필요하면 Developer Edition의 허용된 합성 데이터 사용량 안에서만 구성한다.
- 유료 구독, add-on 구매, 외부 채널의 실제 메시지 전송은 이 설계서만으로 승인되지 않는다. 인프라/권한을 소유자가 제공하고 승인한 범위 안에서만 설정한다.

공식 참고:

- [Developer Edition with Agentforce and Data Cloud](https://help.salesforce.com/s/articleView?id=xcloud.overview_developer_edition_agentforce_datacloud.htm&language=en_US&type=5)
- [Connect an Agent to Slack](https://help.salesforce.com/s/articleView?id=ai.agent_deploy_emp_slack.htm&language=en_US&type=5)
- [Salesforce Slack Flow core actions](https://help.salesforce.com/s/articleView?id=platform.flow_ref_elements_actions_slack.htm&language=en_US&type=5)
- [Salesforce Slack Guided Setup](https://help.salesforce.com/s/articleView?id=slack.slack_salesforce_setup.htm&language=en_US&type=5)
- [Slack Workflow Builder plans and access](https://slack.com/help/articles/17542172840595-Build-a-Workflow--Create-a-workflow-in-Slack/)

## 안전·운영 기준

- AI 입력은 승인된 제품 근거와 합성 캠페인 데이터만 사용한다. 고객/지원자 연락처, 계약, 비공개 자료를 넣지 않는다.
- Agentforce는 적격성, 동의, 담당자, 승인, 가격, 외부 발송을 결정하지 않는다.
- agent actions는 명시된 Flow allowlist만 노출하고 Salesforce CRUD/FLS/sharing을 사용자 컨텍스트에서 검증한다.
- 외부 고객으로 나가는 Slack Connect 채널은 제외한다. 자동 메시지는 내부 테스트 채널만 사용한다.
- Agentforce 오류/비활성, Slack 연결 끊김, Workflow 실패 시 CRM 상태에 원인·재시도 정보를 남기고 사람 처리 경로로 복귀한다.
- Slack 메시지에는 민감 레코드 필드를 넣지 않고 최소한의 합성 미션 ID/링크만 전송한다.
- 개인별 AI 사용량을 성과·인사평가로 사용하지 않는다. 학습 챌린지는 자발적 참여와 동료 피드백으로 운영한다.

## E2E 완료 조건

- Agentforce가 합성 Brief를 실제 호출해 Draft를 만들고, 승인 근거 연결과 human review가 Salesforce에 남는다.
- 승인된 초안과 사람 검토 전 초안의 외부 발송이 모두 0건이다.
- Salesforce Flow가 지정 Slack test channel에 미션 알림을 보내고 Slack Workflow Builder 제출이 Salesforce에 중복 없이 기록된다.
- Slack에서 Agentforce를 @mention/앱 호출해 질문하고, 역할에 허용된 데이터만 응답하며 거부/오류는 안전하게 처리된다.
- Salesforce/Slack 관리자 권한·제품 플랜·앱 연결·Flow run-as context·레코드 공유 기준이 문서화된다.
- Agentforce와 Slack 양쪽의 실제 레코드/메시지 상태를 재조회해 증거를 남긴다. 스크린샷 하나 또는 설정 완료 화면만으로 통과 처리하지 않는다.
