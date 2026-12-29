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

아래 값은 참조 구현에 게시된 워크플로를 그대로 옮긴 것이다. 버튼 이름은 2026-12 영문 화면 기준이며, 빈 워크스페이스에서 이 순서를 처음부터 다시 실행해 본 적은 없다. 화면이 다르면 [Slack 설정 안내](../../docs/SLACK-SETUP.md)와 공식 문서를 확인한다.

### 0. 먼저 끝낼 것

- 2차시 배포(Flow `GTM_Submit_Mission`, `GTM_Resolve_Help`)와 `GTM_Admin` 권한 세트 할당
- 3차시 시드 실행. 미션 4건(`GTM-W1`–`GTM-W4`)이 없으면 제출이 실패한다

### 1. 워크스페이스와 채널

1. 유료 워크스페이스가 없으면 [Slack Developer Program](https://api.slack.com/developer-program)에 가입하고 개발자 샌드박스를 만든다. 가입·약관 동의는 본인이 한다
2. 비공개 채널 `ai-learning-challenge`를 만든다
3. Salesforce Setup의 Slack 설정과 Slack 관리자 화면의 `Salesforce organizations`에서 조직을 연결한다. 양쪽 승인은 관리자가 직접 한다

### 2. 워크플로 `GTM Mission Submit`

`Agents & tools` → `New` → `Workflow`에서 만든다. 시작 방식은 `Starts from a link in Slack`이다.

1단계 `Collect info in a form`:

| 질문 | 형식 | 선택지 |
|---|---|---|
| Mission key | 목록에서 선택 | `GTM-W1`, `GTM-W2`, `GTM-W3`, `GTM-W4` |
| Submission type | 목록에서 선택 | `Completion`, `Help_Request`, `Feedback` |
| Content (synthetic data only) | 긴 글 | – |

선택지는 철자까지 똑같이 넣는다. Flow가 이 값을 그대로 저장한다.

2단계 Salesforce의 `Run a Flow`. 처음 추가할 때 Salesforce 커넥터를 승인하고 본인 계정을 연결한다. Flow는 `GTM Submit Mission`을 고른다.

| Flow 입력 | 넣을 값 |
|---|---|
| missionKey | 양식 답변 Mission key |
| submissionType | 양식 답변 Submission type |
| content | 양식 답변 Content |
| requestKey | 비움 |
| channel | `Slack` |

3단계 `Send a message to a person`: 대상은 `Person who used this workflow`, 내용은 아래 문구 뒤에 Flow 결과 `message` 변수를 넣는다.

```text
[GTM PoC] 
```

`Publish` 후 링크를 복사하고 채널의 `Workflows` 탭에 추가한다.

### 3. 워크플로 `GTM Help Resolve`

시작 방식은 위와 같다.

1. 양식: `Submission number (LS-0000)`(짧은 글), `Answer (synthetic data only)`(짧은 글)
2. `Run a Flow` → `GTM Resolve Help`: `submissionNumber`에 첫 답변, `feedback`에 두 번째 답변
3. `Send a message to a channel` → `ai-learning-challenge`, 내용은 `[GTM PoC] ` 뒤에 Flow 결과 `message`
4. 게시하고 채널의 `Workflows` 탭에 추가한다. 여럿이 쓰면 실행 권한을 답변 담당자로 좁힌다

### 4. 워크플로 `GTM Weekly Announce`

시작 방식은 `On a schedule`, 매주 월요일이다. 단계는 `Send a message to a channel` 하나다. 마지막 줄의 `<제출 워크플로 링크>`는 2번에서 복사한 내 링크로 바꾼다. 링크는 저장소에 적지 않는다.

```text
[GTM PoC · 합성 데이터만] Ohana AI·자동화 러닝 챌린지 주간 공지
• GTM-W1 안전한 AI 입력
• GTM-W2 승인 근거로 Agentforce 초안 만들기
• GTM-W3 Flow/Slack 자동화 사례
• GTM-W4 결과 공유·회고
이번 주 미션을 마치면 GTM Mission Submit으로 제출(Completion)하고, 막히면 Help_Request를 남겨 주세요. 실제 고객 정보는 쓰지 않습니다.
<제출 워크플로 링크>
```

참조 구현에서는 줄바꿈이 한 문단으로 합쳐져 게시됐다. 첫 발송 전에 채널과 문구를 확인받고, 4주 뒤 게시를 해제한다.

### 5. 왕복 확인

1. `GTM Mission Submit`에서 `GTM-W1` / `Help_Request`를 제출한다 → 접수 DM, 상태 `Help_Open`
2. 아래 검증 쿼리로 제출 번호(`Name`)를 확인한다
3. `GTM Help Resolve`에 그 번호를 넣는다 → 채널에 해결 메시지, 상태 `Help_Resolved`
4. 1번과 같은 내용을 다시 제출한다 → "이미 접수된 제출입니다.", 레코드는 늘지 않는다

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
SELECT Name, Mission__r.Mission_Key__c, Type__c, Status__c, Channel__c FROM GTM_Learning_Submission__c WHERE Channel__c = 'Slack'
```

### 성공하면 이렇게 보인다

제출하면 워크플로 이름으로 DM이 온다.

```text
[GTM PoC] 접수했습니다.
```

도움 요청을 해결하면 채널에 아래처럼 올라온다. 번호는 내 레코드의 번호다.

```text
[GTM PoC] LS-0002 도움 요청을 해결 처리했습니다.
```

## 기대 결과와 증거

참조 구현: 같은 제출 2회 실행에 레코드 1건(Channel `Slack`). [실행 증거](../../docs/evidence/slack-workflow-run.json). [공지 증거](../../docs/evidence/slack-weekly-announce.json). [피드백 증거](../../docs/evidence/slack-help-feedback.json). 관련 인수 기준: A17(PARTIAL).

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
