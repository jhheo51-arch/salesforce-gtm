@IsTest
private class GTM_MetricsAccessTest {
    @TestSetup static void access() { GTM_TestAccess.grantAdmin(); }
    @IsTest static void metricsReportNumeratorAndDenominator() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        insert new List<GTM_Integration_Run__c>{
            new GTM_Integration_Run__c(Request_Id__c = 'X1', Status__c = 'Succeeded'),
            new GTM_Integration_Run__c(Request_Id__c = 'X2', Status__c = 'Quarantined', Reason_Code__c = 'CONSENT_DENIED'),
            new GTM_Integration_Run__c(Request_Id__c = 'X3', Status__c = 'Human_Review', Reason_Code__c = 'CONSENT_UNKNOWN'),
            new GTM_Integration_Run__c(Request_Id__c = 'X4', Status__c = 'Failed', Reason_Code__c = 'SOURCE_TIMEOUT', Duplicate_Count__c = 2) };
        GTM_Discovery__c d = new GTM_Discovery__c(Problem__c = 'p', Current_State__c = 'c', Goal__c = 'g', Constraints__c = 'x', Success_Criteria__c = 's', Status__c = 'Validated');
        insert d;
        insert new List<GTM_Requirement__c>{
            new GTM_Requirement__c(Discovery__c = d.Id, Priority__c = 'P1', Design_Link__c = 'a', Test_Evidence__c = 't'),
            new GTM_Requirement__c(Discovery__c = d.Id, Priority__c = 'P1', Design_Link__c = 'a') };
        Map<String, GTM_MetricsService.Metric> m = new Map<String, GTM_MetricsService.Metric>();
        for (GTM_MetricsService.Metric x : GTM_MetricsService.compute(Date.today().addDays(-1), Date.today())) m.put(x.key, x);
        Assert.areEqual(2, m.get('consent_exception').numerator);
        Assert.areEqual(4, m.get('consent_exception').denominator);
        Assert.areEqual(1, m.get('intake_error').numerator);
        Assert.areEqual(2, m.get('replay').numerator);
        Assert.areEqual(1, m.get('discovery_complete').numerator);
        Assert.areEqual(1, m.get('requirement_trace').numerator);
        Assert.areEqual(2, m.get('requirement_trace').denominator);
        }
    }

    // Salesforce Platform 라이선스 사용자로 커스텀 객체의 역할별 CRUD/FLS를 검증한다.
    static User platformUser(String permissionSet) {
        Profile p = [SELECT Id FROM Profile WHERE UserLicense.LicenseDefinitionKey = 'AUL' AND PermissionsModifyAllData = false ORDER BY Name LIMIT 1];
        String unique = 'gtm' + Crypto.getRandomLong() + '@example.test';
        User u = new User(ProfileId = p.Id, Username = unique, Email = 'role@example.test', LastName = 'Role', Alias = 'role',
            TimeZoneSidKey = 'Asia/Seoul', LocaleSidKey = 'ko_KR', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US');
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert u;
            insert new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = [SELECT Id FROM PermissionSet WHERE Name = :permissionSet].Id);
        }
        return u;
    }

    @IsTest static void learnerCannotSeeCrmIntakeOrReviews() {
        User learner = platformUser('GTM_Learner');
        System.runAs(learner) {
            Assert.isFalse(Schema.sObjectType.GTM_Integration_Run__c.isAccessible());
            Assert.isFalse(Schema.sObjectType.GTM_AI_Review__c.isAccessible());
            Assert.isTrue(Schema.sObjectType.GTM_Learning_Submission__c.isCreateable());
            try {
                GTM_RegistrationService.ingest('request_id\nX', null, 'x');
                Assert.fail('ingest must require create access on Integration Run');
            } catch (GTM_RegistrationService.IntakeException e) {
                Assert.isTrue(e.getMessage().contains('permission'));
            }
        }
    }
    @IsTest static void preSalesEditsDiscoveryButNotReviewDecisions() {
        User preSales = platformUser('GTM_PreSales');
        System.runAs(preSales) {
            Assert.isTrue(Schema.sObjectType.GTM_Discovery__c.isUpdateable());
            Assert.isTrue(Schema.sObjectType.GTM_Requirement__c.isCreateable());
            Assert.isTrue(Schema.sObjectType.GTM_AI_Review__c.isAccessible());
            Assert.isFalse(Schema.sObjectType.GTM_AI_Review__c.fields.Status__c.isUpdateable());
            Assert.isFalse(Schema.sObjectType.GTM_Discovery__c.isDeletable());
        }
    }
}
