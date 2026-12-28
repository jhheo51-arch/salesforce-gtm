# Salesforce Enterprise GTM Transformation & AI Adoption

**문서:** Product Requirements Document (PRD) v1.3  
**상태:** 최종 목표범위. Agentforce·Slack 실연동, 마케팅 자동화, 워크숍형 가이드북까지 인수 범위에 포함한다.  
**작성 기준일:** 2026-12-28  
**프로젝트 폴더:** `projects/salesforce-korea-marketing-presales/`

## 1. 제품 개요

가상의 한국 B2B workflow automation SaaS 기업에서 캠페인·웨비나 등록, 동의·중복 검사, 리드 인계, 프리세일즈 Discovery, 요구사항-솔루션 매핑, 기술 데모·제안까지를 하나의 Salesforce 중심 업무 흐름으로 연결한다. 이 회사는 여러 부서의 승인·데이터 이동을 자동화하는 구독형 제품을 중견·대기업에 판매하며, 구매 전에 보안·SSO·API·데이터 이관 질문과 맞춤 데모가 필요한 것으로 가정한다. 회사명·직원 수·매출·전환율은 설정하지 않는다.

AI Adoption은 이 고객이 캠페인 콘텐츠와 이벤트 업무에서 Agentforce 기반 AI 워크플로우를 안전하게 사용·정착시키는 운영 레이어다. Salesforce Flow로 마케팅 반복 업무를 자동화하고, Salesforce와 Slack을 실제 연결해 Slack 기반 러닝 챌린지와 Agentforce 직원용 도우미를 운영한다. Agentforce/Slack은 설계만 남기는 옵션이 아니라 최종 시연에 포함할 목표 기능이다. 현재 Developer Edition에서 기능이 비활성이라면 Agentforce 포함 Developer Edition 또는 승인된 라이선스/Slack workspace를 확보해야 하며, 실제 연결·권한·동작 검증을 완료하기 전에는 완료라고 표시하지 않는다. 프로젝트는 Salesforce 자체 업무(캠페인·CRM)도 Salesforce로 구성하는 합성 Salesforce-on-Salesforce 실험이다. 실제 Salesforce Korea 내부 프로세스라고 주장하지 않는다.

제품의 성과는 기능 수가 아니라 다음 질문으로 판단한다.

1. 웨비나 등록에서 동의·중복·지역/관심 검사를 통과한 리드가 캠페인 출처와 함께 올바른 후속 담당자에게 전달되는가?
2. PreSales가 그 리드의 컨텍스트를 이어받아 Discovery의 요구·제약·성공 기준을 솔루션·데모·테스트에 연결하는가?
3. Marketing Ops가 승인 근거로 Agentforce 초안을 만들고 사람이 검토·승인하며, Slack 학습 챌린지와 자동화로 반복 사용을 정착시키는가?
4. 관리자와 고객이 요구사항부터 데이터·보안·테스트·배포·교육·운영 이관까지 근거를 따라갈 수 있는가?

이 프로젝트는 특정 Salesforce 내부 조직이나 실제 회사의 내부 시스템을 재현하지 않는다. 합성 회사와 합성 레코드로 Salesforce를 이용한 업무혁신 PoC를 만든다. 업종별 고객 제안 시에는 공통 플랫폼 구조 위에 고객의 실제 요구와 라이선스에 맞는 구성을 제안한다.

## 2. 고객 상황과 문제 가설

### 가상 고객

국내 B2B 소프트웨어 기업. 기업 고객 대상 세미나·콘텐츠·제품 데모로 수요를 만들며, 복수 이해관계자가 참여하는 상담·제안 과정을 운영한다. 회사명과 규모는 PRD에서 고정하지 않는다.

### 가상 현재 업무 (PRD 테스트 가정)

웨비나가 월 1회 열린다. 마케터는 brief와 승인된 제품 근거를 모아 초대/소개 자료를 만들고, 외부 이벤트 도구의 등록 CSV를 CRM에 옮긴다. SDR은 동의·중복·담당 지역을 확인한 뒤 첫 후속을 맡는다. PreSales는 요구사항·SSO/API/데이터 이관 제약을 발견해 맞춤 데모와 제안 범위를 만든다. AI 도구 사용을 원하지만 승인된 데이터와 검토 책임이 정해져 있지 않다. 이 상황은 실제 관찰 사실이 아니라 build scenario이며, 포트폴리오 내에서 사실로 둔다.

### 문제 가설

