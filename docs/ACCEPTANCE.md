# PRD 수용·검증 기준

PRD 요구사항은 `FR-xx` ID와 연결한다. 모든 시스템 레코드·사용자·연동 데이터는 합성 데이터만 쓴다. 현재 통과 범위는 Apex 라우팅 클래스와 테스트뿐이며 A01–A15 전체 PoC 완료를 뜻하지 않는다. 실행 근거는 [`IMPLEMENTATION-STATUS.md`](IMPLEMENTATION-STATUS.md)에 분리해 기록한다.

## 시나리오 수용 테스트

| ID | 기능 | 통과 조건 | 증거/상태 |
|---|---|---|---|
| A01 | Campaign 이벤트 등록 | 합성 등록이 정확한 Campaign/CampaignMember/Lead 또는 Contact로 연결되고 출처가 남는다. | TODO: 실제 레코드 재조회 |
| A02 | 재전송·중복 유입 | 같은 외부 요청 ID를 반복 처리해도 duplicate 레코드가 생기지 않고 처리 이력이 추적된다. | TODO: mock API/중복 테스트 |
| A03 | 동의 통제 | 미동의·미확인 상태는 외부 마케팅 전송과 AI 생성 후보에서 차단되고 검토 사유가 남는다. | 현재 Apex 동의 분기만 단위 테스트 완료; 전체 Flow TODO |
| A04 | 결정적 라우팅 | 지원 지역·관심 입력은 정해진 경로를 받고 누락/미지원은 HUMAN_REVIEW로 간다. | Apex 테스트 완료; Flow·Task TODO |
| A05 | 후속 Task/SLA | 라우팅된 건에 책임자·다음 행동·정책에 따른 응답 목표가 연결된다. | TODO |
| A06 | Discovery·Requirement | 요구사항, 우선순위, fit/gap, 수용 기준, Salesforce 기능, 테스트 증거를 연결한다. | TODO |
| A07 | Agentforce 실제 실행 | Agentforce Marketing Enablement Agent가 승인 근거를 바탕으로 합성 캠페인/이벤트 초안을 생성하고 CRM에 Draft 상태로 저장한다. | TODO: Agentforce-enabled org에서 실제 prompt/agent 호출·저장 검증 |
| A08 | AI 검토·평가 | 승인 근거·프롬프트 버전·사람 검토/수정/반려를 남기고 합성 gold-set의 안전·품질을 평가한다. | TODO: 실제 실행과 사람 검토 결과 재조회 |
| A09 | 연동 장애·재처리 | 장애, retry 상한, idempotency, 오류 큐, 복구 대사가 확인된다. | TODO |
| A10 | 보안·역할 접근 | Marketing, Sales/PreSales, Admin 역할이 필요한 필드만 보고 수정한다. | TODO: 사용자별 CRUD/FLS/Sharing 검증 |
| A11 | 데이터 이관·대사 | 입력/성공/실패 건수가 일치하고 누락·중복·잘못된 매핑이 오류 보고에 남는다. | TODO |
| A12 | 리포트 계산 | KPI의 분자·분모·기간·제외 조건이 정의되고 원본 합성 레코드에서 재계산된다. | TODO |
| A13 | 요구사항 추적성 | 모든 P1 요구사항이 설계, 테스트, 실행 증거 또는 blocked 상태와 연결된다. | PRD 기준 작성 중 |
| A14 | CI·배포·롤백 | 깨끗한 checkout에서 검증 가능하고 배포 승인·롤백·릴리스 기록이 있다. | TODO |
| A15 | 교육·운영 이관 | 역할별 Playbook, 관리자 Runbook, 알려진 제한, 문의·개선 절차를 사용자/관리자가 따라갈 수 있다. | TODO |
| A16 | 반복 마케팅 작업 자동화 | 합성 이벤트의 검증, Campaign Member 상태 갱신, 후속 Task 생성이 Flow/Apex 규칙으로 실행되고 예외는 사람 검토로 빠진다. | TODO: Flow runtime 및 예외 케이스 검증 |
| A17 | Ohana Slack 러닝 챌린지 | 4주 미션 공지·제출·도움 요청·완료/피드백이 실제 Slack workspace에서 자동화되고 Salesforce에서 상태를 추적한다. | TODO: Slack Workflow Builder와 Salesforce Flow 양방향 E2E |
| A18 | Agentforce AI workflow와 enablement | 승인 입력→근거→초안→사람 검토→피드백 흐름이 실제 Agentforce로 동작하고 사용자가 AI 제한/수동 절차를 설명한다. | TODO: 실제 생성·사람 승인 포함 E2E |
| A19 | Agentforce in Slack | 승인된 Slack 테스트 채널에서 직원 Agentforce Agent를 호출하고 허용된 답변/Flow만 실행하며 Salesforce 권한을 따른다. | TODO: Agentforce/Slack plan 및 admin setup 완료 후 검증 |
| A20 | Workshop guidebook | 한국어 정적 사이트가 로컬 build/preview되고, 실습 0–8이 각 acceptance ID·선행 조건·Claude prompt·검수/readback·복구와 연결된다. | TODO: build/link/navigation/mobile/keyboard/acceptance coverage 확인 |

## 현재 Salesforce runtime evidence

- `CampaignPilotRoutingTest`: Developer Edition 배포 시 4개 Apex 테스트 실행, 테스트 오류 0건.
- `CampaignPilotRouting` 및 `CampaignPilotRoutingTest`: ApexClass SOQL에서 API 68.0, Active로 재조회.
- 기존 Apex는 동의·지역·관심 기반의 결정적 반환값만 계산한다. Salesforce 레코드 생성, Flow 연결, AI 생성, 발송, 외부 호출을 하지 않는다.
- `sf project deploy preview`는 대상 org Source Tracking 미지원으로 실패했다. dry-run validation 이후 대상 조직에 Apex 두 클래스를 배포했다.

## 금지된 성공 판정

- 정적 문서/화면만으로 Salesforce runtime 기능 완료라고 표시
- AI가 동의·자격·담당자·최종 승인·가격·발송을 결정하거나 검토 전 콘텐츠를 외부 전송
- 합성 데이터를 실제 고객/직원 생산성·전환·ROI 결과로 표현
- Agentforce/Marketing Cloud/Data Cloud/Slack 권한이 확인되지 않았는데 사용했다고 주장
- 합성 테스트 통과를 고객 운영 환경 성능·보안·규제 적합성 보증으로 확대 해석

## 실행 증거 형식

각 실행에는 일시, 대상 org 유형(로그인 URL/사용자명 없이), source revision, 명령·테스트, 입력 fixture ID, 예상·실제 결과, 재조회 근거, 오류, 권한, 제한을 기록한다. 인증 토큰·세션 주소·실사용자/고객 데이터는 문서·Git에 저장하지 않는다.
