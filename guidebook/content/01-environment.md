---
title: 실습 1 · 개발 환경과 안전한 조직
nav: 1. 환경과 안전한 조직
order: 11
status: VERIFIED
checked: 2026-12-28
---
## 무엇을 배우나

조직을 식별하고 기존 앱과 격리된 이름 규칙(GTM_)을 정한다. 이후 차시의 모든 배포 대상이 이 조직이다.

## 완료 결과

- 인증된 `sf` 연결(저장소 밖에 보관)
- 라이선스 확인 메모
- Slack 내부 테스트 채널 `#ai-learning-challenge` (참조 구현은 개발자 샌드박스의 비공개 채널)

## 사전 조건

- [준비](preparation.md)
- Developer Edition 관리자

## 안전 경계

- 기존 커스텀 객체·Flow·Agent는 이름 확인 이상으로 열지 않는다
- Data Storage 5MB 한도를 확인하고 시드는 작게 유지한다
- 비밀값은 Git에 넣지 않는다

## 따라 하기

1. `sf org login web --alias gtm-dev` 로 직접 로그인
2. `sf org list limits -o gtm-dev` 로 저장 공간 확인
3. `sf data query -o gtm-dev -q "SELECT DeveloperName, TotalLicenses FROM PermissionSetLicense"` 로 Agentforce 라이선스 확인

## Claude 실행 프롬프트

```prompt
저장소의 CLAUDE.md와 docs/PRD.md, docs/ACCEPTANCE.md를 먼저 읽어. 합성 데이터만 쓰고, Aurora 등 기존 앱·데이터는 읽거나 바꾸지 마. 외부 발송·유료 구독·공개 배포는 하지 말고, 쓰기 작업은 대상과 건수를 먼저 보여준 뒤 승인받아.

작업: gtm-dev 조직의 edition, Agentforce/Prompt Builder 라이선스, 저장 공간, GTM_ 이름 충돌 여부를 읽기 전용으로 점검해. 제외: 레코드 내용 조회, 설정 변경. 완료 증거: 항목별 확인 명령과 결과 요약(사용자명·URL 제외).
```

## 계획 검토 지점

- 모든 명령이 읽기 전용인가
- 출력에 사용자명·로그인 URL이 남지 않는가

## 검증

라이선스 조회에 Einstein/Agentforce 계열 항목이 있고, `EinsteinGpt` 설정이 켜져 있어야 4차시로 갈 수 있다.

### 성공하면 이렇게 보인다

3번 명령의 결과 표에 Agentforce와 Einstein 이름의 줄이 있다. 참조 조직의 일부:

```text
AgentforceServiceAgentBuilderPsl    10000
EinsteinGPTPromptTemplatesPsl       5000
EinsteinGPTCopilotPsl               5
```

## 기대 결과와 증거

[실행 증거](../../docs/IMPLEMENTATION-STATUS.md)의 조직 점검 결과. 관련 인수 기준: A10, A14.

## 문제 해결/복구

Agentforce 라이선스가 없으면 Agentforce 포함 Developer Edition을 새로 만든다. 기존 조직에 억지로 구성하지 않는다. CLI 인증이 만료되면 다시 `sf org login web`.

## 완료 체크리스트

- [x] 조직 edition·라이선스 확인
- [x] 기존 앱 격리(GTM_ 접두어)
- [x] 비밀값 Git 미포함
- [x] 테스트 Slack 채널 (개발자 샌드박스)
