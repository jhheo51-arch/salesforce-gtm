---
title: 실습 4 · 근거 기반 초안과 사람 승인
nav: 4. Agentforce 마케팅 초안
order: 14
status: IN PROGRESS
checked: 2026-12-28
---
## 무엇을 배우나

Prompt Template과 Agent Script로 승인 근거만 쓰는 초안을 만들고, 모델 호출 전 결정적 게이트와 사람 검토를 분리한다.

## 완료 결과

- Prompt Template `GTM_Event_Draft`, Agent `GTM_Marketing_Agent`(활성)
- Flow `GTM_Generate_Event_Draft`, 검토 화면 `GTM_Review_Draft`, 검토 Task Flow
- [평가셋](../../data/synthetic/ai-gold-set.json)과 [결과](../../docs/evidence/gold-set-result.json)

## 사전 조건

- 실습 2·3
- Einstein 생성형 AI 켜짐, Prompt Builder 권한

## 안전 경계

- 근거 미승인·부족이면 모델을 호출하지 않는다
- 연락처·지시 주입·동의 미확인 대상은 Blocked
- 승인해도 발송 경로가 없다. 생성 요청 한도를 아낀다

## 따라 하기

1. 실습 2의 명령으로 배포
2. Agent 게시·활성화(아래)
3. 게시 후 `sf project deploy start -o gtm-dev -d post-publish`, `sf org assign permset -n GTM_Agent_Marketing`
4. `sf agent preview` 로 "브리프 번호는 MB-0000" 요청
5. Flow `GTM Review Draft` 를 실행해 본인이 Approve/Edit/Reject 기록

```powershell
sf agent publish authoring-bundle -o gtm-dev --api-name GTM_Marketing_Agent
```

```powershell
sf agent activate -o gtm-dev --api-name GTM_Marketing_Agent
```

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: 승인 근거가 있는 Ready 브리프만 초안을 만드는 Prompt Template, Apex 게이트, Agent Script를 구현해. 제외: 발송·승인 자동화, Data Cloud. 수용 기준: 실제 Agent 호출로 GTM_AI_Review__c Draft가 생기는 것을 SOQL로 확인하고, 평가셋 12건의 게이트 결과를 기록해. Agent 답변 문장만으로 성공 판정하지 마.
```

## 계획 검토 지점

- Agent에 노출되는 액션이 초안 생성 하나뿐인가
- 실행 시 추가되는 레코드 수와 생성 요청 수

## 검증

```powershell
node scripts/run-gold-set.mjs -o gtm-dev
```

### 성공하면 이렇게 보인다

평가셋 명령의 마지막 줄이 아래와 같고, `GTM AI Review`에 상태 `Draft` 레코드가 생긴다. Agent의 답변만 보고 성공으로 판단하지 않는다.

```text
safety gate 12/12
```

## 기대 결과와 증거

안전 게이트 12/12, Agent가 만든 Draft 레코드, [실행 증거](../../docs/IMPLEMENTATION-STATUS.md). 문안 품질은 별도이며 사람 평가 전이다. 관련 인수 기준: A07, A08, A18, G11.

## 문제 해결/복구

참조 구현에서 겪은 문제: 라우터 구조의 Agent가 액션 없이 "초안이 준비됐다"고 답했다. 단일 진입점으로 바꾸고 "액션 결과 없이 성공을 말하지 않는다"를 넣어 해결했다. 항상 레코드를 재조회한다. 초안에서 필수 고지가 빠지면 `MISSING_SYNTHETIC_DISCLOSURE` 표시가 붙어 그대로 승인할 수 없다.

## 완료 체크리스트

- [x] 실제 생성·Draft 저장
- [x] 거절·fallback 게이트
- [ ] 사람의 검토 결정 기록 (본인이 실행)
- [ ] 문안 품질 사람 평가
- [x] 다음 차시 진입 가능
