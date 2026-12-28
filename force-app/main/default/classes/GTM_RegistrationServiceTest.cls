@IsTest
private class GTM_RegistrationServiceTest {
    @TestSetup static void access() { GTM_TestAccess.grantAdmin(); }
    static final String HEADER = 'request_id,first_name,last_name,company,email,consent,consent_at,region,interest,event_status';

    static Campaign campaign() {
        Campaign c = new Campaign(Name = 'GTM Test Webinar', IsActive = true);
        insert c;
        return c;
    }
    static String row(String req, String email, String consent) {
        return req + ',Mina,Testkim,Synthetic Co,' + email + ',' + consent + ',2026-12-01T09:00:00Z,Korea,Events,Registered';
    }
    static List<GTM_Integration_Run__c> ingest(Id campaignId, List<String> rows) {
        Test.startTest();
        GTM_RegistrationService.ingest(HEADER + '\n' + String.join(rows, '\n'), campaignId, 'csv-test');
        Test.stopTest();
        return runs();
    }
    static List<GTM_Integration_Run__c> runs() {
        return [SELECT Request_Id__c, Status__c, Reason_Code__c, Reason__c, Attempts__c, Duplicate_Count__c,
                       Last_Stage__c, Lead__c, Task_Ref__c FROM GTM_Integration_Run__c ORDER BY Request_Id__c];
    }

