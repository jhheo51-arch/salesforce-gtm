# Claude implementation brief

## Goal

Build the portfolio PoC defined in `docs/PRD.md`. Final acceptance requires a real Salesforce CRM/Flow path, an actually executed Agentforce marketing workflow, a real Salesforce↔Slack connection, Slack Workflow Builder automation, and an Agentforce Employee Agent callable from Slack. Documents, screenshots of setup pages, or mocks do not satisfy runtime acceptance.

## Read first

1. `README.md`
2. `docs/PRD.md`
3. `docs/ACCEPTANCE.md`
4. `docs/AGENTFORCE-SLACK-IMPLEMENTATION.md`
5. `docs/IMPLEMENTATION-STATUS.md`
6. `docs/GUIDEBOOK-SPEC.md`

## Execution order

1. Inspect the current Salesforce org without reading or changing Aurora Owners 360 or other unrelated customer data.
2. Check Agentforce entitlement, Slack Guided Setup, Data Cloud needs, Slack plan, workspace admin permissions, and Flow Slack actions. If the current Developer Edition lacks Agentforce, use a dedicated Agentforce-enabled Developer Edition or record the concrete provisioning prerequisite; do not describe the feature as implemented.
3. Build the synthetic CRM model and Flow/Apex registration→consent/duplicate validation→Campaign Member/Lead→routing/Task path.
4. Build the Discovery/Requirement and marketing brief/asset review records.
5. Configure Prompt Builder grounding and the Agentforce Marketing Enablement Agent. Execute real synthetic prompt cases, save drafts, and verify human approval and safe failure.
6. Connect the authorized Slack workspace to the Salesforce org. Configure Flow Slack actions and Slack Workflow Builder for the four-week challenge; connect the Employee Agent to Slack where entitlement permits.
7. Run acceptance IDs A01–A19, plus the 12 golden cases. Read back Salesforce records and Slack messages/workflow submissions to prove end-to-end behavior.
8. Update status docs with exact completed/blocked scope, test output, setup requirements, and reproducible demo steps.
9. Build the Korean workshop-style guidebook site in `guidebook/` following `docs/GUIDEBOOK-SPEC.md`. Keep every exercise linked to PRD/acceptance IDs, include safe copy-ready Claude prompts and readback criteria, and test the site build/navigation. Do not copy the reference workshop's prose, prompts, screenshots, or design assets.

## Safety and evidence

- Synthetic records and approved public product facts only. Never use real customer, applicant, colleague, contract, or private company data in the demo or AI prompts.
- Do not store org URLs containing auth/session material, passwords, access tokens, refresh tokens, private key material, local Salesforce auth state, or private Slack URLs/tokens in Git.
- Keep agent actions narrowly scoped. Agentforce does not decide consent, lead qualification, ownership, pricing, approval, or external send.
- Do not send external customer emails or public Slack messages. Use an internal test channel; identify the exact channel and message in the implementation report.
- Never buy a plan/add-on or change production settings. If a paid entitlement is missing, state the blocker and continue all independent local work.
- Use feature branches and reviewed PRs after the initial repository commit. Do not claim org/runtime integration based on static tests.
- Run `npm run test:contract` after changes to the project contract. New executable Salesforce behavior requires targeted tests before implementation and actual runtime evidence after deployment.
