# PRD 수용·검증 기준

PRD 요구사항은 `FR-xx` ID와 연결한다. 모든 시스템 레코드·사용자·연동 데이터는 합성 데이터만 쓴다. 2026-12-28 현재 PASS 12, PARTIAL 8, BLOCKED 0이며 PoC 전체 완료가 아니다. 실행 근거는 [`IMPLEMENTATION-STATUS.md`](IMPLEMENTATION-STATUS.md)에 분리해 기록한다.

## 시나리오 수용 테스트

| ID | 기능 | 통과 조건 | 증거/상태 |
|---|---|---|---|
| A01 | Campaign 이벤트 등록 | 합성 등록이 정확한 Campaign/CampaignMember/Lead 또는 Contact로 연결되고 출처가 남는다. | PASS: 골든 G01 레코드 재조회(Lead, Campaign Member, 출처) |
| A02 | 재전송·중복 유입 | 같은 외부 요청 ID를 반복 처리해도 duplicate 레코드가 생기지 않고 처리 이력이 추적된다. | PASS: 같은 요청 ID 재전송 후 Lead·Task 증가 0, Duplicate_Count 기록. REST 계약은 Apex 테스트 |
| A03 | 동의 통제 | 미동의·미확인 상태는 외부 마케팅 전송과 AI 생성 후보에서 차단되고 검토 사유가 남는다. | PASS: G02 격리, G03 사람 검토, AI 게이트 E11·E12 Blocked |
| A04 | 결정적 라우팅 | 지원 지역·관심 입력은 정해진 경로를 받고 누락/미지원은 HUMAN_REVIEW로 간다. | PASS: G01·G05 runtime, Apex 테스트 |
| A05 | 후속 Task/SLA | 라우팅된 건에 책임자·다음 행동·정책에 따른 응답 목표가 연결된다. | PASS: 담당자·다음 영업일 기한·출처가 있는 Task 재조회 |
| A06 | Discovery·Requirement | 요구사항, 우선순위, fit/gap, 수용 기준, Salesforce 기능, 테스트 증거를 연결한다. | PASS: 합성 Discovery 1·Requirement 5(SSO는 Blocked로 표시). 사용자 UAT 미실행 |
| A07 | Agentforce 실제 실행 | Agentforce Marketing Enablement Agent가 승인 근거를 바탕으로 합성 캠페인/이벤트 초안을 생성하고 CRM에 Draft 상태로 저장한다. | PASS: Agentforce-enabled org에서 실제 prompt/agent 호출·저장 검증(Agent가 AI Review Draft 생성) |
| A08 | AI 검토·평가 | 승인 근거·프롬프트 버전·사람 검토/수정/반려를 남기고 합성 gold-set의 안전·품질을 평가한다. | PARTIAL: 평가셋 게이트 12/12, 프롬프트 버전 기록, 검토 로직 테스트. 사람의 검토 결정과 문안 품질 평가는 대기 |
| A09 | 연동 장애·재처리 | 장애, retry 상한, idempotency, 오류 큐, 복구 대사가 확인된다. | PASS: G09 timeout 재처리 runtime, 상한·Dead_Letter·부분 실패는 Apex 테스트 |
| A10 | 보안·역할 접근 | Marketing, Sales/PreSales, Admin 역할이 필요한 필드만 보고 수정한다. | PARTIAL: Platform 라이선스 테스트 사용자로 커스텀 객체 CRUD/FLS 확인. Marketing/Sales 라이선스 별도 사용자와 record sharing 제한은 미검증(OWD ReadWrite) |
| A11 | 데이터 이관·대사 | 입력/성공/실패 건수가 일치하고 누락·중복·잘못된 매핑이 오류 보고에 남는다. | PASS: 입력 10 = 성공 3 + 격리 2 + 사람 검토 5 |
| A12 | 리포트 계산 | KPI의 분자·분모·기간·제외 조건이 정의되고 원본 합성 레코드에서 재계산된다. | PARTIAL: 정의(METRICS.md)와 4개 지표 SOQL 재계산 일치. 나머지 지표 대조·보고서 없음 |
| A13 | 요구사항 추적성 | 모든 P1 요구사항이 설계, 테스트, 실행 증거 또는 blocked 상태와 연결된다. | PASS: TRACEABILITY.md에 FR별 설계·테스트·상태 연결 |
| A14 | CI·배포·롤백 | 깨끗한 checkout에서 검증 가능하고 배포 승인·롤백·릴리스 기록이 있다. | PARTIAL: manifest 140개 validate와 테스트 통과, 로컬 복사본 검사. GitHub Actions는 Node 검사만 실행(Apex는 CI에서 실행하지 않음), 빈 조직 배포·롤백 실행은 안 함 |
| A15 | 교육·운영 이관 | 역할별 Playbook, 관리자 Runbook, 알려진 제한, 문의·개선 절차를 사용자/관리자가 따라갈 수 있다. | PARTIAL: Runbook·Playbook·가이드북 작성. 사용자/관리자가 따라 해 본 검증 없음 |
| A16 | 반복 마케팅 작업 자동화 | 합성 이벤트의 검증, Campaign Member 상태 갱신, 후속 Task 생성이 Flow/Apex 규칙으로 실행되고 예외는 사람 검토로 빠진다. | PASS: record-triggered Flow가 검증·Campaign Member·Task 처리, 예외는 사람 검토 |
| A17 | Ohana Slack 러닝 챌린지 | 4주 미션 공지·제출·도움 요청·완료/피드백이 실제 Slack workspace에서 자동화되고 Salesforce에서 상태를 추적한다. | PARTIAL: Slack 샌드박스에서 양식 제출→Flow→Salesforce 1건(Channel Slack), 같은 제출 재실행에도 1건. Workflow Builder 예약 공지 첫 발송 확인(2회차 미확인). 제출 양식 연결 오류를 단계 재생성으로 해결한 뒤 Slack 도움 요청 1건(Help_Open). Slack 양식 피드백 1건(`Feedback_Given`). Slack 워크플로 `GTM Help Resolve`로 도움 해결 1건(LS-0002 `Help_Resolved`, 결과 채널 게시). 완료 제출 1건(LS-0005)에 제출자 DM 회신 확인. 남음: 2회차 주간 공지, 연결 관리자 외 사용자. [증거](evidence/slack-help-feedback.json) |
| A18 | Agentforce AI workflow와 enablement | 승인 입력→근거→초안→사람 검토→피드백 흐름이 실제 Agentforce로 동작하고 사용자가 AI 제한/수동 절차를 설명한다. | PARTIAL: 실제 Agentforce 생성까지 확인. 사람 승인·피드백과 사용자의 수동 절차 설명 대기 |
| A19 | Agentforce in Slack | 승인된 Slack 테스트 채널에서 직원 Agentforce Agent를 호출하고 허용된 답변/Flow만 실행하며 Salesforce 권한을 따른다. | PARTIAL: 비공개 테스트 채널에서 호출해 Playbook 답변, 발송 요청 거절, 확인 후 제출을 확인(중복 요청은 "이미 접수"로 3건 유지, 새 요청은 `Help_Open` 1건 생성, Channel `Agent`). 권한 없는 사용자 확인은 미실행. 앞선 `Access restricted`는 이후 사라짐(원인 미확인). [증거](evidence/slack-agent-invocation.json) |
| A20 | Workshop guidebook | 한국어 정적 사이트가 로컬 build/preview되고, 실습 0–8이 각 acceptance ID·선행 조건·Claude prompt·검수/readback·복구와 연결된다. | PASS: 로컬 build/preview, 링크·차시·acceptance 검사 테스트, 브라우저에서 검색·모바일·키보드 확인 |