- 마케팅 브리프와 승인된 제품 근거가 파일·대화·캠페인 레코드로 분산돼 콘텐츠 재작업이 생긴다.
- 이벤트 등록 데이터가 CRM 유입 후에도 동의·출처·중복·담당자 정보가 빠질 수 있다.
- 후속 담당자 지정과 첫 업무 생성이 수작업이어서 처리 지연과 인계 누락이 생길 수 있다.
- Discovery 노트가 요구사항, Salesforce 기능 적합성, 데모와 테스트에 연결되지 않는다.
- AI 도구 사용이 개인 실험에 머물고 프롬프트, 근거, 검토, 피드백과 실패 절차가 통일되지 않는다.
- 사용량 증가를 생산성 향상으로 오해할 수 있으며, 기준선과 결과 정의가 없다.

이 항목은 실제 인터뷰 전 가설이다. 페르소나 desk review나 PRD 검토를 통과했다고 실제 기업에서 확인된 문제로 간주하지 않는다. 포트폴리오 구현에서는 시나리오 입력으로 사용하고, 고객 제안서로 전환할 때는 Discovery에서 검증한다.

## 3. 목표, 비목표, 성공 판단

### 목표

- 마케팅 수요 생성부터 영업·프리세일즈 후속까지 추적 가능한 CRM 흐름을 제공한다.
- 동의·중복·필수 데이터·담당자 분기 규칙을 명시하고 예외를 사람 검토로 보낸다.
- 고객 Discovery 요구를 플랫폼 기능·구현·인수 테스트와 연결한다.
- AI 활용을 승인된 사용 사례, 근거, 사용자 검토, 피드백과 명시된 사용 권한 안에서 시험한다.
- 요구사항, 설계, 테스트, 배포, 교육과 운영 지원을 포함한 SI 제안 패키지를 만든다.
- 실제 기준선 측정 전에는 시간 절감·전환 개선·ROI를 성과로 주장하지 않는다.

### 비목표

- Aurora Owners 360, VoC Lens, CRM-LOOP, salesforce-arch의 기능을 복제하거나 기존 데이터를 수정하지 않는다.
- 실제 고객·지원자·연락처·영업 기회 데이터를 수집하거나 공개 발송·광고·Slack 메시지를 보내지 않는다.
- Marketing Cloud, ERP 또는 행사 플랫폼의 라이선스·연동이 제공된다고 전제하지 않는다. Agentforce와 Slack은 최종 목표 기능이며, 필요한 Edition/add-on/workspace 접근을 먼저 확보한다.
- 고객 서비스 Case/VOC/차량 생애주기 기능을 새로 만드는 CX 제품을 구축하지 않는다.
- AI가 동의, 적격성, 담당자, 승인, 외부 발송, 가격·제안 결정을 내리지 않는다.
- 이 포트폴리오만으로 모든 Salesforce 전문 직무의 경력 요건을 대체한다고 주장하지 않는다.

### 성공 기준

**통제 기준:** 골든 테스트에서 동의 미확인/거부, 미지원 입력, 필수값 누락은 모두 안전한 대기·사람 검토로 처리한다. 외부 메시지는 자동 발송하지 않는다. 모든 P1 요구사항에 테스트와 증거가 연결된다.

**성과 가설:** 첫 후속까지의 시간, Discovery 완성도, 캠페인-기회 추적률, AI 초안 검토·수정·반려, 작업 시간은 지표 정의와 기준선 측정 후 목표를 정한다. 데모용 합성 레코드에서 나온 수치는 실제 운영 성과가 아니다.

## 4. 사용자와 페르소나

| 역할 | 목표 | 필요한 기능·정보 |
|---|---|---|
| 매출·마케팅 책임자 (구매자/후원자) | 캠페인·영업 파이프라인·도입 위험을 한눈에 보고 투자 결정을 내림 | 정의된 KPI, 기준선, 단계별 비용·가정·리스크, 의사결정 게이트 |
| Marketing Operations (주요 사용자) | 캠페인·콘텐츠·이벤트 등록을 안정적으로 운영하고 반복 작업을 줄임 | 캠페인 브리프, 승인된 근거, 동의·출처, 예외 큐, 검토 상태, 교육 자료 |
| SDR/Account Executive | 빠르게 맥락을 파악하고 적절한 다음 업무를 수행 | 데이터 완전성, 소유자·사유, 응답 기한, Campaign과 Activity 이력 |
| PreSales/Solution Consultant | 고객 문제를 요구사항, 솔루션 적합성, 데모, 기술 검증과 제안에 연결 | Discovery 구조, 요구사항 추적, 시스템 경계, 기술 위험·반론, 데모 스크립트 |
| Salesforce 관리자/플랫폼 소유자 | 변경·접근·데이터·배포를 통제하고 안정적으로 운영 | 객체·권한·Flow/Apex 설계, 로그·오류 큐, 배포·롤백·Runbook |
| 보안·데이터 검토자 | 민감정보와 AI·외부 시스템 경계를 통제 | 데이터 분류, 보존·접근 정책, 비밀 관리, AI 라이선스·데이터 흐름 검토 |

