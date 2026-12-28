# Enterprise Salesforce Discovery·Demo·제안 시나리오

이 자료는 PRD에 따른 가상 B2B 소프트웨어 고객용 프리세일즈 패키지 초안이다. 실제 고객 인터뷰나 회사 운영 자료가 아니다.

## 1. 제안 미팅 목적

세미나·콘텐츠에서 만든 수요가 영업 상담과 Salesforce 제안까지 이어지는 과정에서 데이터·업무·AI 통제가 끊기는 지점을 발견한다. 확인된 사실, 가설, 미결정 사항을 구분하고 짧은 PoC로 검증할 요구사항을 합의한다.

## 2. Discovery 질문

### Business / C-level

1. 캠페인에서 기회까지 이어지는 현재 업무 흐름은 무엇이고 어디서 담당자가 바뀌나요?
2. 리드 후속 누락·지연·중복이 사업에 주는 영향은 어떻게 관찰하나요?
3. 경영진이 PoC 후 결정하고 싶은 것은 예산, 플랫폼, 조직 변경 중 무엇인가요?
4. 현재 기준선으로 측정 가능한 지표와 신뢰할 수 있는 출처는 무엇인가요?

### Marketing Operations / Sales / PreSales

1. 캠페인 브리프·승인 근거·이벤트 등록·동의 상태는 어떤 도구에서 관리하나요?
2. 누가 콘텐츠를 검토하고, 승인/수정/반려 기준은 무엇인가요?
3. 예외·중복·동의 미확인은 누가 처리하고 SLA와 에스컬레이션은 어떻게 되나요?
4. 첫 상담에서 고객의 현행, 문제, 성공 기준, 기술 제약을 어떤 형식으로 기록하나요?
5. 기술 반론, 구현 범위, 데이터 이관, 보안 검토에는 어떤 역할이 참여하나요?

### IT / Data / Security

1. 시스템 오브 레코드, 마스터 데이터, 외부 이벤트/ERP/기존 CRM 경계는 무엇인가요?
2. 실시간과 배치 연동, 중복 방지, 재처리, 오류 알림은 어떤 방식이 필요하나요?
3. 사용자 역할, 개인정보·동의·보존·삭제 기준과 AI 사용 제한은 무엇인가요?
4. Salesforce edition/product license, 기존 DevOps·샌드박스·배포 승인 경로는 무엇인가요?

## 3. 가설·사실·결정 로그

| 유형 | 기록 예시 |
|---|---|
| 확인된 사실 | 고객 자료/인터뷰에서 직접 확인하고 출처·일자를 보관 |
| 가설 | 수작업 인계가 지연을 만든다는 주장, 검증 방법·담당자 기록 |
| 제약 | edition/licence, 개인정보 정책, API 한도, 기존 시스템 |
| 결정 | 승인자, 근거, 결정 일시, 영향을 받는 범위 |
| 보류 | 추가 자료·담당자·기한·다음 검토 시점 |

## 4. 데모 흐름 (10분)

1. **문제:** 캠페인 브리프·등록·후속·Discovery가 끊기는 현재 상태를 한 장으로 설명.
2. **Marketing:** 캠페인 목적/근거/승인 상태를 보여주고 AI가 가능한 경우에만 검토용 초안을 생성. 라이선스가 없으면 미사용과 수동 경로를 표시.
3. **Data/Integration:** 합성 이벤트 입력이 campaign과 lead에 연결되고 같은 요청 재전송이 중복을 만들지 않는지 확인.
4. **Governance:** 동의 미확인/거부 입력을 실행해 AI 후보·외부 전송을 차단하고 사람 검토 사유를 보임.
5. **Sales:** 명시된 기준으로 route와 Task를 생성하고 담당자·출처·기한을 재조회.
6. **PreSales:** Discovery의 문제·성공 기준·제약을 Requirement와 제품 기능/fit-gap/테스트에 연결.
7. **Delivery:** 요구사항 추적표, 테스트 결과, 보안 경계, 배포·롤백·운영 Runbook을 보여줌.
8. **Value:** KPI 정의와 데이터 표본·기간·제한을 읽고 다음 pilot 결정 한 가지를 제안.

## 5. 요구사항-솔루션 추적 예시

| 고객 요구 | 후보 솔루션 | 검증 방법 | 제약/결정 |
|---|---|---|---|
| 이벤트 유입 후 중복 등록 방지 | 외부 이벤트 키, 표준 Campaign Member, duplicate rule/Flow/Apex | 같은 합성 요청 두 번 전송 후 레코드·처리 로그 비교 | 고객 키 규칙과 기존 CRM 마스터 확인 |
| 동의 미확인 리드 격리 | 동의 필드/표준 consent 모델 확인, Flow 분기, 사람 검토 큐 | 거부·null·철회 입력의 golden test | 보존·철회 정책, 제품 권한 확인 |
| 상담 준비 정보를 재사용 | Discovery/Requirement와 Campaign/Opportunity 연결 | 담당자 교체 후도 배경·요구·출처 확인 | 데이터 보존 및 접근권한 합의 |
| 반복 캠페인 문안 업무 보조 | 승인 근거에 grounding된 draft + human review | 합성 평가셋·근거 대조·수정/반려 검토 | AI 라이선스·모델·지역/데이터 경계 확인 |
| 운영 장애 재처리 | idempotent event, retry/error queue, audit | 장애 주입 후 중복 없이 복구·대사 | middleware/API 선택과 운영자 지정 |

## 6. 제안서 골격

1. Executive summary: 고객이 결정할 문제와 검증할 결과
2. Current state / evidence: 확인 사실·가설·미결정
3. Target operating model: 사용자, 프로세스, 예외, 책임
4. Solution architecture: Salesforce 제품/라이선스, 통합, 데이터, 보안
5. Fit/gap: 표준 기능, 구성, 커스텀, 비포함
6. Phases / deliverables: discovery, build, SIT/UAT, cutover, enablement, hypercare
7. Estimate: 역할·공수·전제·의존성·옵션·불확실성
8. Risks / mitigations: data, consent, integration, adoption, licensing, scope
9. Acceptance & handover: 테스트, 승인자, 문서, 운영 책임
10. Decision requested: 고객이 지금 승인할 항목과 다음 검토 시점

공수·금액·ROI는 고객 규모·자료·환경을 확인한 후 산정한다. 포트폴리오 가상 숫자는 실제 제안 견적으로 제시하지 않는다.
