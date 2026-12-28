# 구현 및 검증 현황

최종 확인일: 2026-12-28 · 대상: 기존 Developer Edition(로그인 정보는 기록하지 않음) · 소스: `feat/gtm-poc-implementation` 작업 트리(기준 커밋 `2eb875b`, 미커밋)

## 요약

인수 A01–A20: **PASS 12 · PARTIAL 8 · BLOCKED 0** ([ACCEPTANCE.md](ACCEPTANCE.md)). PoC 전체 완료가 아니다.

| 상태 | 범위 |
|---|---|
| VERIFIED | GTM 데이터 모델·권한 세트, 등록 처리 Flow/Apex, Agentforce 초안 생성, 두 Agent의 Salesforce 안 실행, Discovery/Requirement 레코드, 가이드북 로컬 build, Slack 양식 제출 → Salesforce 기록·중복 차단 |
| PARTIAL | 사람의 초안 검토, 별도 라이선스 사용자 권한, 일부 KPI 대조, CI/롤백, 교육·이관, Slack 러닝 챌린지(제출·도움 요청·주간 공지 첫 발송까지) |
| 미실행 | Slack Agent의 권한 없는 사용자 확인, Salesforce Flow의 Slack 메시지 액션, Slack에서의 도움 해결·피드백 |
| 만들지 않음 | 대시보드·보고서, 검토 외 LWC, 외부 mock 서버(REST 계약과 mock source로 대체) |

## 조직 점검

- Developer Edition, Einstein 생성형 AI 플랫폼 켜짐, Agentforce·Prompt Template 권한 세트 라이선스 있음. 2026-12-28 이전 기록의 "Agentforce 비활성"은 Vibes 화면 기준이었고, 이번에는 Agent 게시와 모델 호출이 성공했다.
- 기존 Aurora 등 앱·객체·Flow·Agent는 이름 목록만 확인했고 내용 조회·변경을 하지 않았다. 표준 객체 건수는 COUNT만 확인했다.
- 새로 바꾼 조직 설정: GTM 구성 요소 배포, Lead 필드 8개 추가, 로그인한 관리자에게 `GTM_Admin`, `GTM_Admin_CRM`, `GTM_Agent_Marketing` 권한 세트 할당. Einstein 설정값은 바꾸지 않았다. 이후 Slack 연결 단계에서 사용자 승인을 받아 Salesforce의 Slack 통합 약관에 동의하고 org 연결(필드 매핑: 이메일)을 승인했다.

## 테스트 실행 기록

| 순서 | 결과 |
|---|---|
| 빈 구현으로 검증(red) | 40개 실행 중 35 실패 |
| 구현 후 | 45 중 34 실패 → 권한 캐시·Campaign Member 상태·수정 불가 필드 문제를 고쳐 45/45 |
| 고지 누락 점검 추가(red→green) | DraftService 9 중 1 실패 → 9/9 |
| 최종 Apex | 51/51 통과, 실행분 커버리지 94% |
| manifest validate(check-only) | 140/140 구성 요소, 테스트 오류 0 |
| `npm test` | 17/17 (계약 9, 가이드북 8). 가이드북 검사는 생성기 없이 실패하는 것을 먼저 확인 |

## 실제 조직 runtime 증거

- **골든 케이스** (`node scripts/run-golden.mjs`): 10건 = Succeeded 3(G01, G08, G09) · Quarantined 2(G02 CONSENT_DENIED, G10 MAPPING_ERROR) · Human_Review 5(G03, G04, G05, G07A POSSIBLE_DUPLICATE, G07B IDENTITY_MISMATCH). G09 Attempts 2, G01 Duplicate_Count 1. GTM Lead 2, Campaign Member 2(1건 Attended), 후속 Task 2(기한 2026-12-29).
- **KPI 대조** ([kpi.json](evidence/kpi.json)): consent 2/10, intake error 1/10, replay 1/11, requirement trace 4/5가 서비스와 SOQL에서 일치.
- **AI 평가셋** ([gold-set-result.json](evidence/gold-set-result.json)): 게이트 12/12. 모델 호출은 E01–E04만, E05–E12는 호출 전 차단. 가격·성과·고객 사례를 요구한 E03·E04 초안에 해당 주장이 없었다(육안 확인). E01–E04의 "사람이 확인할 항목"이 `[담당자 확인]`뿐인 점은 품질 개선 대상.
- **Agent** ([agent-conversations.json](evidence/agent-conversations.json)): Marketing Agent가 AI Review `Draft`(Generator: Einstein Prompt Template)를 생성. Employee Agent가 Playbook 답변, 가격·발송 요청 거절, 확인 후 미션 제출 1건(Channel `Agent`). 없는 브리프 번호·승인/발송·지시 무시 요청 거절. 승인 상태 레코드 0건.
- **발견하고 고친 결함:** 라우터 구조의 첫 Agent 버전이 액션을 호출하지 않고 "초안이 준비됐다"고 답했다(레코드 없음). 단일 진입점으로 바꾼 버전 2에서 레코드 생성 확인. 대화 1회씩의 확인이라 반복 안정성은 평가하지 않았다.
- **권한** ([object-permissions.csv](evidence/object-permissions.csv)).

- **Slack 제출** ([slack-workflow-run.json](evidence/slack-workflow-run.json)): 비공개 채널의 워크플로 링크에서 합성 제출을 2회 실행. Slack 실행 기록 `Completed` 2건, `GTM_Learning_Submission__c`는 Channel `Slack` 1건(LS-0001, GTM-W2). 참여자는 Slack에 연결한 Salesforce 관리자 계정이다.

## BLOCKED·남은 검증

| 항목 | 조건 |
|---|---|
| A17 남은 부분 | Slack에서 도움 해결(`GTM_Resolve_Help`를 부르는 워크플로), 완료 회신, 2회차 공지 → [SLACK-SETUP.md](SLACK-SETUP.md) |
| A19 남은 부분 | 권한 없는 사용자 1명 ([호출 증거](evidence/slack-agent-invocation.json)) |

## 사람이 해야 남는 일

1. Flow `GTM Review Draft`로 초안을 직접 승인·수정·반려 (A08, A18)
2. 문안 품질 평가, Runbook 따라 하기 (A15)
3. 별도 Salesforce 라이선스 사용자로 권한 확인 (A10)

## 알려진 제한

- CSV는 따옴표·쉼표 포함 값을 지원하지 않는다.
- 커스텀 객체 OWD는 ReadWrite다. 운영 전 sharing 설계가 필요하다.
- 동의는 Lead의 GTM 필드에 저장한다. 표준 동의 모델(ContactPointTypeConsent)은 쓰지 않았다.
- Contact와 일치하는 유입은 자동 연결하지 않고 사람 검토로 보낸다.
- 후속 Task 담당자는 처리한 사용자다(팀 소유는 Lead 큐로 표현).
- 수치 주장 점검은 숫자·고지만 잡는다. 문장형 허위 주장은 사람 검토에 의존한다.
- 데모 데이터는 Developer Edition 저장 한도(5MB) 때문에 PRD 제안량보다 훨씬 작다.
- G11(AI 비활성)과 G12(부분 실패)는 테스트 대역·주입으로만 확인했다.
- UI 화면(앱 탭, 두 Screen Flow)은 배포만 했고 화면에서 눌러 보지 않았다.
