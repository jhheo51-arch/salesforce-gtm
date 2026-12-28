# Salesforce GTM + AI Adoption Workshop Guidebook 명세

## 목적

이 프로젝트를 처음부터 끝까지 직접 만들고 검증할 수 있는 한국어 워크숍형 가이드북을 만든다. [AIforce Workshop](https://aiforce-workshop-1-df975404d70a.herokuapp.com/ko/)에서 참고할 것은 개요→준비→누적형 실습→복사 가능한 작업 지시→중간 산출물 확인→실행 테스트→마무리로 이어지는 **학습 구조**다. 그 사이트의 문구, 코드, 프롬프트, 이미지, 예시 조직 데이터를 복사하지 않고 이 프로젝트에 맞는 고유 콘텐츠를 작성한다.

가이드북은 문서 링크 모음이 아니라, 학습자가 각 차시의 목표·입력·실행·검증·오류 복구를 따라가며 Salesforce/Agentforce/Slack의 실제 동작을 완성하는 정적 웹 문서다. 구현 상태가 확인되지 않은 기능은 차시에서 완료로 표시하지 않는다.

## 제품 형태와 탐색 구조

- `guidebook/` 아래 한국어 우선 정적 사이트를 만든다. VitePress를 우선 후보로 검토하되 저장소의 Node 버전·의존성·빌드 환경을 확인하고 채택 여부를 문서화한다.
- 좌측 탐색에 개요, 준비, 실습 1–8, 검증/운영 인계, 문제 해결을 배치한다. 각 페이지는 이전/다음 실습으로 이동한다.
- 상단에서 빠른 검색, 목차, 라이트/다크 테마, 코드 복사와 GitHub 문서 링크를 제공한다. 검색/테마 등은 정적 문서 환경에서 실제 동작을 검사한다.
- 반응형 레이아웃과 키보드 탐색을 포함한다. 스크린샷은 직접 만든 합성 조직/합성 데이터에서 캡처하고 캡션에 실제 구현 상태를 적는다.
- 외부 배포는 이 저장소 명세만으로 자동하지 않는다. 로컬 build와 preview까지 검증하고, 공개 게시가 별도로 승인된 후에만 배포한다.

## 대상 독자와 진행 방식

- Salesforce Administrator/Developer Edition 사용자, Claude Code를 활용해 구현하는 포트폴리오 제작자, PreSales/Marketing Ops 학습자.
- 학습자가 구현자 역할을 맡고, Claude는 계획·구현·내부 검증·수정·증거 정리를 맡는다. 학습자는 요구사항과 최종 결과를 이해하고 수용한다.
- 차시마다 한 단계씩 진행하며, 다음 차시는 앞 차시의 artifact와 acceptance를 입력으로 삼는다.
- Claude prompt는 목표, 범위, 파일/metadata 경계, 제외사항, 완료 증거를 명시하고, 저장소 지침과 보안 경계를 따른다.
- Agentforce/Slack은 이 프로젝트의 필수 최종 기능이다. 권한/플랜이 아직 없으면 차시를 BLOCKED로 표시하고 필요한 제공 조건을 설명한다. mock이나 정적 설명으로 live 검수를 통과 처리하지 않는다.
- Agentforce Vibes의 `Bypass (trust all)` 같은 broad trust/approval bypass를 지시하지 않는다. 기본은 safe approval이며, 사용자 승인 없는 대량 쓰기·외부 발송·유료 구독·공개 배포를 하지 않는다.

## 차시 구성

| 차시 | 주제 | 앞 차시 결과 위에 추가할 것 | 핵심 검수 |
|---|---|---|---|
| 0 | 워크숍 개요 | 가상 고객 문제, personas, 목표 흐름, 아키텍처, 완료 기준 | 프로젝트 주장과 합성 시나리오/미검증 가설 구분 |
| 1 | 개발 환경과 안전한 조직 | 저장소, Salesforce CLI, 전용 Developer Edition, 테스트 Slack 채널 준비 | org 식별/권한 확인, 기존 Aurora 앱 격리, 비밀값 Git 미포함 |
| 2 | 합성 CRM 데이터 모델 | Campaign/Lead/Task 및 Discovery, Requirement, Marketing Brief, AI Review, Learning Mission 모델 | API 이름·필드·관계·FLS와 데이터 사전 대조 |
| 3 | 마케팅 인계 Flow/Apex | CSV/fixture 검증, 동의·중복·예외 분기, Campaign 상태, 담당자 Task/리마인더 | A01–A06, A09–A16 및 G01–G10 중심 테스트 |
| 4 | Agentforce Marketing workflow | 승인된 근거, 마케팅 브리프, grounded 초안 생성, 사람 검토/승인, 품질 gold-set | 실제 Agentforce 호출·Draft 저장·근거 확인·거절/fallback |
| 5 | Salesforce–Slack 연결과 자동화 | Slack 연결, Flow Slack actions, Workflow Builder 미션 공지·제출·도움·완료 자동화 | 실제 테스트 채널에서 공지→응답→Salesforce 추적 재조회 |
| 6 | Slack의 Agentforce Employee Agent | 허용된 Playbook 답변, 필요 시 allowlisted Flow 실행, 사람 권한 적용 | @mention 호출, 권한 누수/무단 쓰기/오류 거부 확인 |
| 7 | PreSales Discovery와 제안 | Discovery/Requirement/fit-gap, 데모 스크립트, 기술 반론, SI 단계·견적 가정 | 요구사항→구현→테스트 근거 추적, 라이선스 경계 |
| 8 | E2E 시연과 운영 인계 | 사용자 교육, 관리자 Runbook, adoption 측정, 결과/제한 발표 | A01–A20, G01–G12, 배포/롤백/운영 인계 증거 |

## 차시 페이지 공통 템플릿

모든 exercise는 아래 순서를 따른다.

1. **무엇을 배우나:** 학습 목표와 다음 차시에서 쓰이는 연결점.
2. **완료 결과:** 생성될 Salesforce metadata, UI, Slack workflow, 문서 artifact의 정확한 목록.
3. **사전 조건:** 앞 차시 완료 상태, 필요한 Salesforce/Slack role, org/plan/add-on 상태.
4. **안전 경계:** 어떤 조직·채널·데이터를 사용할지, 금지 작업, rollback 방법.
5. **따라 하기:** UI 경로/명령과 짧은 순서별 작업. 화면 캡처는 label과 중요 상태를 설명.
6. **Claude 실행 프롬프트:** 한 번에 하나의 책임 있는 작업만 시키는 고유 prompt, 포함/제외 범위, 수용 기준.
7. **계획 검토 지점:** 변경 대상/위험한 DML/외부 대상/예상 metadata를 실행 전 확인.
8. **검증:** 단위 테스트·Flow 디버그·SOQL/Setup readback·Slack message/workflow readback·AI quality/safety 평가.
9. **기대 결과와 증거:** 화면, 명령 출력, 레코드 필드, test ID, acceptance ID 중 무엇을 남기는지.
10. **문제 해결/복구:** 일반 오류, 진단 순서, 재시도 안전성, 중복 발송 방지, 원복 방법.
11. **완료 체크리스트:** 통과/차단/미실행을 구분하고 다음 차시 진입 조건을 명시.

차시 완료 상태는 `NOT STARTED`, `IN PROGRESS`, `BLOCKED`, `VERIFIED` 중 하나로 보여 준다. `VERIFIED`는 실제 runtime readback과 테스트 증거가 링크될 때만 쓴다.

## 네 주 Ohana 학습 챌린지 연결

웹 가이드북의 4주 학습 일정은 Slack 챌린지와 내용·ID를 공유한다.

| 주차 | 가이드 차시 | Slack 미션 |
|---|---|---|
| 1주 | 1–2 | 안전한 조직/합성 데이터/AI 입력 경계 설정 |
| 2주 | 3–4 | Flow 반복 업무 자동화와 근거 기반 Agentforce 초안 검토 |
| 3주 | 5–6 | Slack workflow 및 Agentforce Employee Agent를 테스트 채널에서 점검 |
| 4주 | 7–8 | PreSales capstone, 데모, 증거 공유, 회고·개선 제안 |

참여는 자발적이고 인사평가와 분리한다. 가이드북 진행률이나 개인별 AI 사용량을 생산성 점수로 표현하지 않는다.

## 정보 출처와 변경 관리

- 프로젝트의 구현 기준은 `docs/PRD.md`, 실제 완료 기준은 `docs/ACCEPTANCE.md`, 현재 실제 상태는 `docs/IMPLEMENTATION-STATUS.md`다.
- Salesforce/Slack 기능 설명은 공식 제품 문서 링크와 검토일을 표시한다. 라이선스/플랜에 따라 바뀔 수 있는 UI 경로·요건에는 마지막 확인일을 붙인다.
- 채용공고는 직무 증거 매핑의 출처이지 실제 고객 요구를 검증한 근거가 아니다.
- 샘플 레코드·스크린샷·테스트 대화는 synthetic only로 표시한다.
- 기능이 바뀌면 PRD/acceptance와 해당 차시를 같은 PR에서 맞춘다. 과거 내용은 stale로 남기지 않는다.

## 가이드북 인수 조건

- 한국어 static docs 사이트가 로컬에서 build/preview된다.
- 차시 네비게이션이 0–8 순서와 prereq/next 연결을 보여 준다.
- 모든 차시에 목표, 준비물, Claude prompt, 결과, 검수, trouble recovery, 완료 체크가 있다.
- live Agentforce와 Slack integration 차시는 실제 요구조건 및 acceptance IDs에 연결돼 있다.
- 사용 불가/blocked 상태와 실제 성공을 구분하고, 합성 데이터/전용 sandbox만 사용한다.
- 검색, 모바일/키보드 기본 동작, 내부 링크, 사이트 build를 검증한다.
- 문서/사이트에서 외부 발송, 유료 구독, 공개 배포, 보안 승인 우회가 자동으로 일어나지 않는다.