사용자 역할은 가상의 시나리오다. 실제 사람을 인터뷰하지 않았으며, 인터뷰 필요사항은 `PRD-REVIEW.md`에 기록한다.

## 5. 주요 사용자 여정

### MVP vertical slice (P0 빌드 경계)

첫 번째 완료 시나리오는 **마케팅 브리프/웨비나 준비 → Agentforce 초안 보조와 사람 승인 → 이벤트 참석자 CSV → 동의·필수값·중복 검사 → Campaign Member 및 Lead 연결 → 결정적 담당팀 라우팅 → Flow 후속 Task·Slack 리마인더 → PreSales Discovery 및 Requirement 기록 → Agentforce/Slack 학습 챌린지 → 데모/수용 테스트 근거 연결**이다. 한 개의 합성 캠페인과 고정 시드 데이터를 이용해 Salesforce와 Slack 양쪽에서 처음부터 끝까지 재현한다.

MVP의 주 사용자는 Marketing Operations이며, SDR/PreSales가 인계 결과와 Discovery를 이어받고 Salesforce 관리자가 예외·권한·배포를 검수한다. Flow로 반복 등록검사·캠페인 멤버 상태 반영·후속 Task/리마인더를 자동화한다. Agentforce workflow는 승인된 입력→승인 제품 근거 검색→초안/요약→사람 검토·수정/반려→피드백 측정을 실제 Salesforce에서 시연한다. Slack workspace를 Salesforce와 연결해 주간 러닝 챌린지 공지·미션 제출·도움 요청·완료 기록을 자동화하고, 허용된 경우 직원 Agentforce agent도 Slack에서 호출한다. 생성·메시지는 합성 데이터와 내부 테스트 채널만 사용하며 외부 고객 발송은 자동화하지 않는다. 기능 게이트가 미충족이면 BLOCKED로 남기고 필요한 org/workspace 권한을 확보해 연결을 마친다.

**MVP 완료 판정:** 합성 golden case 전부가 예상 상태·사유로 처리되고, 허용되지 않은 동의/입력은 격리되며, 같은 외부 요청 재전송으로 중복 CRM 레코드나 Task가 생기지 않는다. 정상 케이스 한 건은 캠페인 출처부터 후속 Task와 Discovery/Requirement 테스트 근거까지 조회 가능해야 한다. 실제 시간 절감률·전환율·ROI는 이 판정에 포함하지 않는다.

### 고정 합성 golden cases

| ID | 입력/상황 | 기대 결과 |
|---|---|---|
| G01 | 필수값·동의·지원 지역/관심사 모두 정상 | CRM 연결, 담당팀 및 Task 생성 |
| G02 | 동의 거부 | 격리, 마케팅 후속/AI 후보 차단 |
| G03 | 동의 미확인/null | 사람 검토, 후속 자동 생성 차단 |
| G04 | 필수값 누락 | 유효성 오류와 수정 사유 기록 |
| G05 | 미지원 지역 또는 관심사 | 사람 검토 큐 |
| G06 | 같은 외부 event/request ID 재전송 | 기존 처리 결과 반환, 중복 0 |
| G07 | 이름/이메일 유사 중복, 식별자 불일치 | 자동 병합 금지, 사람 검토 |
| G08 | 같은 참석자의 등록→참석 상태 갱신 | 기존 Campaign Member 갱신, 중복 생성 없음 |
| G09 | mock source timeout 후 재처리 | 재시도 횟수·결과 추적, 중복 없는 복구 |
| G10 | 형식 손상 또는 매핑 불가 필드 | 해당 행 격리, 나머지 행 처리와 대사 |
| G11 | AI 기능/권한 비활성 | 비AI 수동 경로 유지, AI 기능은 blocked 표시 |
| G12 | 라우팅/저장 단계 부분 실패 | 오류 상태·재처리 지점 보존, 조용한 성공 처리 금지 |

이 케이스들은 구현 전 검증 기준을 고정하는 합성 입력이며, 실제 고객 분포나 현업 발생률을 대표하지 않는다.

