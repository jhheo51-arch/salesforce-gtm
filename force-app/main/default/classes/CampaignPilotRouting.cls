public with sharing class CampaignPilotRouting {
    public class Request {
        @InvocableVariable(required=true) public Boolean marketingConsent;
        @InvocableVariable(required=true) public String region;
        @InvocableVariable(required=true) public String interest;
    }

    public class Result {
        @InvocableVariable public String route;
        // Eligibility only. This service does not generate an AI draft.
        @InvocableVariable public Boolean aiDraftEligible;
        @InvocableVariable public String reason;
    }

    @InvocableMethod(label='Route Campaign Pilot Lead' description='Consent-gated routing for synthetic campaign leads')
    public static List<Result> route(List<Request> requests) {
        List<Result> results = new List<Result>();
        if (requests == null) return results;
        for (Request req : requests) {
            Result out = new Result();
            out.route = 'HUMAN_REVIEW';
            out.aiDraftEligible = false;
            out.reason = 'Missing or unverified input';
            if (req != null && req.marketingConsent == true) {
                if (String.isNotBlank(req.region) && String.isNotBlank(req.interest)
                    && req.region.trim().equalsIgnoreCase('Korea')
                    && new Set<String>{'Content', 'Events', 'Demand Gen'}.contains(req.interest.trim())) {
                    out.route = 'KOREA_PRESALES';
                    out.aiDraftEligible = true;
                    out.reason = 'Consent recorded; region and interest are supported';
                } else {
                    out.reason = 'Consent recorded; region or interest needs human review';
                }
            } else if (req != null) {
                out.reason = 'No marketing consent; human review required';
            }
            results.add(out);
        }
        return results;
    }
}