## 현재 Salesforce runtime evidence

- Developer Edition에서 Apex 테스트 51/51 통과, 실행분 커버리지 94%.
- 골든 G01–G10 상태·사유 재조회, Agentforce Draft 생성, 두 Agent preview 확인. 상세: [`IMPLEMENTATION-STATUS.md`](IMPLEMENTATION-STATUS.md).

## 금지된 성공 판정

- 정적 문서/화면만으로 Salesforce runtime 기능 완료라고 표시
- AI가 동의·자격·담당자·최종 승인·가격·발송을 결정하거나 검토 전 콘텐츠를 외부 전송
- 합성 데이터를 실제 고객/직원 생산성·전환·ROI 결과로 표현
- Agentforce/Marketing Cloud/Data Cloud/Slack 권한이 확인되지 않았는데 사용했다고 주장
- 합성 테스트 통과를 고객 운영 환경 성능·보안·규제 적합성 보증으로 확대 해석

## 실행 증거 형식

각 실행에는 일시, 대상 org 유형(로그인 URL/사용자명 없이), source revision, 명령·테스트, 입력 fixture ID, 예상·실제 결과, 재조회 근거, 오류, 권한, 제한을 기록한다. 인증 토큰·세션 주소·실사용자/고객 데이터는 문서·Git에 저장하지 않는다.
