@IsTest
private class GTM_ReviewServiceTest {
    @TestSetup static void access() { GTM_TestAccess.grantAdmin(); }
    static GTM_AI_Review__c draft(String status, String flags) {
        GTM_AI_Review__c r = new GTM_AI_Review__c(Status__c = status, Draft_Content__c = '초안', Safety_Flags__c = flags);
        insert r;
        return r;
    }
    static GTM_AI_Review__c decide(Id id, String decision, String content, String reason) {
        GTM_ReviewService.Decision d = new GTM_ReviewService.Decision();
        d.reviewId = id; d.decision = decision; d.finalContent = content; d.reason = reason;
        GTM_ReviewService.decide(new List<GTM_ReviewService.Decision>{ d });
        return [SELECT Status__c, Final_Content__c, Reviewer__c, Reviewed_At__c, Review_Reason__c FROM GTM_AI_Review__c WHERE Id = :id];
    }
    static void expectRefusal(Id id, String decision, String content, String reason) {
        try { decide(id, decision, content, reason); Assert.fail('refusal expected'); }
        catch (GTM_ReviewService.ReviewException e) { Assert.isNotNull(e.getMessage()); }
    }

    @IsTest static void approveRecordsHumanReviewer() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        GTM_AI_Review__c r = decide(draft('Draft', null).Id, 'Approve', null, null);
        Assert.areEqual('Approved', r.Status__c);
        Assert.areEqual(UserInfo.getUserId(), r.Reviewer__c);
        Assert.isNotNull(r.Reviewed_At__c);
        Assert.areEqual('초안', r.Final_Content__c);
        }
    }
    @IsTest static void editAndRejectNeedReason() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        expectRefusal(draft('Draft', null).Id, 'Edit', '수정본', null);
        expectRefusal(draft('Draft', null).Id, 'Reject', null, '');
        Assert.areEqual('Edited_Approved', decide(draft('Draft', null).Id, 'Edit', '수정본', '톤 수정').Status__c);
        Assert.areEqual('Rejected', decide(draft('Draft', null).Id, 'Reject', null, '근거 없음').Status__c);
        }
    }
    @IsTest static void flaggedDraftCannotBeApprovedUnchanged() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        expectRefusal(draft('Draft', 'UNSUPPORTED_NUMBER: 80%').Id, 'Approve', null, '괜찮음');
        }
    }
    @IsTest static void blockedRecordsCannotBeApproved() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        for (String s : new List<String>{ 'Blocked', 'Needs_Evidence', 'AI_Unavailable', 'Rejected' }) {
            expectRefusal(draft(s, null).Id, 'Approve', null, null);
        }
        }
    }
    @IsTest static void directEditCannotBypassReview() {
        System.runAs(new User(Id = UserInfo.getUserId())) { // 권한 세트 반영
        GTM_AI_Review__c r = draft('Draft', null);
        r.Status__c = 'Approved';
        Database.SaveResult result = Database.update(r, false);
        Assert.isFalse(result.isSuccess(), 'validation rule must block approval without reviewer');
        }
    }
}
