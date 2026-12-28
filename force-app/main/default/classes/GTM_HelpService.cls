/** 열린 도움 요청을 제출 번호(LS-0000)로 찾아 해결 처리한다. */
public with sharing class GTM_HelpService {
    public class Request {
        @InvocableVariable(required=true) public String submissionNumber;
        @InvocableVariable(required=true) public String feedback;
    }
    public class Result {
        @InvocableVariable public Boolean success;
        @InvocableVariable public String message;
    }

    @InvocableMethod(label='GTM Resolve Help')
    public static List<Result> resolve(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request r : requests) results.add(resolveOne(r));
        return results;
    }

    static Result resolveOne(Request r) {
        String submissionNo = String.isBlank(r.submissionNumber) ? '' : r.submissionNumber.trim().toUpperCase();
        List<GTM_Learning_Submission__c> rows = [SELECT Id FROM GTM_Learning_Submission__c WHERE Name = :submissionNo];
        if (rows.isEmpty()) return result(false, '제출 번호를 찾을 수 없습니다.');
        try {
            GTM_MissionService.resolveHelp(rows[0].Id, r.feedback);
        } catch (GTM_MissionService.MissionException e) {
            return result(false, '열린 도움 요청에 연락처·식별번호가 없는 답변만 남길 수 있습니다.');
        }
        return result(true, submissionNo + ' 도움 요청을 해결 처리했습니다.');
    }

    static Result result(Boolean success, String message) {
        Result r = new Result();
        r.success = success;
        r.message = message;
        return r;
    }
}