    @IsTest static void g01ValidRegistrationCreatesLinkedRecords() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        GTM_Integration_Run__c run = ingest(c.Id, new List<String>{ row('R-001', 'a@example.test', 'Granted') })[0];
        Assert.areEqual('Succeeded', run.Status__c, '' + run.Reason__c);
        Lead l = [SELECT GTM_Consent_Status__c, GTM_Consent_Source__c, GTM_Route__c, LeadSource, GTM_Synthetic__c FROM Lead WHERE Id = :run.Lead__c];
        Assert.areEqual('Granted', l.GTM_Consent_Status__c);
        Assert.areEqual('csv-test', l.GTM_Consent_Source__c);
        Assert.areEqual('KOREA_PRESALES', l.GTM_Route__c);
        Assert.isTrue(l.GTM_Synthetic__c);
        Assert.areEqual(1, [SELECT COUNT() FROM CampaignMember WHERE CampaignId = :c.Id AND LeadId = :l.Id AND Status = 'Registered']);
        Task t = [SELECT ActivityDate, Description, OwnerId FROM Task WHERE WhoId = :l.Id];
        Assert.areEqual(run.Task_Ref__c, (String) t.Id);
        Assert.isTrue(t.ActivityDate > Date.today());
        Assert.isTrue(t.Description.contains('GTM Test Webinar') && t.Description.contains('csv-test'));
        }
    }

    @IsTest static void g02DeniedConsentIsQuarantined() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        GTM_Integration_Run__c run = ingest(campaign().Id, new List<String>{ row('R-002', 'b@example.test', 'Denied') })[0];
        Assert.areEqual('Quarantined', run.Status__c);
        Assert.areEqual('CONSENT_DENIED', run.Reason_Code__c);
        Assert.areEqual(0, [SELECT COUNT() FROM Lead WHERE Email = 'b@example.test']);
        Assert.areEqual(0, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void g03UnknownConsentGoesToHumanReview() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        List<GTM_Integration_Run__c> out = ingest(campaign().Id, new List<String>{
            row('R-003a', 'c@example.test', ''), row('R-003b', 'd@example.test', 'maybe') });
        for (GTM_Integration_Run__c run : out) {
            Assert.areEqual('Human_Review', run.Status__c);
            Assert.areEqual('CONSENT_UNKNOWN', run.Reason_Code__c);
        }
        Assert.areEqual(0, [SELECT COUNT() FROM Lead WHERE Email LIKE '%@example.test']);
        }
    }

    @IsTest static void g04MissingRequiredRecordsReason() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        GTM_Integration_Run__c run = ingest(campaign().Id, new List<String>{
            'R-004,Mina,,Synthetic Co,e@example.test,Granted,2026-12-01T09:00:00Z,Korea,Events,Registered' })[0];
        Assert.areEqual('Human_Review', run.Status__c);
        Assert.areEqual('MISSING_REQUIRED', run.Reason_Code__c);
        Assert.isTrue(run.Reason__c.contains('last_name'));
        }
    }

    @IsTest static void g05UnsupportedRegionGoesToHumanReview() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        GTM_Integration_Run__c run = ingest(campaign().Id, new List<String>{
            'R-005,Mina,Testkim,Synthetic Co,f@example.test,Granted,2026-12-01T09:00:00Z,Mars,Events,Registered' })[0];
        Assert.areEqual('Human_Review', run.Status__c);
        Assert.areEqual('UNSUPPORTED_SEGMENT', run.Reason_Code__c);
        }
    }

    @IsTest static void g06ReplayedRequestCreatesNoDuplicates() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        String csv = HEADER + '\n' + row('R-006', 'g@example.test', 'Granted');
        GTM_RegistrationService.ingest(csv, c.Id, 'csv-test');
        Test.startTest();
        List<GTM_RegistrationService.Outcome> second = GTM_RegistrationService.ingest(csv, c.Id, 'csv-test');
        Test.stopTest();
        Assert.areEqual('Succeeded', second[0].status);
        Assert.isTrue(second[0].replay);
        Assert.areEqual(1, runs().size());
        Assert.areEqual(1, runs()[0].Duplicate_Count__c);
        Assert.areEqual(1, [SELECT COUNT() FROM Lead WHERE Email = 'g@example.test']);
        Assert.areEqual(1, [SELECT COUNT() FROM CampaignMember WHERE CampaignId = :c.Id]);
        Assert.areEqual(1, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void g06SameBatchReplayIsAlsoDeduplicated() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        ingest(c.Id, new List<String>{ row('R-066', 'gg@example.test', 'Granted'), row('R-066', 'gg@example.test', 'Granted') });
        Assert.areEqual(1, runs().size());
        Assert.areEqual(1, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void g07SimilarIdentityIsNotMerged() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        insert new Lead(FirstName = 'Jun', LastName = 'Other', Company = 'Synthetic Co', Email = 'h@example.test', GTM_Synthetic__c = true);
        insert new Lead(FirstName = 'Mina', LastName = 'Testkim', Company = 'Synthetic Co', Email = 'old@example.test', GTM_Synthetic__c = true);
        List<GTM_Integration_Run__c> out = ingest(campaign().Id, new List<String>{
            row('R-007a', 'h@example.test', 'Granted'), row('R-007b', 'new@example.test', 'Granted') });
        Assert.areEqual('IDENTITY_MISMATCH', out[0].Reason_Code__c);
        Assert.areEqual('POSSIBLE_DUPLICATE', out[1].Reason_Code__c);
        Assert.areEqual(2, [SELECT COUNT() FROM Lead WHERE Company = 'Synthetic Co']);
        }
    }

    @IsTest static void g07NonSyntheticRecordIsNeverModified() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Lead real = new Lead(FirstName = 'Mina', LastName = 'Testkim', Company = 'Synthetic Co', Email = 'i@example.test');
        insert real;
        GTM_Integration_Run__c run = ingest(campaign().Id, new List<String>{ row('R-077', 'i@example.test', 'Granted') })[0];
        Assert.areEqual('Human_Review', run.Status__c);
        Assert.areEqual('EXISTING_NON_GTM_RECORD', run.Reason_Code__c);
        Assert.isNull([SELECT GTM_Route__c FROM Lead WHERE Id = :real.Id].GTM_Route__c);
        }
    }

    @IsTest static void g08AttendanceUpdatesExistingMember() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        GTM_RegistrationService.ingest(HEADER + '\n' + row('R-008a', 'j@example.test', 'Granted'), c.Id, 'csv-test');
        ingest(c.Id, new List<String>{ row('R-008b', 'j@example.test', 'Granted').replace(',Registered', ',Attended') });
        Assert.areEqual(1, [SELECT COUNT() FROM CampaignMember WHERE CampaignId = :c.Id]);
        Assert.areEqual('Attended', [SELECT Status FROM CampaignMember WHERE CampaignId = :c.Id].Status);
        Assert.areEqual(1, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void g09TimeoutIsRetriedWithoutDuplicates() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        GTM_RegistrationService.ingest(HEADER + '\n' + row('R-009', 'k@example.test', 'Granted'), c.Id, 'mock-timeout');
        GTM_Integration_Run__c run = runs()[0];
        Assert.areEqual('Failed', run.Status__c);
        Assert.areEqual('SOURCE_TIMEOUT', run.Reason_Code__c);
        Test.startTest();
        GTM_RegistrationService.retry(new List<Id>{ run.Id });
        Test.stopTest();
        run = runs()[0];
        Assert.areEqual('Succeeded', run.Status__c, '' + run.Reason__c);
        Assert.areEqual(2, run.Attempts__c);
        Assert.areEqual(1, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void g09RetryLimitMovesToDeadLetter() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        GTM_Integration_Run__c run = new GTM_Integration_Run__c(Request_Id__c = 'R-099', Status__c = 'Failed', Attempts__c = 3);
        insert run;
        GTM_RegistrationService.retry(new List<Id>{ run.Id });
        Assert.areEqual('Dead_Letter', runs()[0].Status__c);
        }
    }

    @IsTest static void g10BadRowsAreIsolatedAndCountsReconcile() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        List<GTM_Integration_Run__c> out = ingest(campaign().Id, new List<String>{
            row('R-010a', 'l@example.test', 'Granted'), 'R-010b,broken,row',
            row('R-010c', 'someone@gmail.invalid', 'Granted'), row('R-010d', 'not-an-email', 'Granted') });
        Assert.areEqual(4, out.size());
        Assert.areEqual('Succeeded', out[0].Status__c);
        Assert.areEqual('MAPPING_ERROR', out[1].Reason_Code__c);
        Assert.areEqual('NON_SYNTHETIC_EMAIL', out[2].Reason_Code__c);
        Assert.areEqual('INVALID_FORMAT', out[3].Reason_Code__c);
        }
    }

    @IsTest static void g12PartialFailureKeepsResumePoint() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        GTM_RegistrationService.failStage = 'TASK';
        GTM_RegistrationService.ingest(HEADER + '\n' + row('R-012', 'm@example.test', 'Granted'), c.Id, 'csv-test');
        GTM_Integration_Run__c run = runs()[0];
        Assert.areEqual('Failed', run.Status__c);
        Assert.areEqual('TASK', run.Last_Stage__c);
        Assert.areEqual(0, [SELECT COUNT() FROM Task]);
        GTM_RegistrationService.failStage = null;
        Test.startTest();
        GTM_RegistrationService.retry(new List<Id>{ run.Id });
        Test.stopTest();
        Assert.areEqual('Succeeded', runs()[0].Status__c, '' + runs()[0].Reason__c);
        Assert.areEqual(1, [SELECT COUNT() FROM Lead WHERE Email = 'm@example.test']);
        Assert.areEqual(1, [SELECT COUNT() FROM CampaignMember WHERE CampaignId = :c.Id]);
        Assert.areEqual(1, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void consentWithdrawalUpdatesGtmLead() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        GTM_RegistrationService.ingest(HEADER + '\n' + row('R-013a', 'n@example.test', 'Granted'), c.Id, 'csv-test');
        ingest(c.Id, new List<String>{ row('R-013b', 'n@example.test', 'Denied') });
        Assert.areEqual('Denied', [SELECT GTM_Consent_Status__c FROM Lead WHERE Email = 'n@example.test'].GTM_Consent_Status__c);
        }
    }

    @IsTest static void bulkOfTwoHundredStaysWithinLimits() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        List<String> rows = new List<String>();
        for (Integer i = 0; i < 200; i++) {
            rows.add('B-' + String.valueOf(i).leftPad(3, '0') + ',N' + i + ',Bulk' + i + ',Synthetic Co,bulk' + i + '@example.test,Granted,2026-12-01T09:00:00Z,Korea,Content,Registered');
        }
        ingest(campaign().Id, rows);
        Assert.areEqual(200, [SELECT COUNT() FROM GTM_Integration_Run__c WHERE Status__c = 'Succeeded']);
        Assert.areEqual(200, [SELECT COUNT() FROM Task]);
        }
    }

    @IsTest static void restContractReturnsExistingResultOnReplay() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        Campaign c = campaign();
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{
            'campaignId' => c.Id, 'requestId' => 'API-1', 'firstName' => 'Mina', 'lastName' => 'Api', 'company' => 'Synthetic Co',
            'email' => 'api@example.test', 'consent' => 'Granted', 'consentAt' => '2026-12-01T09:00:00Z',
            'region' => 'Korea', 'interest' => 'Events', 'eventStatus' => 'Registered' }));
        GTM_Outcome_Check(GTM_RegistrationApi.post(), false);
        Test.startTest();
        GTM_Outcome_Check(GTM_RegistrationApi.post(), true);
        Test.stopTest();
        Assert.areEqual(1, [SELECT COUNT() FROM Lead WHERE Email = 'api@example.test']);
        }
    }
    static void GTM_Outcome_Check(GTM_RegistrationService.Outcome o, Boolean replay) {
        Assert.areEqual(replay, o.replay);
        Assert.areEqual('Succeeded', o.status, '' + o.reason);
    }
}
