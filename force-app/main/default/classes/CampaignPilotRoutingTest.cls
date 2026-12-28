@IsTest
private class CampaignPilotRoutingTest {
    @IsTest static void deniesDraftWithoutConsent() {
        CampaignPilotRouting.Request r = new CampaignPilotRouting.Request();
        r.marketingConsent = false; r.region = 'Korea'; r.interest = 'Events';
        CampaignPilotRouting.Result o = CampaignPilotRouting.route(new List<CampaignPilotRouting.Request>{r})[0];
        System.assertEquals('HUMAN_REVIEW', o.route);
        System.assertEquals(false, o.aiDraftEligible);
    }

    @IsTest static void routesSupportedConsentedLead() {
        CampaignPilotRouting.Request r = new CampaignPilotRouting.Request();
        r.marketingConsent = true; r.region = 'Korea'; r.interest = 'Content';
        CampaignPilotRouting.Result o = CampaignPilotRouting.route(new List<CampaignPilotRouting.Request>{r})[0];
        System.assertEquals('KOREA_PRESALES', o.route);
        System.assertEquals(true, o.aiDraftEligible);
    }

    @IsTest static void unsupportedInputsFailClosed() {
        CampaignPilotRouting.Request r = new CampaignPilotRouting.Request();
        r.marketingConsent = true; r.region = 'Mars'; r.interest = 'Other';
        CampaignPilotRouting.Result o = CampaignPilotRouting.route(new List<CampaignPilotRouting.Request>{r})[0];
        System.assertEquals('HUMAN_REVIEW', o.route);
        System.assertEquals(false, o.aiDraftEligible);
    }

    @IsTest static void nullRequestFailsClosed() {
        CampaignPilotRouting.Result o = CampaignPilotRouting.route(new List<CampaignPilotRouting.Request>{null})[0];
        System.assertEquals('HUMAN_REVIEW', o.route);
        System.assertEquals(false, o.aiDraftEligible);
    }
}