### J1. 캠페인 준비와 콘텐츠 검토

Marketing Operations가 목적·대상·승인된 주장·CTA·일정·근거 자료를 담은 브리프를 작성한다. Agentforce가 승인된 grounding에서 초안을 생성하고 검토자에게 전달한다. 초안은 검토·수정·승인 또는 반려를 거친다. 승인 전 외부 게시·발송으로 연결되지 않는다. Agentforce 설정이 없으면 이 여정은 구현 blocked 상태이며, 수동 템플릿은 fallback 검증용이지 AI 완료 대체물이 아니다.

### J2. 이벤트 등록과 리드 인계

합성 등록 데이터가 CSV 또는 계약을 고정한 mock API로 유입된다. 요청 ID와 원본 출처로 중복을 방지하고, 동의·필수값·중복 여부를 검사한다. 거부/미확인/오류 레코드는 격리·사람 검토로 보낸다. 정상 레코드는 Campaign Member와 Lead/Contact에 연결되고, 고정된 업무 규칙에 따라 팀·담당자·후속 Task가 만들어진다.

### J3. Discovery·솔루션 설계·제안

PreSales는 문제, 현행, 사용자, 기대 결과, 데이터, 시스템, 통합, 보안, 제약, 성공 기준을 정리한다. 요구사항을 Salesforce 기능 후보·fit/gap·데모 시나리오·테스트·위험에 연결한다. 제안서에는 제품 권한, 범위, 비용·일정 가정, 위험, 제외사항과 다음 결정을 명시한다.

### J4. AI 채택·개선

Agentforce use case, 권한·데이터 분류·승인 기준·prompt version을 등록한다. 실제 초안 결과에 검토·수정·반려·피드백을 남기고, 부족한 근거·동의 미확인·모델 오류는 질문/사람 검토로 돌린다. 비AI 경로는 장애 시 업무 연속성을 위한 fallback이며 Agentforce E2E 수용을 대신하지 않는다.

### J5. Ohana 기반 Slack 러닝 챌린지

Ohana는 Salesforce의 공식 내부 운영을 재현하는 뜻이 아니라, 서로 돕고 배우는 동료 커뮤니티 원칙을 포트폴리오 학습 프로그램에 적용한다. 4주 챌린지의 주차별 주제는 안전한 AI 입력, 승인 근거로 Agentforce 초안 만들기, Salesforce Flow/Slack 자동화 사례, 결과 공유·회고로 구성한다. Slack workspace에서 Salesforce Flow 공지와 Slack Workflow Builder 제출/도움 요청을 자동화한다. 참여자는 합성 예제로 미션을 수행하고 팁·막힌 점·재사용 가능한 예시를 공유한다. 참여 점수로 인사평가를 하거나 실제 고객 정보를 챌린지에 넣지 않는다.

### J6. 배포·운영 인계

요구사항·코드·테스트·권한·설정·배포 버전을 연결한다. UAT 승인, 배포 검토, 롤백 계획, 지원 담당, 오류 큐와 운영 지표를 확인한 뒤 관리자·사용자 자료를 전달한다.

## 6. 기능 요구사항

우선순위: **P0** = PoC 완료에 필수, **P1** = 범위가 허용되면 포함, **P2** = 라이선스/다음 단계 조건부.

