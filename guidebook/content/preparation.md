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

## 명령

```powershell
sf org login web --alias gtm-dev
```

브라우저의 로그인은 본인이 직접 한다. 비밀번호·토큰·로그인 URL은 파일이나 채팅에 붙이지 않는다.

```powershell
npm test
```

```powershell
node guidebook/serve.mjs
```

## 공식 문서 (확인일 2026-12-28, 링크 내용은 바뀔 수 있음)

- [Agentforce 포함 Developer Edition](https://help.salesforce.com/s/articleView?id=xcloud.overview_developer_edition_agentforce_datacloud.htm&language=en_US&type=5)
- [Agent를 Slack에 연결](https://help.salesforce.com/s/articleView?id=ai.agent_deploy_emp_slack.htm&language=en_US&type=5)
- [Flow의 Slack core actions](https://help.salesforce.com/s/articleView?id=platform.flow_ref_elements_actions_slack.htm&language=en_US&type=5)
- [Slack Workflow Builder 플랜](https://slack.com/help/articles/17542172840595-Build-a-Workflow--Create-a-workflow-in-Slack/)
