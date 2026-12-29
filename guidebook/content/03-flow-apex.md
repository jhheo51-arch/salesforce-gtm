---
title: 실습 3 · 등록 검증과 담당자 인계
nav: 3. 마케팅 인계 Flow/Apex
order: 13
status: IN PROGRESS
checked: 2026-12-28
---
## 무엇을 배우나

CSV/mock API 유입을 동의·필수값·중복·지원 분기로 처리하고 Campaign Member 상태와 후속 Task를 만든다. 결정은 모두 규칙이 하고 예외는 사람이 본다.

## 완료 결과

- Flow `GTM_Registration_Intake`(Received 건 처리), Apex `GTM_RegistrationService`, REST `/gtm/registrations`
- 합성 입력 [registrations.csv](../../data/synthetic/registrations.csv)
- Campaign Member(Registered/Attended), 다음 영업일 기한 Task

## 사전 조건

- 실습 2 VERIFIED
- 시드: `sf apex run -o gtm-dev -f scripts/apex/seed.apex`

## 안전 경계

- `@example.test` 이외 이메일은 격리
- GTM_Synthetic__c 가 아닌 기존 Lead/Contact는 수정하지 않고 사람 검토
- 메일·Slack 발송 없음

## 따라 하기

1. 시드 실행
2. `node scripts/run-golden.mjs -o gtm-dev`
3. `GTM Workspace` 앱의 GTM Integration Run 탭에서 상태·사유 확인

| 케이스 | 입력 | 기대 상태 / 사유 |
|---|---|---|
| G01 | 정상 | Succeeded |
| G02 | 동의 거부 | Quarantined / CONSENT_DENIED |
| G03 | 동의 미확인 | Human_Review / CONSENT_UNKNOWN |
| G04 | 필수값 누락 | Human_Review / MISSING_REQUIRED |
| G05 | 미지원 지역 | Human_Review / UNSUPPORTED_SEGMENT |
| G06 | 같은 요청 ID 재전송 | 기존 결과, Duplicate_Count 증가 |
| G07 | 유사 중복 | POSSIBLE_DUPLICATE, IDENTITY_MISMATCH |
| G08 | 참석 갱신 | 같은 Campaign Member가 Attended |
| G09 | source timeout 후 재처리 | Attempts 2, Succeeded |
| G10 | 손상 행 | Quarantined / MAPPING_ERROR |
| G11 | AI 비활성 | 4차시의 AI_Unavailable (테스트 대역으로 확인) |
| G12 | 저장 단계 부분 실패 | Failed + Last_Stage, 재처리 (Apex 테스트) |

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: G01–G10, G12를 실패하는 Apex 테스트로 먼저 쓰고 GTM_RegistrationService와 record-triggered Flow를 구현해. 파일 범위: force-app의 GTM_Registration*, flows. 제외: 자동 병합, 외부 callout, 발송. 수용 기준: 200건 bulk 포함 테스트 통과 후 실제 조직에서 레코드 재조회.
```

## 계획 검토 지점

- 비합성 레코드를 update 하는 경로가 없는가
- 부분 실패가 Succeeded로 끝나지 않는가
- 시드가 만드는 레코드 수

## 검증

```powershell
node scripts/kpi.mjs -o gtm-dev
```

### 성공하면 이렇게 보인다

시나리오 10건이 성공 3, 격리 2, 사람 검토 5로 나뉜다. KPI 명령은 항목마다 `MATCH`를 낸다.

```text
MATCH    consent_exception service [ 2, 10 ] soql [ 2, 10 ]
MATCH    intake_error service [ 1, 10 ] soql [ 1, 10 ]
MATCH    replay service [ 1, 11 ] soql [ 1, 11 ]
MATCH    requirement_trace service [ 4, 5 ] soql [ 4, 5 ]
```

`replay`의 숫자는 시나리오를 다시 실행한 횟수에 따라 커진다. 위는 참조 구현의 값이다.

## 기대 결과와 증거

골든 G01–G10의 실제 상태·사유 일치, 입력 10 = 성공 3 + 격리 2 + 검토 5, [실행 증거](../../docs/IMPLEMENTATION-STATUS.md). 관련 인수 기준: A01, A02, A03, A04, A05, A09, A11, A12, A16.

## 문제 해결/복구

Failed 건은 `GTM_RegistrationService.retry`(최대 3회, 이후 Dead_Letter). 같은 CSV를 다시 넣어도 요청 ID로 막히므로 안전하다. 수정이 필요한 행은 새 요청 ID로 보낸다. CSV는 따옴표·쉼표 포함 값을 지원하지 않는다.

## 완료 체크리스트

- [x] Apex 테스트와 G01–G10 runtime
- [x] G12 부분 실패 (Apex 테스트만)
- [ ] 역할별 사용자 화면 확인 (A10 부분)
- [ ] rollback 실제 실행 (A14 부분)
- [x] 다음 차시 진입 가능
