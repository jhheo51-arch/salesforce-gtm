---
title: 실습 5 · Salesforce–Slack 자동화
nav: 5. Slack 연결과 자동화
order: 15
status: IN PROGRESS
checked: 2026-12-28
---
## 무엇을 배우나

미션 공지 → 제출·도움 요청 → Salesforce 기록 → 완료 공유의 왕복을 만든다. 참조 구현은 주간 공지 첫 발송, 제출·도움 요청·도움 해결·피드백의 Salesforce 기록과 완료 제출의 DM 회신을 확인했다. 2회차 공지 확인이 남았다.

## 완료 결과

- (확인됨) Workflow Builder 예약 공지의 첫 발송
- (대기) 리마인더
- (확인됨) Workflow Builder 폼 → Salesforce Flow 실행, 같은 제출 재실행에도 1건
- (준비됨) `GTM_Submit_Mission`·`GTM_Resolve_Help` Flow, 미션 4건, 중복 방지 키

## 사전 조건

- Slack 워크스페이스(Workflow Builder 가능한 유료 플랜 또는 무료 개발자 샌드박스)와 내부 테스트 채널
- Salesforce 관리자와 Slack 워크스페이스 관리자의 연결 승인(OAuth)
- Salesforce의 Slack 설정(Guided Setup)과 Flow Slack actions 권한

## 안전 경계

- 내부 테스트 채널만. Slack Connect 채널 금지
- 메시지에는 미션 키와 링크만
- 첫 실제 메시지를 보내기 전에 채널과 문구를 확인받는다

## 따라 하기

자세한 순서는 [Slack 설정 안내](repo:docs/SLACK-SETUP.md)를 따른다. 참조 구현은 1–3단계를 개발자 샌드박스에서 실행했다. 4단계는 Salesforce Flow 대신 Workflow Builder 예약 실행으로 했다(org에서 Slack 메시지 액션이 보이지 않았다).

1. Salesforce Setup에서 Slack 연결
2. Workflow Builder 폼: 미션 키, 유형, 내용
3. 폼 단계에서 `GTM_Submit_Mission` 실행(요청 키는 비움, channel=Slack)
4. Workflow Builder 예약 실행으로 주간 공지 발송
5. 제출 워크플로의 `Run a Flow` 뒤에 결과를 제출자에게 DM으로 보내는 단계 추가
6. 도움 해결 워크플로: 제출 번호·답변 양식 → `GTM_Resolve_Help` → 결과를 테스트 채널에 게시

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: docs/SLACK-SETUP.md에 따라 테스트 채널 하나로 공지→제출→기록을 연결해. 시작 전에 연결 상태·플랜·권한을 확인하고 없으면 BLOCKED로 보고해. 수용 기준: 실제 Slack 메시지와 GTM_Learning_Submission__c를 모두 재조회, 같은 제출 재전송 시 레코드 1건.
```

## 계획 검토 지점

- 대상 채널 이름과 메시지 원문
- 연결 사용자의 권한 범위
- 재시도 시 중복 게시 방지

## 검증

```text
SELECT Mission__r.Mission_Key__c, Type__c, Channel__c, Request_Key__c FROM GTM_Learning_Submission__c WHERE Channel__c = 'Slack'
```

## 기대 결과와 증거

실행 2회 `Completed`, Salesforce 레코드 1건(Channel `Slack`). [실행 증거](repo:docs/evidence/slack-workflow-run.json). [공지 증거](repo:docs/evidence/slack-weekly-announce.json). [피드백 증거](repo:docs/evidence/slack-help-feedback.json). 관련 인수 기준: A17(PARTIAL).

## 문제 해결/복구

제출 양식에 `Connect your external account`가 보이면 Salesforce 계정을 다시 연결한다. 게시 버전에 반영되지 않으면 `Run a Flow` 단계를 다시 만들어 게시한다. 그 전까지는 Salesforce의 `GTM Mission Form` 화면으로 제출한다(수동 경로). 수동 경로 성공은 A17 통과가 아니다.

## 완료 체크리스트

- [x] Slack 연결
- [x] 공지→응답→추적 왕복 (1회차)
- [ ] 2회차 주간 공지 확인
- [x] Salesforce 수신 Flow와 Apex 테스트
- [x] 도움 요청을 Slack에서 확인
- [x] 피드백을 Slack에서 확인
- [x] 도움 해결을 Slack에서 확인
- [x] 완료 제출의 DM 회신 확인
