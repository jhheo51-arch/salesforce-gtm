---
title: 준비
nav: 준비
order: 1
---
## 필요한 것

| 항목 | 조건 | 참조 구현에서 확인 |
|---|---|---|
| Node.js | 18 이상 (확인 버전 24) | 확인 |
| Salesforce CLI | `sf` 2.x (확인 2.162.7) | 확인 |
| Developer Edition | Agentforce·Einstein 생성형 AI 사용 가능 | 확인 |
| Slack | Workflow Builder가 되는 유료 플랜 또는 무료 개발자 샌드박스, 관리자 승인, 내부 테스트 채널 | 개발자 샌드박스에서 확인 |

처음이라면 [용어 설명](glossary.md)을 먼저 훑는다. 아래는 Windows의 PowerShell 기준이다. macOS는 같은 프로그램을 각 공식 설치 파일로 받는다.

## 1. 프로그램 설치

명령 하나씩 실행하고, 설치 동의를 묻는 창은 본인이 확인한다.

```powershell
winget install --id OpenJS.NodeJS.LTS -e
```

```powershell
winget install --id Git.Git -e
```

PowerShell을 닫았다가 다시 연 뒤 Salesforce CLI를 설치한다.

```powershell
npm install --global @salesforce/cli
```

다시 PowerShell을 새로 열고 세 버전을 확인한다.

```powershell
node --version
```

```powershell
git --version
```

```powershell
sf --version
```

참조 컴퓨터에서는 아래처럼 나왔다. 숫자는 더 높아도 된다.

```text
v24.16.0
git version 2.55.0.windows.5
@salesforce/cli/2.162.7 win32-x64 node-v24.16.0
```

`sf`를 실행할 때 "스크립트를 실행할 수 없습니다" 오류가 나면 npm 대신 [Salesforce CLI 공식 설치 파일](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_install_cli.htm)을 쓴다.

## 2. 계정 가입

가입, 약관 동의, 비밀번호 설정은 본인이 직접 한다. 화면은 바뀔 수 있다.

1. [developer.salesforce.com/signup](https://developer.salesforce.com/signup)에서 무료 Developer Edition을 신청한다. Agentforce가 포함된 판인지 확인한다
2. 받은 메일의 링크로 비밀번호를 설정하고 로그인한다. 로그인 아이디는 메일 주소와 다를 수 있으니 따로 적어 둔다
3. 5차시를 하려면 [Slack Developer Program](https://api.slack.com/developer-program)에 가입하고 개발자 샌드박스를 만든다. 결제 수단 등록을 요구할 수 있다. 조건은 가입 화면에서 확인하고, 원하지 않으면 5·6차시의 Slack 부분은 건너뛴다

## 따라 하는 방식

저장소에는 완성된 코드가 있다. clone해서 각 차시의 명령으로 배포하고 확인하면 된다. 차시의 Claude 프롬프트에 있는 "구현해"는 해당 코드를 비우고 직접 다시 만들어 볼 때의 지시문이다. 빈 조직에서 전 차시를 처음부터 실행한 검증은 아직 하지 않았다.

```powershell
git clone https://github.com/jhheo51-arch/salesforce-gtm.git
```

이후 모든 명령은 저장소 폴더 안에서 실행한다.

```powershell
cd salesforce-gtm
```

## Agentforce 켜기

Setup의 `Einstein 설정`에서 Einstein을 켜고 `Agentforce 에이전트`를 켠다. 참조 조직은 이미 켜져 있어 이 절차는 실행해 보지 않았다.

## 명령

```powershell
sf org login web --alias gtm-dev
```

브라우저의 로그인은 본인이 직접 한다. 비밀번호·토큰·로그인 URL은 파일이나 채팅에 붙이지 않는다.

```powershell
npm test
```

가이드북을 빌드하고 `http://127.0.0.1:4173`에서 연다.

```powershell
npm run guidebook:preview
```

## 공식 문서 (확인일 2026-12-28, 링크 내용은 바뀔 수 있음)

- [Agentforce 포함 Developer Edition](https://help.salesforce.com/s/articleView?id=xcloud.overview_developer_edition_agentforce_datacloud.htm&language=en_US&type=5)
- [Agent를 Slack에 연결](https://help.salesforce.com/s/articleView?id=ai.agent_deploy_emp_slack.htm&language=en_US&type=5)
- [Flow의 Slack core actions](https://help.salesforce.com/s/articleView?id=platform.flow_ref_elements_actions_slack.htm&language=en_US&type=5)
- [Slack Workflow Builder 플랜](https://slack.com/help/articles/17542172840595-Build-a-Workflow--Create-a-workflow-in-Slack/)
