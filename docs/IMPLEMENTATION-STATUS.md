# 구현 및 검증 현황

최종 확인일: 2026-12-28

## 문서·기획 상태

- `docs/PRD.md` v1.3 작성: Agentforce 실생성, Slack 양방향 연결·Workflow Builder·Slack의 Employee Agent, Flow 마케팅 자동화, workshop guidebook을 모두 최종 인수 조건에 포함.
- `docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`: 실제 연결 구성요소, 계정/플랜/관리자 조건, 안전 경계, E2E 완료 계약을 기록.
- `docs/GUIDEBOOK-SPEC.md`: 워크숍형 한국어 학습 사이트의 차시 구성과 공통 템플릿, 실제 검증 인수 조건을 기록. 사이트 자체는 아직 미구현.
- `docs/PRD-REVIEW.md` simulated desk review: 후원자, Marketing Ops, PreSales, Enterprise Architect/Security, SI Delivery/QA, AI Adoption 관점과 빌드 준비성 재검토. 실제 사용자 인터뷰는 아님.
- Desk review는 실제 고객/현업 인터뷰가 아니다. 사용자 문제 가설·기준선·비용/일정 목표는 실제 확인 전 미검증이다.
- PRD를 기준으로 실행 가능한 전체 Salesforce 기능은 아직 배포되지 않았다.

## Salesforce Developer Edition에서 확인된 조각

- Vibes Code Builder의 Salesforce DX 프로젝트에서 `CampaignPilotRouting` invocable Apex와 `CampaignPilotRoutingTest`를 생성·배포했다.
- 동의 `true`, 지역 Korea, 관심사 Content/Events/Demand Gen 조합만 `KOREA_PRESALES`와 초안 생성 **자격**을 반환한다. 나머지는 `HUMAN_REVIEW`로 fail-closed 된다.
- AI 초안을 생성하지 않고, 레코드 DML·외부 callout·메시지 발송도 하지 않는다.
- 이 조각은 기존 Aurora Owners 360/고객 데이터를 조회하거나 수정하는 기능이 아니다. Salesforce 합성 리드도 생성하지 않았다.

## 실행 증거

| 확인 | 관찰된 결과 |
|---|---|
| Apex dry-run validation | 성공. Apex component 2개, component errors 0, tests 4, test errors 0 |
| 실제 Developer Edition 배포 | 성공. Apex component 2개 |
| 수정본 재배포 | 성공. Apex tests 4개, test errors 0 |
| 최종 ApexClass SOQL 재조회 | `CampaignPilotRouting`, `CampaignPilotRoutingTest` 총 2개. API 68.0, Active |
| `sf project deploy preview` | Source Tracking 미지원 org라 실행 불가. dry-run validation 후 배포로 전환 |
| 로컬 PRD 계약 검사 | v1.2 문서 계약 검사 8개 통과, 0 실패. static contract test라 Salesforce runtime 검증을 대체하지 않음 |

로그인 URL·사용자명·토큰·레코드 식별자를 이 문서와 Git에 저장하지 않는다.

## 기능 상태 요약

| 상태 | 의미 | 현 범위 |
|---|---|---|
| VERIFIED | Salesforce에서 실행하고 같은 org에서 재조회 | 두 Apex 클래스 및 4개 Apex 테스트 |
| DOCUMENTED | 설계/요구사항 문서 작성·simulated desk review | PRD v1.1, personas, acceptance, career coverage |
| BLOCKED/CONDITIONAL | 제품 권한이나 라이선스 확인 전 미구현 | Agentforce generation/Slack agent and automation; Marketing Cloud/Data Cloud remain optional architecture unless required by selected Agentforce setup |
| NOT BUILT | PRD에는 있지만 Salesforce/Slack runtime에서 아직 안 만듦 | Campaign/Lead 시연 데이터, Flow, Discovery UI, Agentforce marketing/employee agents, Salesforce↔Slack integration, Slack challenge workflows, KPI dashboard, CI/CD, UAT |

## 다음 구현 순서

1. PRD 사용자/구매자 가설과 데이터·권한 전제를 실제 인터뷰 또는 명시적 포트폴리오 가정으로 결정한다.
2. 기존 Org에서 새 project namespace/app을 정하고 기존 Aurora 앱과 분리된 구현 계획·component manifest를 확정한다.
3. P0 synthetic campaign/event→Lead/Contact→동의/중복→Flow/Apex routing→Task를 구현하고 각 단계 레코드/로그를 재조회한다.
4. Discovery/Requirement, fit-gap, demo evidence를 구현하고 FR 요구사항-테스트 추적성을 확인한다.
5. 통합 mock, 데이터 대사, 오류/재시도, role-based access, CI/release/rollback을 검증한다.
6. AI 권한이 확인되면 별도 gold-set·human review·adoption 평가를 수행한다. 권한이 없으면 그 부분은 blocked로 남긴다.
7. 마지막으로 UAT, 교육, dashboard, 제안·발표 자료를 실제 증거와 연결한다.
