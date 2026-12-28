/** 외부 이벤트 도구를 대신하는 mock 유입 계약. 인증은 Salesforce OAuth가 담당한다. */
@RestResource(urlMapping='/gtm/registrations')
global with sharing class GTM_RegistrationApi {
    static final Map<String, String> FIELDS = new Map<String, String>{ 'requestId' => 'request_id', 'firstName' => 'first_name',
        'lastName' => 'last_name', 'company' => 'company', 'email' => 'email', 'consent' => 'consent', 'consentAt' => 'consent_at',
        'region' => 'region', 'interest' => 'interest', 'eventStatus' => 'event_status' };

    @HttpPost
    global static GTM_RegistrationService.Outcome post() {
        Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(RestContext.request.requestBody.toString());
        Map<String, String> row = new Map<String, String>();
        for (String name : FIELDS.keySet()) row.put(FIELDS.get(name), (String) body.get(name));
        GTM_Integration_Run__c run = GTM_RegistrationService.toRun(row, (Id) body.get('campaignId'), 'mock-api');
        return GTM_RegistrationService.submitRuns(new List<GTM_Integration_Run__c>{ run })[0];
    }
}
