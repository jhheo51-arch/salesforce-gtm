# 프로젝트 브리프

## 한 문장

한국 B2B 소프트웨어 기업의 마케팅 수요 창출부터 영업·프리세일즈 상담·제안, 배포·정착·효과 측정까지를 Salesforce 중심으로 연결하는 엔터프라이즈 업무혁신 PoC와 SI 전달 패키지다.

## 직무 커리어 연결

이 프로젝트는 사용자의 커리어 흐름인 **마케팅과 시장 → 이해관계자·요구사항 → 시스템과 데이터 → Salesforce 구현 → 사용자 정착과 다음 의사결정**을 하나의 검증 가능한 사례로 묶는다.

| Salesforce 직무군 | 프로젝트 산출물/증거 |
|---|---|
| PreSales/Solution Engineer | Discovery, 솔루션 아키텍처, 맞춤형 데모, 기술 검증, 반론 대응, 제안·도입 로드맵 |
| BA/Functional Consultant | AS-IS/TO-BE, user story, fit/gap, acceptance, UAT, change management |
| Developer/Platform Engineer | Flow/Apex/LWC, SOQL, 데이터 모델, API 계약, 보안, 테스트, CI/CD |
| CRM Admin/Operations | 설정, 권한, 데이터 품질, 자동화, 지표, 운영 Runbook/장애 대응 |
| Marketing/AI Enablement | Agentforce 기반 캠페인 초안 workflow, 승인·피드백, Flow 자동화, Slack/Ohana 4주 러닝 챌린지, adoption 측정 |
| Data/Integration Consultant | SQL/SOQL, 데이터 맵핑·이관·대사, 연동 재시도·idempotency, Data Cloud 조건부 설계 |

## 포트폴리오와의 차별점

- Aurora Owners 360 및 VoC Lens: CX/VOC·고객 서비스 사례를 이미 다룬다.
- CRM-LOOP: 캠페인 계획·효과 측정의 기획 사례를 이미 다룬다.
- salesforce-arch: Salesforce 데이터·업무 운영 검증을 이미 다룬다.
- 새 프로젝트: 기존 기능 복제가 아니라 **요구사항 발견부터 multi-disciplinary 설계, 구현/통합, 테스트, 배포, 운영·교육·AI 채택까지 이어지는 SI delivery**를 보여준다.

이 구분은 GitHub 공개 README를 기준으로 한 초기 desk review다. 저장소 내용을 추가 분석할 때 중복이 발견되면 backlog에서 제외하거나 기존 구현을 링크한다.

## 고객 설정

회사명과 업종은 PRD 단계에서 특정 브랜드로 확정하지 않는다. 가상 고객은 기업 고객 대상 B2B 소프트웨어를 판매하고 캠페인·이벤트·제품 데모로 복합 구매 과정을 운영한다. 회사 규모·업무 시간·전환율 등 확인되지 않은 수치는 설정하지 않는다. 제안 대상으로 바꿀 때는 고객별 산업·요구·시스템·규제를 Discovery에서 새로 확인한다.

## 설계·구현 경계

시연 Salesforce 레코드는 합성 데이터만 사용한다. Core CRM/Flow와 Agentforce·Slack 연결은 이 프로젝트의 최종 실제 구현·검증 대상이다. 현재 org에서 기능이 비활성이면 전용 Agentforce-enabled Developer Edition과 필요한 Slack workspace/plan/admin 권한을 확보하기 전까지 BLOCKED로 표시한다. Marketing Cloud/Data Cloud는 필수로 가정하지 않는다. 실고객 정보와 외부 발송은 사용하지 않는다. 합성 테스트 결과는 운영 성과나 ROI로 표현하지 않는다.

## PRD와 상태

제품 요구사항·데이터·보안·측정·게이트는 [`PRD.md`](PRD.md), persona desk review는 [`PRD-REVIEW.md`](PRD-REVIEW.md), 현재 실제 Salesforce 실행 증거는 [`IMPLEMENTATION-STATUS.md`](IMPLEMENTATION-STATUS.md)에 기록한다. 현재 라우팅 Apex 두 클래스 외에는 end-to-end Salesforce 기능이 완료되지 않았다.