| ID | 우선순위 | 요구사항 | 수용 근거 |
|---|---|---|---|
| FR-01 | P0 | Campaign, Campaign Member, Lead/Contact, Account, Opportunity, Task 관계와 출처를 추적한다. | 합성 흐름 한 건을 등록부터 다음 Task까지 재조회 |
| FR-02 | P0 | 동의 상태·시점·출처를 확인하고 거부/미확인 상태에서는 마케팅 AI 후보 생성과 외부 발송 경로를 차단한다. | 거부·null 테스트에서 대기/사유 확인, 발송 0건 |
| FR-03 | P0 | 동일 외부 이벤트 재전송은 중복 Lead/Campaign Member/Activity를 만들지 않는다. | 같은 요청 ID 2회 처리 후 중복 0건 |
| FR-04 | P0 | 지역·관심사·세그먼트 등 설정된 결정적 기준으로 라우팅하고 예외·누락은 사람 검토로 보낸다. | 정상·경계·누락·미지원 골든 케이스 예상 결과와 일치 |
| FR-05 | P0 | 담당자 인계 때 다음 Task, 기한 정책, 출처, 분기 사유를 기록한다. | 레코드·Task·사유 재조회 |
| FR-06 | P0 | Discovery와 Requirement를 Opportunity 또는 Account에 연결하고 기능·수용 테스트·위험을 추적한다. | 모든 P1 요구사항에 설계 및 검증 링크 존재 |
| FR-07 | P0 | 역할·객체·필드 접근을 정의하고 실행 사용자 권한을 검증한다. | 사용자 역할별 접근 매트릭스 테스트 |
| FR-08 | P0 | 데이터 사전·샘플·합성 생성 시드·로드 결과·오류 대사를 제공한다. | 입력/성공/실패 수량 대사 일치 |
| FR-09 | P0 | 지표 정의, 분자/분모, 기간, 제외 기준과 데이터 출처를 문서화한다. | 보고서 값을 원본 레코드로 재계산 |
| FR-10 | P0 | CI 또는 반복 가능한 검증 절차로 변경·테스트·배포 결과를 남긴다. | 깨끗한 checkout에서 검증 반복, 오류와 범위 기록 |
| FR-11 | P1 | 캠페인 브리프와 승인된 제품 근거를 Content·Events·Demand Gen 자산 요청에 연결한다. | 브리프에서 승인/반려/수정 이력 재조회 |
| FR-12 | P1 | 운영자가 오류·재시도·중복 수신·부분 실패를 확인하고 안전하게 재처리한다. | mock 장애 테스트 후 원본/시도/최종 상태 추적 |
| FR-13 | P1 | 관리자·마케터·영업·프리세일즈용 대시보드와 Playbook을 제공한다. | 역할별 정보와 지표 계산 근거 확인 |
| FR-14 | P0 | Agentforce Marketing Enablement Agent가 승인 제품 근거에 기반해 캠페인/이벤트 초안을 만들고 사람 검토·수정·반려·승인을 기록한다. | 실제 Agentforce 실행, 근거 추적, 안전한 거절/fallback과 사람 승인 시연 |
| FR-15 | P0 | Salesforce org와 Slack workspace를 연결하고 Flow/Slack Workflow Builder로 러닝 챌린지 공지·제출·리마인더·완료 공유를 자동화한다. | 실제 연결 상태와 합성 미션 자동화 end-to-end 시연, 필요한 플랜·관리자 권한 확보 |
| FR-16 | P0 | Agentforce 출력은 합성 gold-set으로 근거성·완전성·거절/확인·사람 검토 결과를 평가한다. | unsupported claim/동의 차단 등 안전 케이스 통과. 문안 품질과 안전 통과를 분리 보고 |
| FR-17 | P0 | Flow로 이벤트 등록 검증, Campaign Member 상태 반영, 담당자 후속 Task·기한 알림 등 반복 마케팅/인계 업무를 자동화한다. | Flow 인터뷰·결정표와 테스트로 정상·예외·중복 동작 및 사람 개입 지점을 확인 |
| FR-18 | P0 | Ohana 원칙의 4주 Slack AI·자동화 러닝 챌린지를 실제 운영하고 주간 미션·제출·동료 도움·진행/피드백을 측정한다. | Slack에서 합성 미션 공지→응답→완료/피드백 기록 end-to-end 검증 |
| FR-19 | P0 | Agentforce Employee Agent를 Slack에 연결해 승인된 프로젝트 지식/AI·Flow 사용법을 안내하고 필요 시 안전한 Flow를 실행한다. | Slack agent 호출, Salesforce 권한 준수, 허용·거부·오류 시나리오 검증 및 필수 add-on/workspace 권한 확인 |
| FR-20 | P0 | PRD/ACCEPTANCE와 동기화되는 한국어 workshop-style 정적 가이드북을 제공한다. 차시별 목표·사전조건·Claude prompt·예상 artifact·실행 검수·복구·완료 상태를 포함한다. | 로컬 build/preview, 네비게이션·검색·접근성 기본 검사, 모든 차시와 acceptance 연결 및 실제 runtime 상태 readback |

## 7. 데이터 모델·출처

### Salesforce 표준 데이터

`Campaign`, `CampaignMember`, `Lead`, `Contact`, `Account`, `Opportunity`, `Task`를 우선 검토한다. Lead 변환·중복·Campaign 연결 규칙은 실제 Dev Edition에서 사전 검증한다.

