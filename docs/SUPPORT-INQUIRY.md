# Slack의 Employee Agent `Access restricted` 지원 문의문

> 2026-12-28 이후 확인: 제한이 사라져 Slack에서 호출에 성공했다. 원인은 확인되지 않았고 이 문의문은 보내지 않았다. 다시 발생할 때 사용한다.

2026-12-28에 확인한 내용이다. 저장소에는 org·계정 식별자를 넣지 않았다. **보낼 때** `<...>` 자리만 채우고, 비밀번호·토큰·세션이 담긴 URL은 넣지 않는다.

- 보낼 곳: Salesforce(Agentforce 접근 판단 담당)를 먼저, 답이 없으면 Slack. Developer Edition은 케이스 접수가 안 될 수 있으므로 그때는 Trailblazer Community(Agentforce 그룹)에 같은 글을 올린다. 커뮤니티 글에는 식별자를 넣지 않는다.
- 첨부: Slack Agent 프로필의 `Access restricted` 화면, Slack 조직 관리의 사용자 `Authenticated` 화면, 연결된 org 목록의 `Installed Agents 0` 화면. 이메일·URL은 가린다.

## 문의문 (영문)

**Subject:** Agentforce Employee agent shows "Access restricted" in Slack although the user has agent access and is Authenticated

**Environment**

- Salesforce: Developer Edition, Org ID `<ORG_ID>`, username `<USERNAME>`
- Slack: developer sandbox (Enterprise), org `<SLACK_ORG_NAME>`
- Agent: "GTM Employee Assistant" (Agentforce Employee agent, new Agentforce Builder), version 3 Active, with the Slack connection

**Problem**

The agent profile in Slack shows "Access restricted – You don't have permission to use this app. Contact your workspace admin for access." The agent does not appear when adding agents and apps to a channel, so no message could be sent to it. The same agent works in the Salesforce preview for the same Salesforce user.

**Expected:** the user with agent access in Salesforce can message the agent in Slack.

**Verified**

1. A permission set with Agent Access enabled for this agent is assigned to the user.
2. The user has the "Agentforce (Default)" permission set license.
3. Agent version 3 (with `connection slack`) is Active.
4. The Salesforce org shows Connected in Slack. Automatic user mapping is on (email to email).
5. In Slack organization settings, the agent was reviewed, allowed ("Act as an AI Agent in Slack", "Send messages and respond to @mentions") and added to the workspace.
6. Slack agent Member Permissions shows "Managed in Salesforce".

**Tried, in this order (the profile still showed "Access restricted" after each)**

1. The Slack user was "Authentication failed" (three Salesforce users share the same email). After a manual sign-in from Slack Preferences it shows "Authenticated".
2. Removed and re-assigned the permission set; rechecked for about 12 minutes.
3. Installed the "Slack" connected app from Connected Apps OAuth Usage (All users may self-authorize); rechecked immediately and after about 8 minutes.
4. Signed out and signed in to Salesforce from Slack again.

**Observation:** Slack > Salesforce organizations shows "Installed Agents: 0" for the connected org, although the agent is installed in the workspace.

**Questions**

1. Which Salesforce-side check does Slack use to show "Access restricted" for an Employee agent, and can you see why it fails for this user?
2. Is "Installed Agents: 0" expected here? If not, how can the agent be linked to the connected org again?
3. Do other Salesforce users sharing the same email affect agent access after manual authentication?
4. Is Agentforce Employee agent access in Slack supported for a Developer Edition org with a Slack developer sandbox?
