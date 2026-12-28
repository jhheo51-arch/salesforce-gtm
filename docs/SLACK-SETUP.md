# Salesforce ↔ Slack 설정 안내 (진행 중 · 일부 검증)

상태(2026-12-28): Slack 개발자 샌드박스(기본, 약 1개월 후 보관 처리)에서 진행 중이다. A17은 미션 제출 경로와 주간 공지 첫 발송을 확인했고(PARTIAL). 제출 양식의 Salesforce 연결 오류는 단계를 다시 만들어 해결했고 도움 요청→해결(`Help_Resolved`)과 완료 제출의 DM 회신을 확인했다. A19는 채널 호출의 답변·거절·확인 후 기록 생성을 확인했다(PARTIAL, 권한 없는 사용자 확인 남음).

| 항목 | 상태 |
|---|---|
| Salesforce Slack 통합 약관 · Slack 사용자 약관 동의 | 완료(사용자 승인) |
| Developer Edition org 연결(요청 → Salesforce 승인 → Slack 활성화) | 완료 · Connected |
| 비공개 테스트 채널 `ai-learning-challenge` | 생성됨 |
| Slack↔Salesforce 사용자 인증 | Workflow Builder의 Salesforce 커넥터는 사용자 로그인으로 연결. 관리자 화면의 자동 매핑 상태는 실패였음(같은 이메일의 org 사용자가 여럿인 것으로 추정, 재확인 안 함) |
| Workflow Builder 워크플로 `GTM Mission Submit` (링크 → 양식 → `Run a Flow`) | 게시 · 2회 실행 `Completed` · Salesforce 1건(Channel `Slack`, [증거](evidence/slack-workflow-run.json)) |
| Workflow Builder의 Salesforce 커넥터 | 샌드박스에서 승인(사용자 승인), Salesforce 계정 연결 완료(사용자 로그인) |
| Flow의 Slack 메시지 액션 | 미설정(Salesforce Slack 앱 설치 필요) |
| Employee Agent의 Slack 배포 | Agent 버전 3(Slack 연결) 활성화, `GTM_Agent_Employee` 할당, 샌드박스에서 승인·워크스페이스 추가. 처음에는 `Access restricted`로 막혔고(재로그인, 권한 세트 재할당, `Slack` 연결 앱 설치 직후에도 같음), 같은 날 이후 확인 때는 사라져 채널 호출에 성공. 원인 미확인. 응답은 보낸 사람에게만 보임 |

현재 Slack의 org 연결은 관리자 화면의 `Salesforce organizations`에서 시작하고 Salesforce의 `Slack 연결 관리`에서 승인한다. 순서는 설정 시점에 공식 문서로 다시 확인한다.

`Run a Flow` 입력: `GTM_Submit_Mission`, `channel`=`Slack`, `missionKey`·`submissionType`·`content`는 양식 답변, `requestKey`는 비움(사용자·미션·유형·내용으로 키를 만들어 같은 제출을 한 번만 저장).

## 남은 조건

| 조건 | 누가 |
|---|---|
| Slack 샌드박스에 Salesforce Slack 앱 설치, Flow의 Slack core actions 권한 | Slack·Salesforce 관리자 |
| Slack에서 Agent 호출 테스트(테스트 메시지 발송 승인) | 샌드박스 소유자 |
| 권한 거부를 확인할 두 번째 사용자 | 샌드박스 소유자 |

새 약관 동의·OAuth·앱 승인은 그때마다 사람의 승인을 받는다. 샌드박스는 약 1개월 후 보관 처리된다.

## 순서

양식 항목, Flow 입력값, 공지 원문까지 담은 따라 하기 순서는 [실습 5](../guidebook/content/05-slack.md)에 있다.

1. Salesforce Setup에서 Slack 설정(Guided Setup)을 열고 워크스페이스를 연결한다.
2. Workflow Builder에서 폼을 만든다: 미션 키(`GTM-W1`~`GTM-W4`), 유형(`Completion`/`Help_Request`/`Feedback`), 내용(합성 데이터만 안내).
3. 다음 단계로 Salesforce 커넥터의 Flow 실행을 추가하고 autolaunched Flow `GTM_Submit_Mission`을 고른다. `requestKey`는 비우고 `channel`에는 `Slack`을 넣는다.
4. 주간 공지는 Workflow Builder의 `On a schedule` → `Send a message to a channel`로 만든다(참조 구현: `GTM Weekly Announce`, 매주 월요일). 첫 발송 전 채널과 문구를 확인받고, 4주 뒤 게시를 해제한다. Salesforce scheduled flow의 Send Slack Message 액션은 참조 org의 액션 목록에 없어 쓰지 않았다(원인 미확인).
5. 먼저 Salesforce 설정의 `연결된 앱 OAuth 사용`에서 `Slack` 앱을 `설치`한다(Trailhead의 첫 단계). 다음으로 새 Agentforce 빌더에서 `GTM Employee Assistant`의 새 버전을 만들고 연결에 Slack을 추가한 뒤 저장·커밋·활성화한다(Agent Script의 `connection slack:`). 대상 사용자에게 `GTM_Agent_Employee` 권한 세트를 준다.
6. Slack 조직 관리의 Salesforce → Agentforce에서 Agent를 검토해 허용하고 워크스페이스에 추가한다. 요청 권한은 "AI Agent로 동작", "메시지 발송·@mention 응답"이었다.

도움 해결(`GTM Help Resolve`): 제출 번호(`LS-0000`)와 답변을 받는 양식 → `Run a Flow`(`GTM_Resolve_Help`: `submissionNumber`, `feedback`) → 결과 `message`를 비공개 채널에 게시한다. 열린 도움 요청만 해결되고, 연락처로 보이는 답변은 거절한다. 링크 권한은 참조 구현에서 샌드박스 전체(1명)이므로, 여럿이 쓰는 워크스페이스에서는 답변 담당자로 좁힌다.

완료 회신: `GTM Mission Submit`의 `Run a Flow` 뒤에 `Send a message to a person`(대상: 워크플로를 사용한 사람, 내용: Flow 결과 `message`)을 둔다. 새 접수는 "접수했습니다."를 받는다.

실행 사용자: Workflow의 Salesforce 단계는 연결한 Salesforce 사용자 권한으로 기록된다. 이 경우 `Participant__c`가 제출자가 아니라 연결 사용자가 될 수 있으므로, 사용자 매핑을 확인한 뒤 A17을 판정한다.

## 검증 (A17·A19)

- 공지 메시지 → 폼 제출 → `GTM_Learning_Submission__c` 1건(Channel `Slack`)
- 같은 제출 재실행 후에도 1건
- 제출 양식의 Salesforce 단계에 `Connect your external account`가 보이면 계정을 다시 연결한다. 그래도 게시 버전에 반영되지 않으면 `Run a Flow` 단계를 삭제하고 같은 매핑으로 다시 만들어 게시한다(참조 구현에서 이 방법으로 해결)
- 도움 요청은 `Help_Open`, 해결 후 `Help_Resolved`
- @mention 질문에 승인 Playbook만 답변, 발송·가격 요청 거절, 권한 없는 사용자 거부