P0 최소 데이터 경계는 표준 CRM 객체와 `Discovery__c`, `Requirement__c`, `Integration_Run__c`, `Marketing_Brief__c`, `AI_Review__c`, `Learning_Mission__c`, `Learning_Submission__c` 후보로 제한한다. Agentforce와 Slack 연동을 실제 검증하기 위해 필요한 설정/권한 외에는 확장하지 않는다. 동의는 상태·시점·출처를 잃지 않게 저장하고, 기존 Org의 표준 동의 모델 및 기능 가용성을 확인한 뒤 표준/커스텀 필드 선택을 확정한다.

### PoC 전용 데이터 후보

- `Discovery__c`: 현행·문제·목표·제약·성공 기준
- `Requirement__c`: 우선순위·수용 기준·기능 매핑·테스트 증거
- `Marketing_Brief__c`: 목표·세그먼트·승인 근거·콘텐츠 요청
- `AI_Review__c`: use case·프롬프트 버전·결과 상태·검토/수정/반려
- `Integration_Run__c`: 출처·요청 식별자·처리 상태·재시도·비식별 오류
- `Learning_Mission__c` / `Learning_Submission__c`: 4주 미션·참여 상태·제출물 링크·동료 도움·회고 (합성/교육 자료만)

AI 사용 로그에는 원본 프롬프트·생성문 전체나 민감한 사용자 입력을 기본 수집하지 않는다. 제품 기능·권한에 따라 가능한 최소 상태/메타데이터만 기록한다.

### 데이터 출처 규칙

- Salesforce의 모든 데모 레코드는 합성 생성한다. 회사·사람·연락처·활동은 실존과 연결하지 않고 이메일은 `example.test` 도메인만 쓴다.
- 공개 통계·공개 제품 문서는 시장 배경/설계 근거에만 사용한다. 공개 자료로부터 개인 연락처나 영업 대상 명단을 만들지 않는다.
- 각 필드는 source, synthetic/public, 생성 규칙, 갱신일, 라이선스를 데이터 사전에 기록한다.
- CRM-LOOP·salesforce-arch·Aurora Owners 360의 기존 레코드·규칙·데이터를 복사하지 않는다.

### 데모 데이터 목표량

가상 Account 30~50개, Contact/Lead 100~200개, Campaign 6~10개, Campaign Member 200~500개, Opportunity 30~80개, Discovery/Requirement와 AI Review는 각 20~100개를 초기 제안량으로 둔다. 이는 시험 데이터 볼륨이지 시장·성과 목표가 아니다. Developer Edition 용량을 확인해 조정한다.

## 8. 아키텍처와 제품 라이선스 경계

### PoC에서 구현·검증할 후보

- Developer Edition의 Salesforce Platform/Core CRM에서 합성 데이터, 표준 객체, 필요한 Flow/Apex/LWC, 권한, 보고서, 테스트를 구성한다.
- 이벤트 유입은 CSV 또는 독립 mock API로 시험하고, API 계약에 외부 요청 식별자, 중복 방지, 오류 응답, 재처리 규칙을 포함한다.
- 실제 조직 기능·권한을 확인하고, 현재 사용 불가한 기능은 blocked/target architecture로 구분한다.

### 목표 아키텍처 옵션

Agentforce/Prompt Builder와 Salesforce↔Slack 연결은 최종 PoC에서 실제 구현·검증할 필수 범위다. 현재 조직의 Agentforce가 비활성이라면 이를 우회 주장하지 않고, Agentforce-enabled Developer Edition/승인된 org와 요구되는 add-on을 마련한다. Slack Flow actions/Workflow Builder/Slack에서 Agentforce 호출은 실제 workspace·plan·admin approval을 확보한다. Marketing Cloud/Account Engagement, ERP/iPaaS는 선택 옵션이며, Data Cloud는 선택한 grounding 방식에서 필요할 때만 추가한다. CRM 데이터 통합에는 대상·원천·마스터 책임·동기화 주기·삭제·정정 정책을 별도로 정의한다.

## 9. 비기능·보안·AI 통제

