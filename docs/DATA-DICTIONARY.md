# 데이터 사전과 접근 매트릭스

`scripts/gen-metadata.mjs`에서 생성한다. 직접 고치지 않는다.

- 출처: 모든 레코드는 이 저장소의 합성 생성(`data/synthetic/`). 실존 인물·회사와 무관하며 이메일은 `example.test`만 사용한다.
- 라이선스: 저장소에서 직접 작성한 합성 데이터. 외부 데이터셋을 가져오지 않았다.
- 갱신일: 2026-12-28.

## 접근 매트릭스 (C 생성, R 읽기, E 수정, D 삭제)

| 권한 세트 | Marketing_Brief | AI_Review | Integration_Run | Discovery | Requirement | Learning_Mission | Learning_Submission | Lead | Opportunity | Campaign |
|---|---|---|---|---|---|---|---|---|---|---|
| GTM Marketing Ops (`GTM_Marketing`) | CRE | CRE | CRE | R | R | R | CRE | CRE | R | CRE |
| GTM Sales PreSales (`GTM_PreSales`) | R | R | – | CRE | CRE | R | CRE | CRE | CRE | R |
| GTM Admin (`GTM_Admin`) | CRED | CRED | CRED | CRED | CRED | CRED | CRED | CRED | CRED | CRED |
| GTM Learner (`GTM_Learner`) | – | – | – | – | – | R | CRE | – | – | – |

Lead·Campaign·Opportunity 권한은 `*_CRM` 권한 세트에 분리했다(Salesforce 라이선스 사용자 전용).

## 필드

