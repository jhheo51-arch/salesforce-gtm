@IsTest
private class GTM_HelpServiceTest {
    @TestSetup static void access() { GTM_TestAccess.grantAdmin(); }

    static Id openHelp() {
        GTM_Learning_Mission__c m = new GTM_Learning_Mission__c(Mission_Key__c = 'T-W1', Week__c = 1);
        insert m;
        GTM_Learning_Submission__c row = new GTM_Learning_Submission__c(Mission__c = m.Id, Participant__c = UserInfo.getUserId(),
            Request_Key__c = 'help-1', Type__c = 'Help_Request', Status__c = 'Help_Open', Content__c = '막힘', Channel__c = 'Slack');
        insert row;
        return row.Id;
    }
    static GTM_HelpService.Result resolve(String submissionNo, String feedback) {
        GTM_HelpService.Request r = new GTM_HelpService.Request();
        r.submissionNumber = submissionNo; r.feedback = feedback;
        return GTM_HelpService.resolve(new List<GTM_HelpService.Request>{ r })[0];
    }
    static GTM_Learning_Submission__c reload(Id id) {
        return [SELECT Name, Status__c, Peer_Feedback__c FROM GTM_Learning_Submission__c WHERE Id = :id];
    }

    @IsTest static void openHelpRequestIsResolvedByItsNumber() {
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Id id = openHelp();
            GTM_HelpService.Result result = resolve(' ' + reload(id).Name.toLowerCase() + ' ', '근거 ID를 먼저 붙여 보세요');
            Assert.isTrue(result.success, result.message);
            Assert.areEqual('Help_Resolved', reload(id).Status__c);
            Assert.areEqual('근거 ID를 먼저 붙여 보세요', reload(id).Peer_Feedback__c);
        }
    }
    @IsTest static void secondResolveKeepsTheFirstFeedback() {
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Id id = openHelp();
            resolve(reload(id).Name, 'first');
            GTM_HelpService.Result again = resolve(reload(id).Name, 'second');
            Assert.isFalse(again.success);
            Assert.areEqual('first', reload(id).Peer_Feedback__c);
        }
    }
    @IsTest static void unknownNumberBlankAndSensitiveFeedbackAreRefused() {
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Id id = openHelp();
            Assert.isFalse(resolve('NOPE', 'a').success);
            Assert.isFalse(resolve(reload(id).Name, '').success);
            Assert.isFalse(resolve(reload(id).Name, '전화 010-1234-5678').success);
            Assert.areEqual('Help_Open', reload(id).Status__c);
        }
    }
}
