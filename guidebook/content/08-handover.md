---
title: 실습 8 · 전체 시연과 운영 인계
nav: 8. E2E 시연과 인계
order: 18
status: IN PROGRESS
checked: 2026-12-28
---
## 무엇을 배우나

A01–A20 상태를 있는 그대로 발표하고 운영자에게 배포·롤백·재처리·측정 정의를 넘긴다.

## 완료 결과

- [운영 Runbook](../../docs/OPERATIONS.md), [KPI 정의](../../docs/METRICS.md), 인수 결과표

## 사전 조건

- 실습 0–7. 전체 완료는 5·6차시의 Slack 구간이 필요

## 안전 경계

- BLOCKED 항목을 시연에서 목업으로 대체해 통과 처리하지 않는다
- 공개 게시는 별도 승인 후

## 따라 하기

1. 브리프 → 초안 → 사람 검토
2. CSV 유입과 G02/G03/G06 시연
3. Task·출처 확인
4. Discovery → Requirement → 증거
5. Slack 미션 제출 → Salesforce 기록 (공지 첫 발송·도움 요청→해결·완료 회신 확인, 2회차 공지는 남음)
6. KPI 재계산과 제한 발표

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: A01–A20과 G01–G12의 증거를 다시 확인해 PASS / PARTIAL / BLOCKED 표를 갱신해. 새 기능은 만들지 마. 수용 기준: PASS마다 명령 또는 SOQL 증거가 있고, BLOCKED마다 해제 조건이 있을 것.
```

## 계획 검토 지점

- 증거가 오래됐거나 재현 안 되는 PASS
- 합성 수치를 성과로 표현한 곳

## 검증

```powershell
npm test
```

```powershell
node scripts/kpi.mjs -o gtm-dev
```

### 성공하면 이렇게 보인다

`npm test`의 실패가 0이고 KPI 네 항목이 `MATCH`다. 발표 표에는 통과하지 못한 항목이 `PARTIAL`로 남아 있다.

## 기대 결과와 증거

[인수 결과](../../docs/ACCEPTANCE.md)와 [실행 증거](../../docs/IMPLEMENTATION-STATUS.md). 대상: A14, A15, A17, A19, A20.

## 문제 해결/복구

배포를 되돌릴 때는 Runbook의 순서(Agent 비활성 → Flow 비활성 → destructive 검증)를 따른다. 데이터가 함께 사라지므로 내보내기 후 진행한다.

## 완료 체크리스트

- [x] 인수 결과표
- [ ] A17 Slack 챌린지 (제출·도움 요청·해결·피드백·완료 회신 확인, 2회차 공지 남음)
- [ ] A19 Slack의 Agent (답변·거절 확인, 권한 없는 사용자는 남음)
- [ ] 운영자가 직접 Runbook 수행 (A15)
- [x] CI 원격 실행 (Node 검사만, Apex 제외)
