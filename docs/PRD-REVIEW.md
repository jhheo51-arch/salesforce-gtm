# PRD v1.3 Desk Review

**검토일:** 2026-12-28  
**검토 대상:** `PRD.md` v1.3  
**방식:** 실제 고객 인터뷰가 아닌, 공고·기존 포트폴리오·엔터프라이즈 납품 관점으로 만든 역할별 desk review. 실제 사용자/구매자 검증으로 표현하지 않는다.

## 검토 페르소나

| 페르소나 | 검토 관점 | 대표 질문 |
|---|---|---|
| 1. CMO/Revenue Operations 후원자 | 투자 가치·범위·성공 판정 | 어떤 업무 손실을 줄이고, 언제 확장/중단 결정을 하는가? |
| 2. Marketing Operations 실무자 | 실제 캠페인·이벤트 운영과 사용성 | 브리프부터 승인·등록 후속까지 현재 도구를 바꾸는 이유가 분명한가? |
| 3. PreSales/Solution Consultant | 고객 발견·데모·fit-gap·제안 | 요구사항과 데모·기술 검증·도입 로드맵이 끊기지 않는가? |
| 4. Salesforce Enterprise Architect / 보안 검토자 | 제품 범위·데이터·접근·통합·확장성 | Developer Edition에 없는 기능과 목표 아키텍처를 구분했는가? |
| 5. SI Delivery Manager / QA Lead | 범위·테스트·배포·운영 이관 | 완료 조건, 예외 테스트, 책임·승인·롤백을 검수할 수 있는가? |
| 6. AI Adoption Lead | 사용 사례·품질·사람 검토·채택 측정 | 생성 성공과 실제 가치, 사용량과 생산성 효과를 구분하는가? |

## 검토 결과와 반영

| 페르소나 | v0 초안의 주요 지적 | v1에 반영한 보완 | 남은 검증 |
|---|---|---|---|
| CMO/Revenue Ops | “마케팅과 프리세일즈를 연결”은 넓지만 투자 판단·중단 기준이 불명확. 시간 절감 수치 근거도 없음. | 문제 가설, 성공 기준, Gate, 기준선 전 ROI 주장 금지, 지표 정의 추가. | 실제 고객 인터뷰와 기준 기간 측정 필요. 수치 목표는 합의 후 설정. |
| Marketing Ops | AI 생성 초안부터 강조했지만 제품 라이선스와 실제 캠페인 단계가 미확정. 거부·수정·실패 절차가 부족. | 캠페인 브리프→근거→초안(가능 시)→검토/승인 여정, 비AI 수동 대안, 거부/미확인·실패 동작을 정의. | 현업 승인자, 실제 용어/콘텐츠 형식, 사용성 테스트 필요. |
| PreSales Consultant | 업무 문제→요구사항→Salesforce 기능→데모→제안·도입 계획 연결이 약하고 반론/기술 검증이 부족. | Discovery 필드, Requirement 추적, fit/gap, 데모, 기술 위험, 비용/일정 가정, 다음 결정 산출물을 추가. | 실제 직무 수행자와 discovery 질문·데모 스크립트를 리뷰해야 함. |
| Enterprise Architect/Security | Developer Edition에서 확인되지 않은 Agentforce·Marketing Cloud·Data Cloud·Slack이 한 아키텍처에 섞였음. 데이터·권한·재시도·AI 로그 통제가 약함. | 구현/목표/blocked 게이트, synthetic-only, idempotency, role access, 데이터 사전, 최소 로그, NFR, 통합 오류 처리를 분리. | 실제 Org 권한/라이선스, 고객 보안 정책, 표준 동의 모델 확인 전 상세 설계는 미확정. |
| SI Delivery Manager/QA | 사용자 여정은 있지만 일정·승인·인수 테스트·롤백·운영 이관의 검수 기준이 없음. 범위가 과다함. | P0/P1/P2, Gate 0–5, 테스트 추적성, UAT·배포·롤백·Runbook·하이퍼케어를 요구사항에 넣고 임의 일정은 보류. | 백로그 추정, RACI, 승인자, 구체 일정은 설계/고객 검증에서 확정. |
| AI Adoption Lead | 사용량을 곧 채택/생산성으로 해석할 위험. prompt 품질·근거·실패 상태를 어떻게 평가하는지 부족. | 승인 근거, 사람 검토, prompt 버전, 사용/수정/반려/피드백, 기준선과 보조 흐름의 시간 비교를 명시. | AI 기능을 실제 사용할 수 있을 때 gold-set 평가를 수행. 라이선스 미지원이면 blocked. |
| MVP Build-readiness 재검토 | 가상 고객 상황은 설명됐지만 첫 구현의 데이터 경계와 끝에서 끝까지의 검수 입력이 아직 넓음. | 가상 고객을 국내 B2B workflow automation SaaS로 고정하고, 웨비나 참석자 유입에서 Discovery/Requirement 테스트 근거까지 단일 vertical slice와 G01–G12 golden case를 정의. P0 최소 객체와 AI 조건부 범위를 구분. | golden case는 합성 계약이다. 실제 사용자 인터뷰, 라이선스 가용성, 기준선은 여전히 미확인. |
| AI Adoption & Enablement 보강 | AI workflow만으로는 공고의 사내 enablement, Slack 학습 챌린지, 반복 마케팅 자동화가 가시적으로 증명되지 않음. | P0 Flow 자동화(등록검사·Campaign Member 상태·후속 Task), 4주 Ohana 기반 Slack 챌린지(P1 설계), 실제 Slack 연동(P2), AI workflow의 근거·사람 검토·fallback을 요구사항으로 추가. | Slack workspace/권한과 AI 제품 라이선스 확인 전 live 연동·생성은 미검증. |
| 사용자 요구 반영 v1.2 | 사용자는 Agentforce 생성과 Slack 자동화를 아이디어/문서만이 아니라 실제 프로젝트 결과물로 원함. | Agentforce Marketing Agent·Slack의 Employee Agent·Salesforce Flow Slack actions·Slack Workflow Builder 4주 챌린지를 모두 P0 실제 E2E 인수 범위로 승격하고 별도 실행 계약을 추가. | 현재 org에서 Agentforce 비활성 상태. Developer Edition entitlement/add-on, Slack plan/workspace/admin 승인 확보 전에는 BLOCKED. 기능을 구현했다고 주장할 수 없음. |
| Workshop Learner/Enablement Designer | 문서만 나열하면 사용자가 Claude와 Salesforce에서 어느 순서로 무엇을 만들고 어떻게 검증할지 모름. | 0–8 차시, 앞 단계 산출물, 복사 가능한 고유 Claude prompts, 중간 계획 검토, 실제 결과 readback, 트러블슈팅·완료 상태를 포함하는 한국어 정적 guidebook을 P0로 정의. | 화면 구현과 차시별 실습은 아직 없음. 프롬프트는 현재 구현된 metadata와 acceptance에 맞춰 작성/갱신해야 함. |