| 객체 | API 이름 | 의미 | 타입 |
|---|---|---|---|
| `GTM_Marketing_Brief__c` | `Objective__c` | 목적 | LongTextArea |
| `GTM_Marketing_Brief__c` | `Audience__c` | 대상 역할·세그먼트 | Text |
| `GTM_Marketing_Brief__c` | `Customer_Problem__c` | 고객 문제 | LongTextArea |
| `GTM_Marketing_Brief__c` | `Approved_Evidence__c` | 승인된 제품 근거와 출처 | LongTextArea |
| `GTM_Marketing_Brief__c` | `Evidence_Approved__c` | 근거 승인됨 | Checkbox |
| `GTM_Marketing_Brief__c` | `CTA__c` | CTA | Text |
| `GTM_Marketing_Brief__c` | `Event_Date__c` | 행사일 | Date |
| `GTM_Marketing_Brief__c` | `Constraints__c` | 금지 표현·필수 고지 | LongTextArea |
| `GTM_Marketing_Brief__c` | `Status__c` | 상태 | Picklist |
| `GTM_Marketing_Brief__c` | `Campaign__c` | 캠페인 | Lookup → Campaign |
| `GTM_AI_Review__c` | `Brief__c` | 브리프 | Lookup → GTM_Marketing_Brief__c |
| `GTM_AI_Review__c` | `Use_Case__c` | Use case | Text |
| `GTM_AI_Review__c` | `Prompt_Version__c` | 프롬프트 버전 | Text |
| `GTM_AI_Review__c` | `Draft_Content__c` | 초안 | LongTextArea |
| `GTM_AI_Review__c` | `Final_Content__c` | 검토 확정본 | LongTextArea |
| `GTM_AI_Review__c` | `Evidence_Snapshot__c` | 근거 스냅샷 | LongTextArea |
| `GTM_AI_Review__c` | `Status__c` | 상태 | Picklist |
| `GTM_AI_Review__c` | `Safety_Flags__c` | 안전 점검 표시 | Text |
| `GTM_AI_Review__c` | `Generator__c` | 생성 방식 | Text |
| `GTM_AI_Review__c` | `Reviewer__c` | 검토자 | Lookup → User |
| `GTM_AI_Review__c` | `Reviewed_At__c` | 검토 시각 | DateTime |
| `GTM_AI_Review__c` | `Review_Reason__c` | 검토 의견 | Text |
| `GTM_AI_Review__c` | `Eval_Case_Id__c` | 평가 사례 ID | Text |
| `GTM_Integration_Run__c` | `Request_Id__c` | 외부 요청 ID | Text |
| `GTM_Integration_Run__c` | `Source__c` | 출처 | Text |
| `GTM_Integration_Run__c` | `Status__c` | 상태 | Picklist |
| `GTM_Integration_Run__c` | `Attempts__c` | 시도 횟수 | Number |
| `GTM_Integration_Run__c` | `Duplicate_Count__c` | 재전송 횟수 | Number |
| `GTM_Integration_Run__c` | `Reason_Code__c` | 사유 코드 | Text |
| `GTM_Integration_Run__c` | `Reason__c` | 사유 | Text |
| `GTM_Integration_Run__c` | `Last_Stage__c` | 마지막 단계 | Text |
| `GTM_Integration_Run__c` | `First_Name__c` | 이름(합성) | Text |
| `GTM_Integration_Run__c` | `Last_Name__c` | 성(합성) | Text |
| `GTM_Integration_Run__c` | `Company__c` | 회사(합성) | Text |
| `GTM_Integration_Run__c` | `Email__c` | 이메일(합성) | Text |
| `GTM_Integration_Run__c` | `Consent__c` | 동의 입력값 | Text |
| `GTM_Integration_Run__c` | `Consent_At__c` | 동의 시각 | DateTime |
| `GTM_Integration_Run__c` | `Region__c` | 지역 | Text |
| `GTM_Integration_Run__c` | `Interest__c` | 관심사 | Text |
| `GTM_Integration_Run__c` | `Event_Status__c` | 행사 상태 | Text |
| `GTM_Integration_Run__c` | `Campaign__c` | 캠페인 | Lookup → Campaign |
| `GTM_Integration_Run__c` | `Lead__c` | 리드 | Lookup → Lead |
| `GTM_Integration_Run__c` | `Contact__c` | 연락처 | Lookup → Contact |
| `GTM_Integration_Run__c` | `Task_Ref__c` | 후속 Task ID | Text |
| `GTM_Discovery__c` | `Opportunity__c` | Opportunity | Lookup → Opportunity |
| `GTM_Discovery__c` | `Account__c` | Account | Lookup → Account |
| `GTM_Discovery__c` | `Campaign__c` | 유입 캠페인 | Lookup → Campaign |
| `GTM_Discovery__c` | `Lead__c` | 유입 리드 | Lookup → Lead |
| `GTM_Discovery__c` | `Current_State__c` | 현행 | LongTextArea |
| `GTM_Discovery__c` | `Problem__c` | 문제 | LongTextArea |
| `GTM_Discovery__c` | `Goal__c` | 기대 결과 | LongTextArea |
| `GTM_Discovery__c` | `Users__c` | 사용자 | LongTextArea |
| `GTM_Discovery__c` | `Data_Systems__c` | 데이터·시스템 | LongTextArea |
| `GTM_Discovery__c` | `Integration__c` | 통합 | LongTextArea |
| `GTM_Discovery__c` | `Security__c` | 보안 | LongTextArea |
| `GTM_Discovery__c` | `Constraints__c` | 제약 | LongTextArea |
| `GTM_Discovery__c` | `Success_Criteria__c` | 성공 기준 | LongTextArea |
| `GTM_Discovery__c` | `Status__c` | 상태 | Picklist |
| `GTM_Requirement__c` | `Discovery__c` | Discovery | Lookup → GTM_Discovery__c |
| `GTM_Requirement__c` | `Priority__c` | 우선순위 | Picklist |
| `GTM_Requirement__c` | `Requirement__c` | 요구사항 | LongTextArea |
| `GTM_Requirement__c` | `Acceptance_Criteria__c` | 수용 기준 | LongTextArea |
| `GTM_Requirement__c` | `Salesforce_Feature__c` | Salesforce 기능 | Text |
| `GTM_Requirement__c` | `Fit_Gap__c` | Fit/Gap | Picklist |
| `GTM_Requirement__c` | `Demo_Scenario__c` | 데모 시나리오 | LongTextArea |
| `GTM_Requirement__c` | `Design_Link__c` | 설계 링크 | Text |
| `GTM_Requirement__c` | `Test_Evidence__c` | 테스트 증거 | Text |
| `GTM_Requirement__c` | `Risk__c` | 위험 | LongTextArea |
| `GTM_Requirement__c` | `Status__c` | 상태 | Picklist |
| `GTM_Learning_Mission__c` | `Mission_Key__c` | 미션 키 | Text |
| `GTM_Learning_Mission__c` | `Week__c` | 주차 | Number |
| `GTM_Learning_Mission__c` | `Instructions__c` | 미션 안내 | LongTextArea |
| `GTM_Learning_Mission__c` | `Peer_Question__c` | 동료 공유 질문 | Text |
| `GTM_Learning_Mission__c` | `Due_Date__c` | 마감일 | Date |
| `GTM_Learning_Submission__c` | `Mission__c` | 미션 | Lookup → GTM_Learning_Mission__c |
| `GTM_Learning_Submission__c` | `Participant__c` | 참여자 | Lookup → User |
| `GTM_Learning_Submission__c` | `Request_Key__c` | 중복 방지 키 | Text |
| `GTM_Learning_Submission__c` | `Type__c` | 유형 | Picklist |
| `GTM_Learning_Submission__c` | `Status__c` | 상태 | Picklist |
| `GTM_Learning_Submission__c` | `Content__c` | 내용(합성) | LongTextArea |
| `GTM_Learning_Submission__c` | `Peer_Feedback__c` | 동료 피드백 | LongTextArea |
| `GTM_Learning_Submission__c` | `Channel__c` | 제출 경로 | Picklist |
| `Lead` | `GTM_Consent_Status__c` | GTM 동의 상태 | Picklist |
| `Lead` | `GTM_Consent_At__c` | GTM 동의 시각 | DateTime |
| `Lead` | `GTM_Consent_Source__c` | GTM 동의 출처 | Text |
| `Lead` | `GTM_Region__c` | GTM 지역 | Text |
| `Lead` | `GTM_Interest__c` | GTM 관심사 | Text |
| `Lead` | `GTM_Route__c` | GTM 라우팅 | Text |
| `Lead` | `GTM_Route_Reason__c` | GTM 라우팅 사유 | Text |
| `Lead` | `GTM_Synthetic__c` | GTM 합성 데이터 | Checkbox |
