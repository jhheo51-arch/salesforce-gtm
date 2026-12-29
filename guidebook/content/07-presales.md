---
title: 실습 7 · Discovery에서 제안까지
nav: 7. PreSales Discovery와 제안
order: 17
status: IN PROGRESS
checked: 2026-12-28
---
## 무엇을 배우나

Discovery의 문제·제약·성공 기준을 요구사항, fit/gap, 데모, 테스트 증거로 잇고 확인 안 된 것은 가설·보류로 남긴다.

## 완료 결과

- 합성 Account·Opportunity·Discovery 1건, Requirement 5건(1건은 Blocked: SSO)
- [데모 시나리오](../../docs/PRESALES-DEMO.md), [추적표](../../docs/TRACEABILITY.md)

## 사전 조건

- 실습 3 결과(캠페인 출처)
- GTM PreSales 또는 Admin 권한

## 안전 경계

- 가상 견적·ROI를 실제 제안 수치처럼 쓰지 않는다
- 제품 라이선스 조건은 확인한 것만 단정한다

## 따라 하기

1. 시드 실행(3차시와 동일)
2. Discovery 레코드에서 캠페인·기회·요구사항 연결 확인
3. 데모 8단계를 10분 안에 리허설
4. 기술 반론(중복, 동의, SSO, AI 근거)에 답 준비

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: 합성 Discovery에서 요구사항별 fit/gap, 데모 장면, 테스트 증거, 위험을 점검해 빠진 연결을 채워. 제외: 가격·공수 단정. 수용 기준: P0/P1 요구사항마다 설계 링크와 증거 또는 Blocked 사유.
```

## 계획 검토 지점

- 증거 없이 Verified로 표시된 항목
- 라이선스를 가정한 문장

## 검증

```text
SELECT Priority__c, Fit_Gap__c, Status__c, Design_Link__c, Test_Evidence__c FROM GTM_Requirement__c ORDER BY Priority__c
```

### 성공하면 이렇게 보인다

위 조회에 요구사항 5건이 나온다. 참조 구현은 P0 2건과 P1 1건이 `Verified`, P1 1건이 `Designed`, P1 1건이 `Blocked`(SSO)였다.

## 기대 결과와 증거

P0/P1 5건 중 4건에 설계·증거, 1건(SSO)은 고객 IdP 미정으로 Blocked. [실행 증거](../../docs/IMPLEMENTATION-STATUS.md). 관련 인수 기준: A06, A13.

## 문제 해결/복구

연결이 빠지면 Status를 Open으로 되돌리고 담당자를 적는다. 시드는 Discovery가 이미 있으면 다시 만들지 않는다.

## 완료 체크리스트

- [x] 레코드와 추적 재조회
- [ ] 사용자 UAT (미실행)
- [x] 8차시 진입 가능
