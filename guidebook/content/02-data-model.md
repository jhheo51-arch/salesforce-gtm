---
title: 실습 2 · 합성 CRM 데이터 모델
nav: 2. 합성 CRM 데이터 모델
order: 12
status: VERIFIED
checked: 2026-12-28
---
## 무엇을 배우나

표준 객체(Campaign, CampaignMember, Lead, Task, Account, Opportunity)에 GTM 객체 7개를 붙이고, 동의의 상태·시점·출처를 잃지 않게 저장한다. 3차시 자동화가 이 모델을 쓴다.

## 완료 결과

- `GTM_Marketing_Brief__c`, `GTM_AI_Review__c`, `GTM_Integration_Run__c`, `GTM_Discovery__c`, `GTM_Requirement__c`, `GTM_Learning_Mission__c`, `GTM_Learning_Submission__c`
- Lead 필드 8개, 큐 `GTM_Korea_PreSales`, 앱 `GTM Workspace`
- 권한 세트 4종과 CRM 권한 3종, [데이터 사전](../../docs/DATA-DICTIONARY.md)

## 사전 조건

- 실습 1의 조직 점검
- System Administrator

## 안전 경계

- manifest는 명시적 이름만 사용(와일드카드 금지)
- rollback: GTM_ 구성 요소만 [destructive 목록](../../manifest/rollback/destructiveChanges.xml)으로 제거. 데이터 삭제를 동반하므로 실행 전 확인

## 따라 하기

1. `node scripts/gen-metadata.mjs` 로 객체·권한·사전 생성
2. 배포(아래 명령)
3. `sf org assign permset -o gtm-dev -n GTM_Admin -n GTM_Admin_CRM`

Windows에서 생성 스크립트를 돌린 뒤 `git status`에 많은 파일이 수정됨으로 보일 수 있다. 줄바꿈 차이라 `git diff --ignore-space-at-eol`에는 내용 변화가 없어야 한다.

```powershell
sf project deploy start -o gtm-dev -x manifest/package.xml -l RunSpecifiedTests -t GTM_RegistrationServiceTest -t GTM_DraftServiceTest -t GTM_ReviewServiceTest -t GTM_MissionServiceTest -t GTM_MetricsAccessTest -t CampaignPilotRoutingTest -t GTM_HelpServiceTest
```

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: docs/PRD.md 7장의 데이터 모델을 GTM_ 접두어 메타데이터로 구현해. 포함: 객체·필드·관계·FLS 권한 세트·데이터 사전. 제외: 기존 객체 수정(Lead 신규 필드만 허용). 수용 기준: validate 성공, 권한 세트별 CRUD가 사전의 매트릭스와 일치.
```

## 계획 검토 지점

- 배포 대상 목록에 GTM_/CampaignPilot 이외 이름이 없는가
- Lead에 추가되는 필드 목록
- 삭제 작업이 없는가

## 검증

`sf data query -o gtm-dev -q "SELECT Parent.Name, SobjectType, PermissionsCreate, PermissionsEdit FROM ObjectPermissions WHERE Parent.Name LIKE 'GTM%'"` 결과를 데이터 사전 매트릭스와 대조한다.

### 성공하면 이렇게 보인다

배포 결과가 성공이고 테스트 실패가 0이다. 참조 구현은 구성 요소 140/140, 테스트 45/45였다. Setup의 객체 관리자에서 `GTM`으로 검색하면 객체 7개가 보인다.

## 기대 결과와 증거

manifest 140개 구성 요소 검증 성공, [권한 재조회 CSV](../../docs/evidence/object-permissions.csv), [실행 증거](../../docs/IMPLEMENTATION-STATUS.md). 관련 인수 기준: A01, A10.

## 문제 해결/복구

API 68.0에서 Apex는 기본이 사용자 모드라 권한 세트가 없으면 "fields being inaccessible" 오류가 난다. 권한 세트 할당을 확인한다. 테스트에서는 할당 뒤 `System.runAs` 안에서 실행해야 반영된다.

## 완료 체크리스트

- [x] 배포와 테스트
- [x] 권한 재조회
- [ ] Salesforce 라이선스의 별도 Marketing/Sales 사용자로 화면 확인 (여분 라이선스 없음)
- [x] 다음 차시 진입 가능
