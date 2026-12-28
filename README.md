# Salesforce Enterprise GTM Transformation & AI Adoption

**프로젝트 유형:** Salesforce 기반 B2B 엔터프라이즈 CRM 혁신 캡스톤 + SI 제안/납품 증거 패키지  
**PRD:** [`docs/PRD.md`](docs/PRD.md) v1.3  
**PRD desk review:** [`docs/PRD-REVIEW.md`](docs/PRD-REVIEW.md)  
**현재 증명된 구현:** 동의 기반 lead-routing Apex 서비스와 테스트 2개 클래스만 Developer Edition에 배포. 테스트 4개 통과.  
**전체 상태:** Agentforce·Slack 실연동을 최종 완료 조건으로 확정. 현재 전 흐름의 end-to-end 구현과 현업 검증은 미완료.

가상의 한국 B2B workflow automation SaaS 기업을 기준으로 Marketing Operations → 캠페인/웨비나 → CRM 인계 → PreSales Discovery/요구사항 → 기술 검증·제안 → 배포·사용자 정착·측정을 연결한다. 반복 마케팅 작업은 Salesforce Flow로 자동화하고, AI workflow·Ohana 기반 학습과 Slack 러닝 챌린지를 enablement 축으로 둔다. 중심 주제는 **엔터프라이즈 GTM·Salesforce 운영·AI Adoption**이다.

## 처음 보는 사람에게 보여줄 것

1. 고객 문제와 사용자 페르소나
2. 현재 업무 흐름과 목표 흐름
3. 데이터 모델·연동·권한·AI 경계
4. Salesforce 데모와 요구사항-기능-테스트 추적성
5. Discovery, 제안·도입 계획, UAT·배포·운영·교육 산출물
6. 기준선·측정 정의·실행 결과·제한

## 현재 배포 범위와 제한

현재 Developer Edition에서 `CampaignPilotRouting`와 `CampaignPilotRoutingTest`만 확인했다. Apex 테스트 4개 통과, 클래스 2개 API 68.0/Active 재조회 기록이 있다. 현재 Vibes 화면에서 Agentforce가 비활성이다. 아직 Campaign, Lead, Flow, Discovery UI, Agentforce AI 생성, Slack 연결/자동화, adoption dashboard를 구현·검증하지 않았다. 최종 인수는 Agentforce 포함 Developer Edition과 적합한 Slack workspace에서 실제 양방향 E2E를 검증하는 것이다. 연결 조건과 데모 절차는 [`docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`](docs/AGENTFORCE-SLACK-IMPLEMENTATION.md)를 확인한다.

Agentforce 생성과 Slack 자동화는 목표 기능이자 완료 조건이다. 기존 org에서 Agentforce가 비활성이면 Agentforce-enabled Developer Edition 또는 승인된 라이선스를 마련하고, 적합한 Slack 워크스페이스/관리자 승인을 받아 실제 연결한다. 준비되기 전까지 구현 상태를 완료로 표시하지 않는다.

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
| [`docs/ENABLEMENT-PLAYBOOK.md`](docs/ENABLEMENT-PLAYBOOK.md) | AI workflow, 4주 Ohana 러닝 챌린지, 반복 마케팅 자동화·교육 가이드 |
| [`docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`](docs/AGENTFORCE-SLACK-IMPLEMENTATION.md) | Agentforce 구성, Slack 연결, E2E 시연·권한·안전 인수 기준 |
| [`docs/PRESALES-DEMO.md`](docs/PRESALES-DEMO.md) | Discovery부터 데모·제안까지 시나리오 |

모든 설계/검증 데이터는 합성 데이터다. 공개 통계는 배경 맥락으로만 사용하며 실적·ROI로 바꾸지 않는다. 이 프로젝트의 완료 조건에는 Agentforce와 Slack의 실연동이 들어간다. 실제 조직 권한이 확인되지 않으면 BLOCKED로 표시하며 문서/모형만으로 완료 처리하지 않는다.
