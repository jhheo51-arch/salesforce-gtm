@IsTest
private class GTM_MissionServiceTest {
    @TestSetup static void access() { GTM_TestAccess.grantAdmin(); }
    static GTM_Learning_Mission__c mission(Integer week) {
        GTM_Learning_Mission__c m = new GTM_Learning_Mission__c(Mission_Key__c = 'T-W' + week, Week__c = week);
        insert m;
        return m;
    }
    static GTM_MissionService.Result submit(String key, String type, String content, String requestKey) {
        GTM_MissionService.Request r = new GTM_MissionService.Request();
        r.missionKey = key; r.type = type; r.content = content; r.requestKey = requestKey; r.channel = 'Slack';
        return GTM_MissionService.submit(new List<GTM_MissionService.Request>{ r })[0];
    }

    @IsTest static void submissionIsRecordedOnceWhenResent() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        mission(1);
        GTM_MissionService.Result first = submit('T-W1', 'Completion', '체크리스트 작성', 'SLK-1');
        GTM_MissionService.Result again = submit('T-W1', 'Completion', '체크리스트 작성', 'SLK-1');
        Assert.isTrue(first.success, first.message);
        Assert.areEqual(first.submissionId, again.submissionId);
        Assert.areEqual(1, [SELECT COUNT() FROM GTM_Learning_Submission__c WHERE Participant__c = :UserInfo.getUserId()]);
        }
    }
    @IsTest static void helpRequestOpensAndCanBeResolved() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        mission(2);
        GTM_MissionService.Result help = submit('T-W2', 'Help_Request', '근거 표가 막힘', null);
        Assert.areEqual('Help_Open', [SELECT Status__c FROM GTM_Learning_Submission__c WHERE Id = :help.submissionId].Status__c);
        GTM_MissionService.resolveHelp(help.submissionId, '근거 ID를 먼저 붙여 보세요');
        Assert.areEqual('Help_Resolved', [SELECT Status__c FROM GTM_Learning_Submission__c WHERE Id = :help.submissionId].Status__c);
        Assert.areEqual(0, GTM_MissionService.completedWeeks(UserInfo.getUserId()));
        }
    }
    @IsTest static void progressCountsDistinctWeeksOnly() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        mission(1); mission(2);
        submit('T-W1', 'Completion', 'a', 'k1'); submit('T-W1', 'Completion', 'b', 'k2'); submit('T-W2', 'Completion', 'c', 'k3');
        Assert.areEqual(2, GTM_MissionService.completedWeeks(UserInfo.getUserId()));
        }
    }
    @IsTest static void unknownMissionBlankAndSensitiveContentAreRefused() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        mission(1);
        Assert.isFalse(submit('NOPE', 'Completion', 'a', null).success);
        Assert.isFalse(submit('T-W1', 'Completion', '', null).success);
        Assert.isFalse(submit('T-W1', 'Completion', '전화 010-1234-5678', null).success);
        Assert.isFalse(submit('T-W1', 'Other', 'a', null).success);
        Assert.areEqual(0, [SELECT COUNT() FROM GTM_Learning_Submission__c]);
        }
    }
}
