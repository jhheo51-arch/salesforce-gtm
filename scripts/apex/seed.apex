// 합성 데이터 기준 시드. 여러 번 실행해도 중복을 만들지 않는다.
List<Campaign> campaigns = [SELECT Id FROM Campaign WHERE Name = 'GTM Synthetic Webinar 2027-01'];
Campaign campaign = campaigns.isEmpty()
    ? new Campaign(Name = 'GTM Synthetic Webinar 2027-01', Type = 'Webinar', IsActive = true, StartDate = Date.newInstance(2027, 1, 20))
    : campaigns[0];
if (campaign.Id == null) insert campaign;

String evidence = '[E1] 승인 단계와 담당자를 화면에서 설정할 수 있다 (합성 제품 시트 v1)\n' +
    '[E2] 요청별 승인 이력을 조회할 수 있다 (합성 제품 시트 v1)\n' +
    '[E3] SSO와 REST API 연동 가능 범위는 사전 기술 검토에서 확인한다 (합성 도입 안내 v1)';
if ([SELECT COUNT() FROM GTM_Marketing_Brief__c WHERE CTA__c = '사전 질문 남기기'] == 0) {
    insert new GTM_Marketing_Brief__c(Campaign__c = campaign.Id, Status__c = 'Ready', Evidence_Approved__c = true,
        Objective__c = '업무 승인 자동화 웨비나 참석 안내', Audience__c = '중견기업 운영·IT 리더',
        Customer_Problem__c = '부서 간 승인이 메일로 흩어져 진행 상황을 알기 어렵다', Approved_Evidence__c = evidence,
        CTA__c = '사전 질문 남기기', Event_Date__c = Date.newInstance(2027, 1, 20),
        Constraints__c = '성과 수치·가격·고객 사례 언급 금지. 합성 데모임을 밝힐 것.');
}

List<GTM_Learning_Mission__c> missions = new List<GTM_Learning_Mission__c>();
List<String> titles = new List<String>{ '안전한 AI 사용과 데이터 경계', '승인 근거로 마케팅 초안 만들기', '반복 업무 Salesforce Flow 자동화', '결과 공유와 개선' };
List<String> outputs = new List<String>{ '허용/금지 입력 체크리스트', '합성 이벤트 브리프와 주장-근거 표', '자동화 흐름도 1개', '전후 절차 비교와 다음 실험 제안' };
List<String> questions = new List<String>{ '어떤 정보를 빼야 안전한가?', '확인이 필요한 주장은 무엇인가?', '어떤 예외는 사람이 판단해야 하나?', '재사용할 팁과 남은 위험은 무엇인가?' };
for (Integer i = 0; i < 4; i++) {
    missions.add(new GTM_Learning_Mission__c(Mission_Key__c = 'GTM-W' + (i + 1), Week__c = i + 1,
        Instructions__c = titles[i] + ' — 산출물: ' + outputs[i] + ' (합성 예제만, 참여 자발적, 인사평가 미사용)',
        Peer_Question__c = questions[i], Due_Date__c = Date.newInstance(2027, 1, 8).addDays(7 * i)));
}
upsert missions Mission_Key__c;

// PreSales: 합성 Account → Opportunity → Discovery → Requirement
List<Account> accounts = [SELECT Id FROM Account WHERE Name = 'GTM Synthetic Flow Co'];
Account account = accounts.isEmpty() ? new Account(Name = 'GTM Synthetic Flow Co') : accounts[0];
if (account.Id == null) insert account;
List<Opportunity> opps = [SELECT Id FROM Opportunity WHERE AccountId = :account.Id];
Opportunity opp = opps.isEmpty()
    ? new Opportunity(AccountId = account.Id, Name = 'GTM Synthetic approval automation PoC', StageName = 'Qualification', CloseDate = Date.newInstance(2027, 3, 31), CampaignId = campaign.Id)
    : opps[0];
if (opp.Id == null) insert opp;
if ([SELECT COUNT() FROM GTM_Discovery__c WHERE Account__c = :account.Id] == 0) {
    GTM_Discovery__c d = new GTM_Discovery__c(Account__c = account.Id, Opportunity__c = opp.Id, Campaign__c = campaign.Id, Status__c = 'Validated',
        Current_State__c = '부서별 메일·스프레드시트로 승인 진행(합성 가설)', Problem__c = '진행 상황과 이력을 한 곳에서 볼 수 없음',
        Goal__c = '승인 단계·담당자·이력을 추적', Users__c = '운영 담당자, 승인자, IT 관리자', Data_Systems__c = '요청 데이터, 기존 ERP(연동 범위 미정)',
        Integration__c = 'REST API, 요청 ID 기반 중복 방지', Security__c = 'SSO, 역할별 접근, 감사 이력', Constraints__c = '실데이터 사용 불가, 8주 이내 PoC 가정',
        Success_Criteria__c = '합성 요청 1건을 접수부터 승인 이력까지 재현');
    insert d;
    List<GTM_Requirement__c> reqs = new List<GTM_Requirement__c>();
    for (List<String> r : new List<List<String>>{
        new List<String>{ 'P0', '같은 이벤트 요청이 중복 레코드를 만들지 않는다', '같은 요청 ID 2회 처리 후 중복 0', 'External ID + Flow/Apex', 'Custom', 'G06 재전송 시연', 'GTM_RegistrationService', 'GTM_RegistrationServiceTest.g06', '동시 요청 순서', 'Verified' },
        new List<String>{ 'P0', '동의 거부·미확인 건은 후속을 만들지 않는다', '거부/null 입력에서 Task 0', 'Flow 분기 + 검토 사유', 'Custom', 'G02·G03 시연', 'GTM_RegistrationService', 'GTM_RegistrationServiceTest.g02,g03', '동의 모델 확정 필요', 'Verified' },
        new List<String>{ 'P1', '담당자 교체 후에도 상담 맥락을 확인한다', 'Discovery에서 캠페인·요구·제약 조회', 'Discovery/Requirement 객체', 'Configuration', 'Discovery 화면 설명', 'GTM_Discovery__c', 'GTM_MetricsAccessTest(접근), 시드 재조회', '보존·접근 합의', 'Verified' },
        new List<String>{ 'P1', '승인 근거 기반 초안을 사람이 검토한다', 'Draft 저장, 승인 전 발송 0', 'Agentforce + Prompt Template', 'Configuration', '초안 생성 시연', 'GTM_DraftService', 'GTM_DraftServiceTest + 실제 생성 재조회', '문안 품질 사람 평가 필요', 'Designed' },
        new List<String>{ 'P1', 'SSO로 로그인한다', 'IdP 연동 테스트 로그인', 'Salesforce SSO 설정', 'Configuration', '설명만', 'docs/PRESALES-DEMO.md', null, '고객 IdP 미정', 'Blocked' } }) {
        reqs.add(new GTM_Requirement__c(Discovery__c = d.Id, Priority__c = r[0], Requirement__c = r[1], Acceptance_Criteria__c = r[2],
            Salesforce_Feature__c = r[3], Fit_Gap__c = r[4], Demo_Scenario__c = r[5], Design_Link__c = r[6], Test_Evidence__c = r[7], Risk__c = r[8], Status__c = r[9]));
    }
    insert reqs;
}
System.debug('SEED campaign=' + campaign.Id);