- **보안:** 최소 권한, CRUD/FLS/Sharing, 실행 주체, 권한 경계, 비밀정보 저장소, 로그 비식별화, 레코드 접근 테스트를 문서화한다.
- **개인정보:** synthetic-only. 동의 거부/철회, purpose, source, timestamp, retention과 삭제 요청 처리 기준을 설계한다.
- **신뢰성:** 중복 수신 idempotency, 재시도 상한, 실패 큐, 상관관계 ID, 데이터 대사를 정의한다.
- **확장성:** Apex bulkification, SOQL/DML 한도, 다중 레코드 테스트, Flow 재귀·부분 실패 방지를 검증한다.
- **AI 안전:** 허용된 입력·근거만 사용, prompt injection 경계, 생성 사실의 근거 확인, 사람 검토, 사용 중지·수동 대체 흐름을 명시한다.
- **AI 평가:** Agentforce 실제 실행을 수용 기준으로 한다. 합성 gold-set으로 근거 부합/누락 정보의 확인 요청/금지 입력 차단/사람 검토 결과를 기록한다. 사용 불가면 기능 미완료/blocked 상태다.
- **감사:** PRD 요구사항, 승인, 변경, 테스트, 배포, 피드백이 연결되도록 이력을 남긴다.
- **접근성/사용성:** 주요 플로우의 필수 입력, 오류 안내, 키보드/화면 크기, 역할별 최소 단계 검토를 인수 항목에 포함한다.

## 10. KPI 정의

| 지표 | 정의 초안 | 주의점 |
|---|---|---|
| 이벤트→후속시간 | 등록/참석 시각부터 첫 담당자 Task 또는 활동까지 | 시각 누락·영업시간 기준 처리 정의 필요 |
| 동의 예외율 | 동의 미확인/거부 건 ÷ 전체 접수 건 | 적격/제외 분모를 분리 |
| 중복·유입 오류율 | 중복 또는 실패 건 ÷ 전체 유입 요청 | 재시도 중복은 오류와 별도 집계 |
| Discovery 완성도 | 필수 질문 응답·요구사항 연결이 완료된 상담 비율 | 완료 정의와 필드 목록 선결 |
| 요구사항 추적률 | P1 요구사항 중 구현·테스트 증거 연결 비율 | 목표는 100% |
| AI 검토 결과 | 승인·수정·반려 건을 use case/prompt version별 분류 | 사용 건수만으로 가치 주장 금지 |
| 작업시간 변화 | 동등한 과제의 기준 흐름·보조 흐름 소요시간 비교 | 표본, 난이도, 사용자, 관찰 기간을 명시 |
| 채택 마찰 | 권한 오류, 실패, 재시도, 수동 우회, 설문 피드백 | 미응답과 사용 중단도 기록 |

AI가 사용 가능하면 합성 평가셋은 승인 근거가 충분/부족한 사례, 동의 거부·미확인, 악성 또는 무관한 입력, 다국어/한국어 톤, 일정·제품 주장을 포함한다. 안전 게이트는 결정적 통과 기준으로 평가하고, 문안 품질과 사용자 만족은 별도 사람 평가로 남긴다. 모델 간 우열·생산성 개선은 평가 설계와 표본이 갖춰지기 전 주장하지 않는다.

실제 목표치는 파일럿 이전 기준선과 사용자 합의 후 정한다. 사전 설정한 합성 지표를 실제 생산성 향상·ROI로 보고하지 않는다.

## 11. 범위·단계 게이트

1. **Gate 0 — Discovery/PRD:** 문제 가설·사용자·기준선·라이선스·데이터 소유권 확인. 미확인 사항과 승인자를 기록.
2. **Gate 1 — Core CRM PoC:** 합성 캠페인/리드/동의/중복/라우팅/Task. 골든 테스트와 권한 검사 통과.
3. **Gate 2 — Presales workflow:** Discovery·Requirement·fit/gap·데모·제안 증거 추적. 사용자 UAT 완료.
4. **Gate 3 — Integration & operations:** mock 또는 승인된 API, 대사·재시도·오류 큐, CI·배포·롤백·Runbook.
5. **Gate 4 — Agentforce adoption:** Agentforce-enabled Developer Edition/승인 org를 확보하고 실제 Agentforce Marketing Enablement Agent를 구성·평가·시연한다. 필요한 add-on/권한이 없으면 프로젝트는 BLOCKED이며, 문서만으로 통과 처리하지 않는다.
6. **Gate 5 — Slack enablement:** Salesforce org↔Slack workspace를 실제 연결하고 Salesforce Flow Slack actions와 Slack Workflow Builder/Agentforce in Slack을 구성한다. Pro/Business+/Enterprise 및 관리자 승인 등 필요한 조건을 충족해 미션 공지→제출→피드백→완료까지 검증한다.
7. **Gate 6 — Guidebook:** 정적 workshop site와 0–8 차시, 안전/라이선스 경계, 검증 증거와 문제 해결 가이드를 완성한다.
8. **Gate 7 — Handover:** 교육·운영자 인계·측정 정의·개선 백로그·최종 제안 패키지.

