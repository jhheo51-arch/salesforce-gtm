# KPI 정의

계산: `GTM_MetricsService.compute(from, to)` — 기간은 레코드 생성일 기준(양끝 포함). 대조: `node scripts/kpi.mjs -o <org>`. **모든 값은 합성 데이터이며 성과·ROI가 아니다.**

| key | 분자 | 분모 | 제외·주의 | 출처 | SOQL 대조 |
|---|---|---|---|---|---|
| consent_exception | 사유가 CONSENT_DENIED/UNKNOWN | 전체 Integration Run | 재전송은 새 run이 아님 | GTM_Integration_Run__c | 예 |
| intake_error | Failed, Dead_Letter, 동의 외 Quarantined | 전체 run | Human_Review는 오류 아님 | 같음 | 예 |
| replay | Duplicate_Count 합 | run 수 + 재전송 수 | 오류율과 분리 | 같음 | 예 |
| followup_avg_minutes | 접수→Task 생성 분 합 | Task가 있는 run | 영업시간 미반영 | run, Task | 아니오 |
| discovery_complete | Validated + 5개 필수 항목 + 요구사항 1건 이상 | 전체 Discovery | – | GTM_Discovery__c | 아니오 |
| requirement_trace | 설계 링크와 테스트 증거가 모두 있음 | P0/P1 Requirement | Blocked도 분모에 포함 | GTM_Requirement__c | 예 |
| ai_review_<상태> | 해당 상태 AI Review | 전체 AI Review | 평가셋 실행분 포함. prompt version별 분리는 SOQL로 | GTM_AI_Review__c | 아니오 |

시간 절감·전환 개선은 기준선이 없어 측정하지 않는다. 대시보드·Salesforce 보고서는 만들지 않았다.
