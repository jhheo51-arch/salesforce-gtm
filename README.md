# Salesforce Enterprise GTM Transformation & AI Adoption

**프로젝트 유형:** Salesforce 기반 B2B 엔터프라이즈 CRM 혁신 캡스톤 + SI 제안/납품 증거 패키지  
**PRD:** [`docs/PRD.md`](docs/PRD.md) v1.3  
**PRD desk review:** [`docs/PRD-REVIEW.md`](docs/PRD-REVIEW.md)  
**현재 증명된 구현:** CRM 데이터 모델, 동의·중복·예외 처리 Flow/Apex, Agentforce 초안·직원 Agent를 실제 Developer Edition에서 실행. Apex 51/51.  
**전체 상태:** 인수 PASS 12 · PARTIAL 8 · BLOCKED 0. Slack은 미션 제출 경로만 확인했고 PoC 전체 완료가 아니다.

가상의 한국 B2B workflow automation SaaS 기업을 기준으로 Marketing Operations → 캠페인/웨비나 → CRM 인계 → PreSales Discovery/요구사항 → 기술 검증·제안 → 배포·사용자 정착·측정을 연결한다. 반복 마케팅 작업은 Salesforce Flow로 자동화하고, AI workflow·Ohana 기반 학습과 Slack 러닝 챌린지를 enablement 축으로 둔다. 중심 주제는 **엔터프라이즈 GTM·Salesforce 운영·AI Adoption**이다.

## 처음 보는 사람에게 보여줄 것

1. 고객 문제와 사용자 페르소나
2. 현재 업무 흐름과 목표 흐름
3. 데이터 모델·연동·권한·AI 경계
4. Salesforce 데모와 요구사항-기능-테스트 추적성
5. Discovery, 제안·도입 계획, UAT·배포·운영·교육 산출물
6. 기준선·측정 정의·실행 결과·제한

## 현재 배포 범위와 제한

상세 증거는 [`docs/IMPLEMENTATION-STATUS.md`](docs/IMPLEMENTATION-STATUS.md), 인수 결과는 [`docs/ACCEPTANCE.md`](docs/ACCEPTANCE.md)를 본다.

- 확인됨: GTM 객체·권한, 등록 처리, Agentforce 초안 생성과 두 Agent(Salesforce 안), Discovery/Requirement, 한국어 가이드북(`guidebook/`)
- 일부 확인: Slack 개발자 샌드박스 연결, Workflow Builder 미션 제출 → Salesforce 기록(재실행에도 1건)
- 미실행: Slack Agent의 권한 없는 사용자 확인, Slack에서의 도움 해결·완료 회신·2회차 주간 공지 — [`docs/SLACK-SETUP.md`](docs/SLACK-SETUP.md)
- 남은 사람 작업: AI 초안 검토, UAT, 별도 사용자 권한 확인

## 실행 방법

요구: Node 18+, Salesforce CLI, Agentforce 가능한 Developer Edition.

```powershell
npm test
```

```powershell
npm run guidebook:preview
```

배포 순서와 시연 절차는 [`docs/OPERATIONS.md`](docs/OPERATIONS.md)를 따른다. 가이드북 생성기는 VitePress 대신 의존성 없는 `guidebook/build.mjs`를 채택했다(패키지 내려받기 없이 Node만으로 build·검사).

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
| [`docs/ENABLEMENT-PLAYBOOK.md`](docs/ENABLEMENT-PLAYBOOK.md) | AI workflow, 4주 Ohana 러닝 챌린지, 반복 마케팅 자동화·교육 가이드 |
| [`docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`](docs/AGENTFORCE-SLACK-IMPLEMENTATION.md) | Agentforce 구성, Slack 연결, E2E 시연·권한·안전 인수 기준 |
| [`docs/PRESALES-DEMO.md`](docs/PRESALES-DEMO.md) | Discovery부터 데모·제안까지 시나리오 |

모든 설계/검증 데이터는 합성 데이터다. 공개 통계는 배경 맥락으로만 사용하며 실적·ROI로 바꾸지 않는다. 이 프로젝트의 완료 조건에는 Agentforce와 Slack의 실연동이 들어간다. 실제 조직 권한이 확인되지 않으면 BLOCKED로 표시하며 문서/모형만으로 완료 처리하지 않는다.
