# 운영·배포 Runbook

## 배포 (순서 중요)

1. 검증만: `sf project deploy start -o <org> -x manifest/package.xml -l RunSpecifiedTests -t GTM_RegistrationServiceTest -t GTM_DraftServiceTest -t GTM_ReviewServiceTest -t GTM_MissionServiceTest -t GTM_MetricsAccessTest -t CampaignPilotRoutingTest -t GTM_HelpServiceTest --dry-run`
2. 통과하면 `--dry-run`을 빼고 배포
3. `sf agent publish authoring-bundle -o <org> --api-name GTM_Marketing_Agent`, `sf agent activate -o <org> --api-name GTM_Marketing_Agent` (`GTM_Employee_Assistant`도 같이)
4. `sf project deploy start -o <org> -d post-publish`
5. `sf org assign permset -o <org> -n GTM_Admin -n GTM_Admin_CRM -n GTM_Agent_Marketing`
6. `sf apex run -o <org> -f scripts/apex/seed.apex`

와일드카드 retrieve/deploy는 쓰지 않는다. 조직의 다른 앱이 섞인다. 참조 구현은 한 조직에 단계적으로 배포했으며, **빈 조직에서 위 순서 전체를 처음부터 실행한 적은 없다.**

## 시연 (약 10분)

1. `GTM Workspace` 앱 → Marketing Brief `MB-0000`의 근거와 승인 여부
2. Agent에 "브리프 번호는 MB-0000" → AI Review에 Draft 생성 확인
3. Flow `GTM Review Draft`로 사람이 Approve/Edit/Reject
4. `node scripts/run-golden.mjs -o <org>` → Integration Run의 상태·사유 (다시 실행하면 재전송 횟수만 늘어남)
5. 정상 Lead의 Campaign Member와 Task
6. Account `GTM Synthetic Flow Co`의 Discovery → Requirement
7. Employee Agent: 동의 거부 처리 질문, 가격·발송 요청 거절, 미션 제출
8. `node scripts/kpi.mjs -o <org>`와 제한 설명 (Slack 구간은 BLOCKED로 말한다)

## 오류 대응

| 상태 | 조치 |
|---|---|
| Failed | `Reason__c`, `Last_Stage__c` 확인 후 `GTM_RegistrationService.retry` (최대 3회) |
| Dead_Letter | 원인 수정 후 새 요청 ID로 재접수 |
| Human_Review | 담당자가 동의·중복을 확인. 자동 병합 금지 |
| AI_Unavailable | `docs/ENABLEMENT-PLAYBOOK.md`의 수동 템플릿 |

## 롤백 (실행·검증한 적 없음)

1. Agent 비활성화: `sf agent deactivate -o <org> --api-name GTM_Marketing_Agent` (두 Agent 모두), Setup에서 Agent 삭제
2. Flow 비활성화
3. 필요한 데이터 내보내기 (객체를 지우면 레코드가 함께 사라진다)
4. `sf project deploy start -o <org> --manifest manifest/rollback/package.xml --post-destructive-changes manifest/rollback/destructiveChanges.xml --dry-run` 으로 확인 후 `--dry-run` 제거

`CampaignPilotRouting`은 이전부터 있던 클래스라 목록에서 뺐다. 표준 객체의 기존 데이터는 건드리지 않는다. 시드가 만든 `GTM` 이름의 Campaign·Account·Opportunity·Lead·Task는 확인 후 개별 삭제한다.

## 운영 담당

| 역할 | 책임 |
|---|---|
| Marketing Ops | 브리프 근거 승인, 초안 검토, 보류 유입 |
| Salesforce 관리자 | 배포, 권한, Failed/Dead_Letter |
| PreSales | Discovery, Requirement, 데모 |

개선 요청은 저장소 issue에 합성 예시만 붙여 남긴다.
