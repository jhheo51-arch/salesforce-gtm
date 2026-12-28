/** 사람의 검토 결정만 기록한다. 승인해도 외부 발송은 일어나지 않는다. */
public with sharing class GTM_ReviewService {
    public class ReviewException extends Exception {}
    public class Decision {
        @InvocableVariable(required=true) public Id reviewId;
        @InvocableVariable(required=true) public String decision;
        @InvocableVariable public String finalContent;
        @InvocableVariable public String reason;
    }

    @InvocableMethod(label='GTM Record Review Decision')
    public static void decide(List<Decision> decisions) {
        List<GTM_AI_Review__c> updates = new List<GTM_AI_Review__c>();
        for (Decision d : decisions) {
            GTM_AI_Review__c review = [SELECT Status__c, Draft_Content__c, Safety_Flags__c FROM GTM_AI_Review__c WHERE Id = :d.reviewId];
            if (review.Status__c != 'Draft') throw new ReviewException('Only a Draft can be reviewed. Current status: ' + review.Status__c);
            if (d.decision == 'Approve') {
                if (String.isNotBlank(review.Safety_Flags__c)) throw new ReviewException('Flagged drafts must be edited or rejected: ' + review.Safety_Flags__c);
                review.Status__c = 'Approved';
                review.Final_Content__c = review.Draft_Content__c;
            } else if (d.decision == 'Edit') {
                if (String.isBlank(d.finalContent) || String.isBlank(d.reason)) throw new ReviewException('Edit needs final content and a reason');
                review.Status__c = 'Edited_Approved';
                review.Final_Content__c = d.finalContent;
            } else if (d.decision == 'Reject') {
                if (String.isBlank(d.reason)) throw new ReviewException('Reject needs a reason');
                review.Status__c = 'Rejected';
            } else {
                throw new ReviewException('Decision must be Approve, Edit or Reject');
            }
            review.Review_Reason__c = d.reason == null ? null : d.reason.left(255);
            review.Reviewer__c = UserInfo.getUserId();
            review.Reviewed_At__c = Datetime.now();
            updates.add(review);
        }
        update updates;
    }
}