## v1.1 보완 후 체크

- [x] 산업과 시나리오가 과도하게 특정 CX/자동차 영역으로 묶이지 않음.
- [x] Aurora Owners 360·VoC Lens·CRM-LOOP·salesforce-arch의 기존 포트폴리오와 차별점을 명시함.
- [x] PRD 목표와 각 업무 여정의 테스트 근거를 연결함.
- [x] 빌드할 기능과 라이선스 의존 목표 아키텍처를 구분함.
- [x] 공개/합성 데이터, 기준선, 성공 지표와 ROI 한계를 분리함.
- [x] API 오류·중복·재시도, 권한, CI/CD·배포·운영 이관을 포함함.
- [x] 첫 MVP를 웨비나 유입→CRM 인계→Discovery/Requirement 근거까지 한 개의 수직 흐름으로 고정함.
- [x] 12개 고정 합성 golden case와 P0 최소 데이터 경계를 명시함.
- [x] AI 생성을 P0 전제에서 제거하고 라이선스/보안 검토 뒤 조건부로 분리함.
- [x] 반복 마케팅 업무 Flow 자동화, Ohana 기반 러닝 챌린지, Slack 연동 게이트, AI workflow 운영을 범위에 반영함.
- [x] 사용자 요청에 따라 Agentforce 실제 생성 및 Slack 양방향 자동화를 선택 옵션이 아닌 최종 PoC 인수 조건으로 확정함.
- [x] 워크숍형 학습 사이트를 P0로 추가하고 페이지 템플릿·차시 구조·실제 runtime evidence 조건을 정의함.
- [ ] 실제 고객/현업 인터뷰로 문제 가설·페르소나·현재 지표를 검증함.
- [ ] Developer Edition에서 각 기능과 제품 권한을 확인하고 최종 기술 설계를 확정함.

## 결론

v1.3은 **합성 데이터 기반 P0 목표 범위, Agentforce/Slack 실연동 기준, 학습자가 직접 따라 할 가이드북 인수 조건을 정한 요구사항**이다. 구현은 아직 완료되지 않았고, 현재 org의 Agentforce 비활성 및 Slack workspace/plan/admin 상태를 해결해야 한다. 리뷰는 모의 desk review이며 “시장 검증 완료” 또는 “고객 승인”이 아니다.