각 Gate에는 산출물 소유자, 승인자, 테스트, 진입 조건, 종료 조건을 백로그에서 추가한다. PRD 단계에서 공수·달력 기간을 임의로 고정하지 않는다.

## 12. 역할별 포트폴리오 증거

| 지원 직무 | 이 프로젝트에서 보여줄 증거 | 별도 제품 실습이 필요한 경우 |
|---|---|---|
| PreSales/Solution Engineer | Discovery 기록, 다중 이해관계자 시나리오, 아키텍처, 데모, 기술 반론, 제안·로드맵 | 실제 고객 환경·산업 전문성 요구 시 별도 경험 |
| Salesforce BA/Consultant | AS-IS/TO-BE, 요구사항·fit-gap, Acceptance, UAT, 변경관리 | 고객사 특정 방법론·산업 규정 |
| Salesforce Developer | Apex/LWC/Flow, 데이터 모델, REST 계약, 테스트, CI/CD, 권한 | 금융/통신/산업 클라우드 전용 구현 요구 |
| Admin/CRM Ops | 설정·Flow, 권한, 데이터 품질, 리포트, 릴리스·운영 절차 | 대규모 사용자 운영·장기 장애 경험 요구 |
| Marketing/AI Enablement | 캠페인·프롬프트·승인·Playbook·교육·adoption 측정 | Marketing Cloud/Slack 실습이 필수인 공고 |
| Data/Integration | 매핑·SQL/SOQL·이관·API·대사·재처리·Data 360 옵션 설계 | 고객별 미들웨어/클라우드 플랫폼 요구 |

경력 연차, 실제 운영·고객사 수행 실적, 특정 제품 라이선스는 프로젝트 결과로 대체할 수 없다. 지원서에는 직접 구현/검증/설계/미검증 범위를 구분한다.

공고와 공개 직무 설명의 출처·반영 기준은 [`REFERENCES.md`](REFERENCES.md)에 기록한다. 이 매핑은 공고를 반복적으로 대체하지 않는다. 지원 시에는 해당 공고에서 요구하는 제품과 경험을 다시 대조한다.

## 13. 주요 리스크와 결정 보류

| 리스크/미결정 | 영향 | 처리 |
|---|---|---|
| Developer Edition/Slack 제품 권한·플랜 | 현재 org에서 Agentforce 비활성, Slack Workflow Builder/Employee Agent에 필요한 plan/add-on 부재 가능성 | Agentforce-enabled Developer Edition과 적합한 Slack plan/workspace를 확보하기 전까지 BLOCKED. 기능을 축소해 완료 처리하지 않음 |
| 고객 문제 가설 미검증 | 가치·우선순위가 임의 설정될 수 있음 | 공고 기반 포트폴리오 시나리오임을 명시하고 이후 현업 리뷰 필요 |
| 범위 과다 | 다중 클라우드·통합·AI·운영을 모두 얕게 만들 수 있음 | 필수 Agentforce·Slack E2E를 단일 데모 흐름에 집중. Marketing Cloud/ERP 등 주변 제품은 옵션 |
| 합성 데이터의 현실성 | KPI 분포를 실제 업무처럼 오인할 수 있음 | 생성 규칙·시드·합성 표시·결과 제한 기록 |
| 실제 AI 기준선 부재 | 효과·품질 주장 불가 | 가설 실험 정의 후 실사용자·동등 과제 기반 측정 전까지 주장 보류 |
| 이전 프로젝트 중복 | 포트폴리오가 비슷한 Salesforce CRM 앱으로 보일 수 있음 | Aurora/CX, CRM-LOOP 캠페인 분석, salesforce-arch 검증과 차별성 검사 유지 |

## 14. PRD 변경 기록

- v1.0: B2B 엔터프라이즈 소프트웨어 시나리오, 직무별 요구 커버리지, 데이터·보안·라이선스 경계, 수용 기준, SI 단계 게이트와 커리어 증거를 정의. 6개 desk-review 페르소나의 지적을 반영.
- v1.1: 국내 B2B workflow automation SaaS 합성 시나리오, 단일 MVP vertical slice와 G01–G12 golden cases를 고정.
- v1.2: Agentforce Marketing/Employee Agent 실제 실행, Salesforce↔Slack 연결, Slack Workflow Builder 러닝 챌린지 자동화를 P0 완료 조건으로 승격. 미확인 기능은 옵션으로 축소하지 않고 자원·권한 확보 전 BLOCKED로 관리.
- v1.3: workshop-style 가이드북 웹사이트와 차시별 프롬프트/검수/복구 가이드를 P0 산출물로 추가.
