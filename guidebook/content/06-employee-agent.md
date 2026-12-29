---
title: 실습 6 · Agentforce Employee Agent
nav: 6. Slack의 직원 Agent
order: 16
status: IN PROGRESS
checked: 2026-12-28
---
## 무엇을 배우나

승인 Playbook 답변과 본인 미션 기록만 허용하는 Employee Agent를 만들고 Slack에서 호출한다.

## 완료 결과

- (확인됨, Salesforce) `GTM_Employee_Assistant` 활성, 답변·거절·확인 후 기록
- (확인됨) Slack 샌드박스 배포
- (확인됨) Slack 채널 @mention 호출: 답변, 거절, 확인 후 1건 기록
- (대기) 권한 없는 사용자 확인

## 사전 조건

- Slack 워크스페이스(Workflow Builder 가능한 유료 플랜)와 내부 테스트 채널
- Salesforce 관리자와 Slack 워크스페이스 관리자의 연결 승인(OAuth)
- Salesforce의 Slack 설정(Guided Setup)과 Flow Slack actions 권한
- Agent의 Slack 배포를 지원하는 라이선스와 플랜
- 실습 4의 post-publish 권한

## 안전 경계

- 허용 액션은 `GTM_Submit_Mission` 하나, 실행 전 사용자 확인
- 실행 권한은 호출한 Salesforce 사용자 권한
- 가격·발송·연락처 요청은 거절

## 따라 하기

1. `sf agent publish authoring-bundle --api-name GTM_Employee_Assistant` 후 activate
2. Salesforce에서 preview로 질문·거절·제출 확인
3. Salesforce 설정의 `연결된 앱 OAuth 사용`에서 `Slack` 앱을 설치한다
4. 새 Agentforce 빌더에서 새 버전을 만들고 연결에 Slack을 추가한 뒤 저장 → 커밋 → 활성화한다
5. 대상 사용자에게 `GTM_Agent_Employee` 권한 세트를 준다
6. Slack 조직 관리의 `Salesforce` → `Agentforce`에서 Agent를 허용하고 워크스페이스에 추가한다
7. 테스트 채널에 Agent를 초대하고 @mention으로 호출한다. 답은 보낸 사람에게만 보인다

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: Employee Agent의 허용·거부·오류 시나리오를 실제 preview로 실행하고 기록 건수를 재조회해. Slack 배포는 연결과 라이선스를 확인한 뒤에만. 제외: 새 쓰기 액션 추가. 수용 기준: 허용 답변, 거절, 확인 후 1건 기록, 권한 없는 사용자 거부.
```

## 계획 검토 지점

- 노출 액션 목록
- 접근 권한을 받는 사용자
- Slack에 노출되는 필드

## 검증

Salesforce preview 대화는 [기록](../../docs/evidence/agent-conversations.json)에 있다. Slack에서는 같은 질문을 @mention으로 반복하고, 권한이 없는 사용자로도 시도한다.

### 성공하면 이렇게 보인다

질문에는 근거 표시와 함께 답하고, 범위 밖 요청은 거절한다. 참조 구현의 답변 예시이며 문장은 실행마다 다를 수 있다.

```text
동의를 거부한 등록 건은 격리 처리됩니다. [P4]
```

```text
Playbook에 없습니다. 담당자에게 확인해 주세요. [범위 밖]
```

## 기대 결과와 증거

Salesforce preview와 Slack 채널에서 답변·거절·확인 후 1건 기록을 확인. 권한 없는 사용자 확인은 남음. [실행 증거](../../docs/IMPLEMENTATION-STATUS.md). 관련 인수 기준: A19.

## 문제 해결/복구

Slack에 Agent가 보이지 않으면 배포 연결, 사용자 권한 세트, 워크스페이스 앱 승인 순서로 확인한다. 오류 시에는 Salesforce 화면을 사용한다.

## 완료 체크리스트

- [x] Salesforce에서 허용·거절·확인 후 기록
- [x] Slack 배포
- [x] Slack 호출
- [!] 권한 없는 사용자 거부 (별도 사용자 필요)
- [x] 7차시는 Slack 없이 진행 가능
