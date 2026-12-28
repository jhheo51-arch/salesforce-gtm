/** 4주 러닝 챌린지 제출·도움·피드백. 같은 요청 키는 한 번만 기록한다. */
public with sharing class GTM_MissionService {
    public class MissionException extends Exception {}
    public class Request {
        @InvocableVariable(required=true) public String missionKey;
        @InvocableVariable(required=true) public String type;
        @InvocableVariable(required=true) public String content;
        @InvocableVariable public String requestKey;
        @InvocableVariable public String channel;
    }
    public class Result {
        @InvocableVariable public Boolean success;
        @InvocableVariable public Id submissionId;
        @InvocableVariable public String message;
    }
    static final Map<String, String> STATUS = new Map<String, String>{
        'Completion' => 'Submitted', 'Help_Request' => 'Help_Open', 'Feedback' => 'Feedback_Given' };

    @InvocableMethod(label='GTM Submit Mission')
    public static List<Result> submit(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request r : requests) results.add(submitOne(r));
        return results;
    }

    static Result submitOne(Request r) {
        if (!STATUS.containsKey(r.type)) return fail('유형은 Completion, Help_Request, Feedback 중 하나입니다.');
        if (String.isBlank(r.content)) return fail('내용을 입력하세요.');
        if (GTM_DraftService.containsSensitive(r.content)) return fail('연락처·식별번호로 보이는 값은 제출할 수 없습니다.');
        List<GTM_Learning_Mission__c> missions = [SELECT Id FROM GTM_Learning_Mission__c WHERE Mission_Key__c = :r.missionKey];
        if (missions.isEmpty()) return fail('알 수 없는 미션 키입니다: ' + r.missionKey);
        String channel = new Set<String>{ 'Salesforce', 'Slack', 'Agent' }.contains(r.channel) ? r.channel : 'Salesforce';
        String key = String.isNotBlank(r.requestKey) ? r.requestKey
            : UserInfo.getUserId() + ':' + r.missionKey + ':' + r.type + ':' + r.content.hashCode();
        key = key.left(120);
        List<GTM_Learning_Submission__c> prior = [SELECT Id FROM GTM_Learning_Submission__c WHERE Request_Key__c = :key];
        if (!prior.isEmpty()) return ok(prior[0].Id, '이미 접수된 제출입니다.');
        GTM_Learning_Submission__c row = new GTM_Learning_Submission__c(Mission__c = missions[0].Id,
            Participant__c = UserInfo.getUserId(), Request_Key__c = key, Type__c = r.type, Status__c = STATUS.get(r.type),
            Content__c = r.content, Channel__c = channel);
        insert row;
        return ok(row.Id, '접수했습니다.');
    }

    static Result fail(String message) {
        Result r = new Result();
        r.success = false;
        r.message = message;
        return r;
    }
    static Result ok(Id id, String message) {
        Result r = new Result();
        r.success = true;
        r.submissionId = id;
        r.message = message;
        return r;
    }

    public static void resolveHelp(Id submissionId, String feedback) {
        GTM_Learning_Submission__c row = [SELECT Status__c FROM GTM_Learning_Submission__c WHERE Id = :submissionId];
        if (row.Status__c != 'Help_Open' || String.isBlank(feedback) || GTM_DraftService.containsSensitive(feedback)) {
            throw new MissionException('An open help request and non-sensitive feedback are required');
        }
        row.Status__c = 'Help_Resolved';
        row.Peer_Feedback__c = feedback;
        update row;
    }

    public static Integer completedWeeks(Id userId) {
        Set<Decimal> weeks = new Set<Decimal>();
        for (GTM_Learning_Submission__c s : [SELECT Mission__r.Week__c FROM GTM_Learning_Submission__c WHERE Participant__c = :userId AND Type__c = 'Completion']) {
            weeks.add(s.Mission__r.Week__c);
        }
        return weeks.size();
    }
}
