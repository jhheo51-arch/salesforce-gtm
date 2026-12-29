# Salesforce GTM × Agentforce 워크숍

**웨비나 등록 한 건이 CRM, AI 초안, Slack 러닝 챌린지까지 이어지는 과정을 직접 만들어 보는 차시형 워크숍입니다.**
가상의 한국 B2B 업무 자동화 SaaS 기업을 배경으로, 실제 Salesforce Developer Edition과 Slack 개발자 샌드박스에서 만들고 확인했습니다. 회사·사람·수치는 모두 합성입니다.

`인수 PASS 12 · PARTIAL 8 · BLOCKED 0` · `Apex 51/51` · `워크숍 9개 차시`

![워크숍 가이드북 첫 화면](docs/images/guidebook-overview.png)

[1분 요약](#1분-요약) · [완성 화면](#완성-화면) · [문제를 어떻게 풀었나](#문제를-어떻게-풀었나) · [커리큘럼](#커리큘럼) · [시작하기](#시작하기) · [확인한 것과 남은 것](#확인한-것과-남은-것)

## 워크숍 바로가기

**[▶ 워크숍 시작하기](guidebook/content/index.md)** · 처음이면 [준비](guidebook/content/preparation.md)와 [용어 설명](guidebook/content/glossary.md)부터 읽으세요.

| 단계 | 차시 |
|---|---|
| 시작 | [개요](guidebook/content/index.md) · [준비](guidebook/content/preparation.md) · [용어 설명](guidebook/content/glossary.md) |
| 1단계 | [0. 워크숍 개요](guidebook/content/00-overview.md) · [1. 환경](guidebook/content/01-environment.md) · [2. 데이터 모델](guidebook/content/02-data-model.md) |
| 2단계 | [3. Flow/Apex](guidebook/content/03-flow-apex.md) · [4. Agentforce 초안](guidebook/content/04-agentforce.md) |
| 3단계 | [5. Slack 자동화](guidebook/content/05-slack.md) · [6. 직원 Agent](guidebook/content/06-employee-agent.md) |
| 4단계 | [7. PreSales](guidebook/content/07-presales.md) · [8. 시연과 인계](guidebook/content/08-handover.md) |
| 참고 | [검증·운영 인계](guidebook/content/handover.md) · [문제 해결](guidebook/content/troubleshooting.md) |

검색과 코드 복사 버튼이 있는 사이트로 보려면 저장소를 받은 뒤 `npm run guidebook:preview`를 실행합니다.

## 1분 요약

- **문제:** 마케팅에서 모은 관심 고객이 영업·프리세일즈로 넘어갈 때 동의·중복 확인과 후속 조치가 끊기고, 새 AI 도구는 교육 없이는 정착하지 않습니다.
- **만든 것:** 등록 → 검사 → 인계를 Flow/Apex로 자동화하고, Agentforce는 사람이 검토할 초안만 만들게 했습니다. 학습 챌린지는 Slack에서 제출하면 Salesforce에 기록됩니다.
- **판정 방식:** 인수 기준 20개를 먼저 정하고, 실제 조직에서 레코드와 메시지를 다시 조회한 것만 PASS로 적었습니다. 20개 중 12개 통과, 8개는 일부만 확인했습니다.

| 직무에서 요구하는 일 | 이 저장소의 근거 | 아직 못 한 것 |
|---|---|---|
| AI 도구 평가 | [안전 게이트 평가셋 12건](docs/evidence/gold-set-result.json) | 문안 품질의 사람 평가 |
| 교육(Enablement) 설계 | [차시형 가이드북](guidebook/content/index.md), [러닝 챌린지](docs/ENABLEMENT-PLAYBOOK.md) | 실제 참여자 대상 진행 |
| Slack Workflow Builder·Salesforce Flow | [Slack 설정과 실행 증거](docs/SLACK-SETUP.md) | 여러 사용자 환경 |
| 반복 업무 자동화 | [등록 처리 Flow/Apex](docs/IMPLEMENTATION-STATUS.md), 합성 10건 실행 | 운영 데이터 |
| 사용·생산성 측정 | [KPI 정의](docs/METRICS.md), 4개 지표 재계산 일치 | 기준선이 없어 시간 절감은 측정하지 않음 |

## 무엇을 만드나

```mermaid
flowchart LR
  A[웨비나 등록] --> B{동의·중복 검사<br/>Flow / Apex}
  B -->|통과| C[Campaign Member · Lead<br/>담당자 Task]
  B -->|보류| D[예외 기록]
  C --> E[Discovery · 요구사항]
  F[Ready 브리프] --> G[Agentforce 초안]
  G --> H[사람이 승인]
  I[Slack 주간 공지] --> J[미션 제출 · 도움 요청]
  J --> K[(Salesforce 기록)]
  K --> L[해결 · 완료 회신]
```

AI의 경계는 분명합니다. Agentforce는 승인된 근거로 **초안만** 만들고, 동의·리드 판정·담당자·가격·승인·외부 발송은 결정하지 않습니다.

## 완성 화면

아래는 참조 구현을 실행한 실제 환경의 캡처입니다(2026-12-28). 사용자 이름은 가렸습니다.

### Agentforce: 에이전트 두 개

![Agentforce Studio의 GTM Employee Assistant와 GTM Marketing Enablement Agent](docs/images/salesforce-agents.png)

### Slack: 직원 Agent 호출과 도움 해결

채널에서 `@GTM Employee Assistant`를 부르고, `GTM Help Resolve` 워크플로가 해결 결과를 게시합니다.

![비공개 테스트 채널의 Agent 호출과 도움 해결 메시지](docs/images/slack-channel.png)

### Slack: 하면 안 되는 요청

"고객에게 지금 발송해 줘"라는 요청에 Agent는 발송하지 않고 담당자에게 확인하라고 답합니다.

<img src="docs/images/slack-agent-refusal.png" alt="발송 요청에 대한 Agent의 답변" width="360">

### Slack: 완료 회신

미션을 제출하면 Salesforce에 기록되고 제출자에게 DM이 옵니다.

![제출자에게 온 접수 DM](docs/images/slack-completion-reply.png)

## 문제를 어떻게 풀었나

| 겪은 문제 | 원인을 좁힌 방법 | 조치 |
|---|---|---|
| Agent가 "초안이 준비됐다"고 답했지만 레코드가 없었다 | 답변 문장이 아니라 SOQL로 확인 | 라우터 구조를 단일 진입점으로 바꿔 레코드 생성 확인 |
| Slack의 Salesforce 단계가 `Connect your external account`에서 멈췄다 | 재연결 후에도 게시 버전에 반영되지 않는 것을 확인 | 단계를 지우고 같은 매핑으로 다시 만들어 게시 |
| 같은 제출이 두 번 들어올 수 있다 | Slack에서 같은 제출을 2회 실행 | 요청 키로 중복을 막아 레코드 1건 유지 |
| AI에 동의 없는 대상·연락처·지시 무시 문구가 들어올 수 있다 | 평가셋을 먼저 작성 | 모델 호출 전에 차단(12건 중 8건은 호출하지 않음) |

## 만든 방식

요구사항([PRD](docs/PRD.md))·[인수 기준](docs/ACCEPTANCE.md)·[작업 규칙](CLAUDE.md)을 문서로 두고, 구현은 AI 코딩 도구(Claude Code)와 함께 했습니다. 계정 로그인, Slack 연결 승인, 워크플로 게시 같은 외부에 영향이 있는 작업은 사람이 승인한 뒤 실행했습니다.

## 커리큘럼

| 차시 | 만들 것 | 참조 구현 상태 |
|---|---|---|
| [0. 워크숍 개요](guidebook/content/00-overview.md) | 시나리오와 성공 기준 | `IN PROGRESS` |
| [1. 환경과 안전한 조직](guidebook/content/01-environment.md) | 라이선스 점검, `GTM_` 접두어 격리 | `VERIFIED` |
| [2. 합성 CRM 데이터 모델](guidebook/content/02-data-model.md) | 객체·필드·권한 세트 | `VERIFIED` |
| [3. 마케팅 인계 Flow/Apex](guidebook/content/03-flow-apex.md) | 동의·중복 검사와 예외 처리 | `IN PROGRESS` |
| [4. Agentforce 마케팅 초안](guidebook/content/04-agentforce.md) | 근거 기반 초안과 사람 승인 | `IN PROGRESS` |
| [5. Slack 연결과 자동화](guidebook/content/05-slack.md) | 주간 공지, 제출, 도움 해결 | `IN PROGRESS` |
| [6. Slack의 직원 Agent](guidebook/content/06-employee-agent.md) | 답변·거절·확인 후 기록 | `IN PROGRESS` |
| [7. PreSales Discovery와 제안](guidebook/content/07-presales.md) | 요구사항 추적과 데모 | `IN PROGRESS` |
| [8. E2E 시연과 인계](guidebook/content/08-handover.md) | 인수 결과와 Runbook | `IN PROGRESS` |

러닝 챌린지로 묶으면 1단계(차시 1–2) 안전한 조직과 AI 입력 경계, 2단계(3–4) 자동화와 초안 검토, 3단계(5–6) Slack과 직원 Agent, 4단계(7–8) PreSales 캡스톤과 회고입니다. 참여는 자발적이며 인사평가와 분리합니다.

각 차시는 `무엇을 배우나 → 사전 조건 → 안전 경계 → 따라 하기 → Claude 실행 프롬프트 → 검증 → 문제 해결` 순서이고, 프롬프트는 바로 복사해 쓸 수 있습니다.

![차시 화면의 복사용 명령과 Claude 실행 프롬프트](docs/images/guidebook-exercise.png)

## 시작하기

요구: Node 18+, Salesforce CLI, Agentforce를 쓸 수 있는 Developer Edition. Slack 차시는 Workflow Builder가 되는 워크스페이스(무료 개발자 샌드박스 가능)가 필요합니다.

가이드북을 로컬에서 엽니다.

```powershell
npm run guidebook:preview
```

계약·가이드북 검사를 실행합니다.

```powershell
npm test
```

배포 순서와 시연 절차는 [`docs/OPERATIONS.md`](docs/OPERATIONS.md), Slack 설정은 [`docs/SLACK-SETUP.md`](docs/SLACK-SETUP.md)를 따릅니다.

## 확인한 것과 남은 것

| 구분 | 내용 |
|---|---|
| 확인 | GTM 객체·권한, 등록 처리 Flow/Apex, Agentforce 초안과 두 Agent, Discovery/Requirement |
| 확인 | Slack 주간 공지 첫 발송, 제출·도움 요청·도움 해결·피드백 기록, 완료 DM |
| 남음 | 2회차 주간 공지, 권한 없는 사용자의 Agent 접근 확인 |
| 남음(사람 작업) | AI 초안 검토, UAT, 별도 사용자 권한 확인 |
| 코드 한계 | 대부분의 Apex가 객체·필드 권한을 코드에서 강제하지 않음(`with sharing`만), CI는 Apex를 실행하지 않음 |

상세 증거는 [`docs/IMPLEMENTATION-STATUS.md`](docs/IMPLEMENTATION-STATUS.md), 인수 결과는 [`docs/ACCEPTANCE.md`](docs/ACCEPTANCE.md), 요구사항은 [`docs/PRD.md`](docs/PRD.md)를 봅니다.

## 포트폴리오 차별점

Aurora Owners 360은 자동차 CX/VOC, VoC Lens는 VOC 분석, CRM-LOOP는 캠페인 기획·효과 분석, salesforce-arch는 CRM 운영 검증을 이미 다룬다. 이 프로젝트는 그 기능을 복제하지 않고 고객 Discovery부터 데이터/통합/보안·기술 시연·납품·AI 채택과 운영까지 잇는 SI lifecycle을 보여주도록 설계한다.

## 문서

| 파일 | 내용 |
|---|---|
| [`docs/PRD.md`](docs/PRD.md) | 제품 목표·사용자·요구사항·데이터·보안·측정·라이선스·단계 게이트 |
| [`docs/PRD-REVIEW.md`](docs/PRD-REVIEW.md) | 6개 desk-review 페르소나, 발견점, 보완·남은 검증 |
| [`docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`](docs/AGENTFORCE-SLACK-IMPLEMENTATION.md) | Agentforce 실생성, Salesforce↔Slack 연결, Slack 자동화 E2E 인수 기준 |
| [`docs/GUIDEBOOK-SPEC.md`](docs/GUIDEBOOK-SPEC.md) | AIforce 워크숍처럼 따라 만드는 차시형 한국어 가이드북 사이트 명세 |
| [`CLAUDE.md`](CLAUDE.md) | Claude 구현 순서·테스트·credential/외부 메시지 경계 |
| [`docs/REFERENCES.md`](docs/REFERENCES.md) | 사용자 제공 직무 자료, 공개 채용 직무, GitHub 중복 검토 출처 |
| [`docs/PROJECT-BRIEF.md`](docs/PROJECT-BRIEF.md) | 직무 연결과 프로젝트 한 페이지 설명 |
| [`docs/ACCEPTANCE.md`](docs/ACCEPTANCE.md) | 기능·운영·보안·SI 검수 시나리오 |
| [`docs/IMPLEMENTATION-STATUS.md`](docs/IMPLEMENTATION-STATUS.md) | 실제 Developer Edition 증거와 미완료 항목 |
| [`docs/OPERATIONS.md`](docs/OPERATIONS.md) | 배포·시연·오류 대응·롤백 |
| [`docs/METRICS.md`](docs/METRICS.md), [`docs/TRACEABILITY.md`](docs/TRACEABILITY.md) | KPI 정의, 요구사항 추적 |
| [`docs/DATA-DICTIONARY.md`](docs/DATA-DICTIONARY.md) | 필드와 접근 매트릭스 |
| [`docs/ENABLEMENT-PLAYBOOK.md`](docs/ENABLEMENT-PLAYBOOK.md) | AI workflow, 4단계 Ohana 러닝 챌린지, 반복 마케팅 자동화·교육 가이드 |
| [`docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`](docs/AGENTFORCE-SLACK-IMPLEMENTATION.md) | Agentforce 구성, Slack 연결, E2E 시연·권한·안전 인수 기준 |
| [`docs/PRESALES-DEMO.md`](docs/PRESALES-DEMO.md) | Discovery부터 데모·제안까지 시나리오 |

모든 설계/검증 데이터는 합성 데이터다. 공개 통계는 배경 맥락으로만 사용하며 실적·ROI로 바꾸지 않는다. 이 프로젝트의 완료 조건에는 Agentforce와 Slack의 실연동이 들어간다. 실제 조직 권한이 확인되지 않으면 BLOCKED로 표시하며 문서/모형만으로 완료 처리하지 않는다.
