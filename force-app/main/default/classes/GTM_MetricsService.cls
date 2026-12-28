/** KPI를 원본 레코드에서 다시 계산한다. 합성 데이터 값이며 실제 성과가 아니다. 정의: docs/METRICS.md */
public with sharing class GTM_MetricsService {
    public class Metric {
        public String key;
        public Integer numerator = 0;
        public Integer denominator = 0;
        Metric(String key) { this.key = key; }
    }

    public static List<Metric> compute(Date fromDate, Date toDate) {
        Datetime fromAt = Datetime.newInstance(fromDate, Time.newInstance(0, 0, 0, 0));
        Datetime toAt = Datetime.newInstance(toDate.addDays(1), Time.newInstance(0, 0, 0, 0));
        Metric consent = new Metric('consent_exception');
        Metric error = new Metric('intake_error');
        Metric replay = new Metric('replay');
        Metric followup = new Metric('followup_avg_minutes');
        Metric discovery = new Metric('discovery_complete');
        Metric trace = new Metric('requirement_trace');

        Map<Id, Datetime> received = new Map<Id, Datetime>();
        for (GTM_Integration_Run__c r : [SELECT Status__c, Reason_Code__c, Duplicate_Count__c, Task_Ref__c, CreatedDate
                FROM GTM_Integration_Run__c WHERE CreatedDate >= :fromAt AND CreatedDate < :toAt]) {
            Boolean consentStop = r.Reason_Code__c == 'CONSENT_DENIED' || r.Reason_Code__c == 'CONSENT_UNKNOWN';
            consent.denominator++;
            error.denominator++;
            if (consentStop) consent.numerator++;
            if (r.Status__c == 'Failed' || r.Status__c == 'Dead_Letter' || (r.Status__c == 'Quarantined' && !consentStop)) error.numerator++;
            Integer replays = r.Duplicate_Count__c == null ? 0 : r.Duplicate_Count__c.intValue();
            replay.numerator += replays;
            replay.denominator += 1 + replays;
            if (r.Task_Ref__c != null) received.put((Id) r.Task_Ref__c, r.CreatedDate);
        }
        for (Task t : [SELECT CreatedDate FROM Task WHERE Id IN :received.keySet()]) {
            followup.numerator += (Integer) ((t.CreatedDate.getTime() - received.get(t.Id).getTime()) / 60000);
            followup.denominator++;
        }
        for (GTM_Discovery__c d : [SELECT Status__c, Problem__c, Current_State__c, Goal__c, Constraints__c, Success_Criteria__c,
                (SELECT Id FROM Requirements__r LIMIT 1) FROM GTM_Discovery__c WHERE CreatedDate >= :fromAt AND CreatedDate < :toAt]) {
            discovery.denominator++;
            if (d.Status__c == 'Validated' && !d.Requirements__r.isEmpty() && String.isNotBlank(d.Problem__c) && String.isNotBlank(d.Current_State__c)
                    && String.isNotBlank(d.Goal__c) && String.isNotBlank(d.Constraints__c) && String.isNotBlank(d.Success_Criteria__c)) {
                discovery.numerator++;
            }
        }
        for (GTM_Requirement__c q : [SELECT Design_Link__c, Test_Evidence__c FROM GTM_Requirement__c
                WHERE Priority__c IN ('P0', 'P1') AND CreatedDate >= :fromAt AND CreatedDate < :toAt]) {
            trace.denominator++;
            if (q.Design_Link__c != null && q.Test_Evidence__c != null) trace.numerator++;
        }
        List<Metric> metrics = new List<Metric>{ consent, error, replay, followup, discovery, trace };
        Map<String, Integer> byStatus = new Map<String, Integer>();
        Integer total = 0;
        for (GTM_AI_Review__c a : [SELECT Status__c FROM GTM_AI_Review__c WHERE CreatedDate >= :fromAt AND CreatedDate < :toAt]) {
            byStatus.put(a.Status__c, (byStatus.containsKey(a.Status__c) ? byStatus.get(a.Status__c) : 0) + 1);
            total++;
        }
        for (String status : byStatus.keySet()) {
            Metric m = new Metric('ai_review_' + status);
            m.numerator = byStatus.get(status);
            m.denominator = total;
            metrics.add(m);
        }
        return metrics;
    }
}
