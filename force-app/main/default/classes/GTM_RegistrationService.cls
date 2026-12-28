/**
 * 합성 이벤트 등록 처리. 동의·필수값·중복·담당 분기를 결정적 규칙으로 검사하고
 * Lead → Campaign Member → 후속 Task를 만든다. 외부 발송이나 AI 판단은 없다.
 * 사용자 모드(API 68 기본)로 실행되므로 CRUD/FLS/Sharing이 실행 사용자에게 적용된다.
 */
global with sharing class GTM_RegistrationService {
    public class IntakeException extends Exception {}
    global class Outcome {
        global String requestId;
        global String status;
        global String reasonCode;
        global String reason;
        global Boolean replay;
    }
    public class FlowInput { @InvocableVariable(required=true) public Id runId; }

    public static final Integer MAX_ATTEMPTS = 3;
    static final List<String> COLUMNS = new List<String>{ 'request_id', 'first_name', 'last_name', 'company', 'email',
        'consent', 'consent_at', 'region', 'interest', 'event_status' };
    // 테스트에서 저장 단계 부분 실패를 재현한다: LEAD | MEMBER | TASK
    @TestVisible static String failStage;

    // CSV 계약: 헤더 필수, 따옴표·쉼표 포함 값 미지원(해당 행 격리)
    public static List<Outcome> ingest(String csv, Id campaignId, String source) {
        requireIntakeAccess();
        List<String> lines = csv.split('\r?\n');
        List<String> header = lines.isEmpty() ? new List<String>() : lines[0].trim().toLowerCase().split(',');
        if (!new Set<String>(header).containsAll(COLUMNS)) throw new IntakeException('CSV header must contain: ' + String.join(COLUMNS, ','));
        List<GTM_Integration_Run__c> runs = new List<GTM_Integration_Run__c>();
        for (Integer i = 1; i < lines.size(); i++) {
            if (String.isBlank(lines[i])) continue;
            List<String> cells = lines[i].split(',', -1);
            if (cells.size() != header.size() || lines[i].contains('"')) {
                String key = String.isBlank(cells[0]) ? 'ROW-' + i + '-' + Math.abs(lines[i].hashCode()) : cells[0].trim().left(80);
                runs.add(new GTM_Integration_Run__c(Request_Id__c = key, Source__c = source, Campaign__c = campaignId,
                    Status__c = 'Quarantined', Reason_Code__c = 'MAPPING_ERROR', Last_Stage__c = 'PARSE',
                    Reason__c = 'Row ' + i + ' does not match the header columns'));
                continue;
            }
            Map<String, String> row = new Map<String, String>();
            for (Integer c = 0; c < header.size(); c++) row.put(header[c], cells[c].trim());
            runs.add(toRun(row, campaignId, source));
        }
        return submitRuns(runs);
    }

    public static GTM_Integration_Run__c toRun(Map<String, String> row, Id campaignId, String source) {
        GTM_Integration_Run__c run = new GTM_Integration_Run__c(
            Request_Id__c = String.isBlank(row.get('request_id')) ? 'MISSING-' + Math.abs(String.valueOf(row).hashCode()) : row.get('request_id').left(80),
            Source__c = source, Campaign__c = campaignId, Status__c = 'Received',
            First_Name__c = clip(row.get('first_name'), 40), Last_Name__c = clip(row.get('last_name'), 80),
            Company__c = clip(row.get('company'), 120), Email__c = clip(row.get('email'), 120),
            Consent__c = clip(row.get('consent'), 40), Region__c = clip(row.get('region'), 40),
            Interest__c = clip(row.get('interest'), 40), Event_Status__c = clip(row.get('event_status'), 40));
        if (String.isNotBlank(row.get('consent_at'))) {
            try {
                run.Consent_At__c = (Datetime) JSON.deserialize('"' + row.get('consent_at') + '"', Datetime.class);
            } catch (Exception e) {
                run.Status__c = 'Quarantined';
                run.Reason_Code__c = 'INVALID_FORMAT';
                run.Reason__c = 'consent_at must be ISO-8601';
            }
        }
        return run;
    }
    static String clip(String value, Integer max) { return value == null ? null : value.left(max); }

    static void requireIntakeAccess() {
        if (!Schema.sObjectType.GTM_Integration_Run__c.isCreateable()) {
            throw new IntakeException('No permission to create GTM Integration Run records');
        }
    }

    // 요청 ID 기준 멱등 접수. 새 Received 건은 GTM_Registration_Intake Flow가 처리한다.
    public static List<Outcome> submitRuns(List<GTM_Integration_Run__c> incoming) {
        requireIntakeAccess();
        Set<String> keys = new Set<String>();
        for (GTM_Integration_Run__c run : incoming) keys.add(run.Request_Id__c.toLowerCase());
        Map<String, GTM_Integration_Run__c> existing = new Map<String, GTM_Integration_Run__c>();
        for (GTM_Integration_Run__c run : [SELECT Request_Id__c, Duplicate_Count__c FROM GTM_Integration_Run__c WHERE Request_Id__c IN :keys]) {
            existing.put(run.Request_Id__c.toLowerCase(), run);
        }
        Map<String, GTM_Integration_Run__c> fresh = new Map<String, GTM_Integration_Run__c>();
        Map<Id, GTM_Integration_Run__c> replayed = new Map<Id, GTM_Integration_Run__c>();
        List<Boolean> replayFlags = new List<Boolean>();
        for (GTM_Integration_Run__c run : incoming) {
            String key = run.Request_Id__c.toLowerCase();
            GTM_Integration_Run__c prior = existing.get(key);
            replayFlags.add(prior != null || fresh.containsKey(key));
            if (prior != null) {
                prior.Duplicate_Count__c = (prior.Duplicate_Count__c == null ? 0 : prior.Duplicate_Count__c) + 1;
                replayed.put(prior.Id, prior);
            } else if (fresh.containsKey(key)) {
                GTM_Integration_Run__c first = fresh.get(key);
                first.Duplicate_Count__c = (first.Duplicate_Count__c == null ? 0 : first.Duplicate_Count__c) + 1;
            } else {
                fresh.put(key, run);
            }
        }
        insert fresh.values();
        update replayed.values();
        Map<String, GTM_Integration_Run__c> current = new Map<String, GTM_Integration_Run__c>();
        for (GTM_Integration_Run__c run : [SELECT Request_Id__c, Status__c, Reason_Code__c, Reason__c FROM GTM_Integration_Run__c WHERE Request_Id__c IN :keys]) {
            current.put(run.Request_Id__c.toLowerCase(), run);
        }
        List<Outcome> outcomes = new List<Outcome>();
        for (Integer i = 0; i < incoming.size(); i++) {
            GTM_Integration_Run__c run = current.get(incoming[i].Request_Id__c.toLowerCase());
            Outcome o = new Outcome();
            o.requestId = run.Request_Id__c;
            o.status = run.Status__c;
            o.reasonCode = run.Reason_Code__c;
            o.reason = run.Reason__c;
            o.replay = replayFlags[i];
            outcomes.add(o);
        }
        return outcomes;
    }

    // 실패 건만 다시 접수한다. 시도 상한을 넘으면 Dead_Letter로 사람에게 넘긴다.
    public static void retry(List<Id> runIds) {
        List<GTM_Integration_Run__c> runs = [SELECT Status__c, Attempts__c FROM GTM_Integration_Run__c WHERE Id IN :runIds AND Status__c = 'Failed'];
        for (GTM_Integration_Run__c run : runs) {
            if (run.Attempts__c != null && run.Attempts__c >= MAX_ATTEMPTS) {
                run.Status__c = 'Dead_Letter';
            } else {
                run.Status__c = 'Received';
                run.Reason_Code__c = null;
                run.Reason__c = null;
            }
        }
        update runs;
    }

    @InvocableMethod(label='GTM Process Registrations' description='Consent, validation, duplicate and routing checks for Received integration runs')
    public static void process(List<FlowInput> inputs) {
        Set<Id> ids = new Set<Id>();
        for (FlowInput input : inputs) ids.add(input.runId);
        List<GTM_Integration_Run__c> runs = [
            SELECT Request_Id__c, Source__c, Status__c, Attempts__c, Campaign__c, First_Name__c, Last_Name__c, Company__c,
                   Email__c, Consent__c, Consent_At__c, Region__c, Interest__c, Event_Status__c, Lead__c, Task_Ref__c
            FROM GTM_Integration_Run__c WHERE Id IN :ids AND Status__c = 'Received' ORDER BY Request_Id__c];
        if (runs.isEmpty()) return;

        List<GTM_Integration_Run__c> candidates = new List<GTM_Integration_Run__c>();
        List<GTM_Integration_Run__c> denied = new List<GTM_Integration_Run__c>();
        for (GTM_Integration_Run__c run : runs) {
            run.Attempts__c = (run.Attempts__c == null ? 0 : run.Attempts__c) + 1;
            run.Reason_Code__c = null;
            run.Reason__c = null;
            run.Last_Stage__c = 'VALIDATE';
            if (run.Source__c == 'mock-timeout' && run.Attempts__c == 1) {
                run.Last_Stage__c = 'SOURCE';
                stop(run, 'Failed', 'SOURCE_TIMEOUT', 'Mock source timed out; retry is safe');
                continue;
            }
            List<String> missing = new List<String>();
            if (String.isBlank(run.Last_Name__c)) missing.add('last_name');
            if (String.isBlank(run.Company__c)) missing.add('company');
            if (String.isBlank(run.Email__c)) missing.add('email');
            if (String.isBlank(run.Region__c)) missing.add('region');
            if (String.isBlank(run.Interest__c)) missing.add('interest');
            if (run.Campaign__c == null) missing.add('campaign');
            if (run.Request_Id__c.startsWith('MISSING-')) missing.add('request_id');
            if (!missing.isEmpty()) {
                stop(run, 'Human_Review', 'MISSING_REQUIRED', 'Fix and resend with a new request ID: ' + String.join(missing, ', '));
            } else if (!Pattern.matches('[^@\\s]+@[^@\\s]+\\.[^@\\s]+', run.Email__c)) {
                stop(run, 'Quarantined', 'INVALID_FORMAT', 'email is not a valid address');
            } else if (!run.Email__c.toLowerCase().endsWith('@example.test')) {
                stop(run, 'Quarantined', 'NON_SYNTHETIC_EMAIL', 'Only synthetic @example.test addresses are accepted');
            } else if ('denied'.equalsIgnoreCase(run.Consent__c)) {
                stop(run, 'Quarantined', 'CONSENT_DENIED', 'Marketing consent denied');
                denied.add(run);
            } else if (!'granted'.equalsIgnoreCase(run.Consent__c) || run.Consent_At__c == null) {
                stop(run, 'Human_Review', 'CONSENT_UNKNOWN', 'Consent status or timestamp is unverified');
            } else {
                candidates.add(run);
            }
        }
        applyWithdrawals(denied);
        route(candidates);
        update runs;
    }

    static void stop(GTM_Integration_Run__c run, String status, String code, String reason) {
        run.Status__c = status;
        run.Reason_Code__c = code;
        run.Reason__c = reason.left(255);
    }

    static void applyWithdrawals(List<GTM_Integration_Run__c> denied) {
        if (denied.isEmpty()) return;
        Map<String, GTM_Integration_Run__c> byEmail = new Map<String, GTM_Integration_Run__c>();
        for (GTM_Integration_Run__c run : denied) byEmail.put(run.Email__c.toLowerCase(), run);
        List<Lead> leads = [SELECT Email FROM Lead WHERE Email IN :byEmail.keySet() AND GTM_Synthetic__c = TRUE AND IsConverted = FALSE];
        for (Lead l : leads) {
            l.GTM_Consent_Status__c = 'Denied';
            l.GTM_Consent_At__c = byEmail.get(l.Email.toLowerCase()).Consent_At__c;
            l.GTM_Consent_Source__c = byEmail.get(l.Email.toLowerCase()).Source__c;
        }
        update leads;
    }

    static String person(String first, String last, String company) {
        return ((first == null ? '' : first) + '|' + last + '|' + company).toLowerCase();
    }

    static void route(List<GTM_Integration_Run__c> candidates) {
        if (candidates.isEmpty()) return;
        List<CampaignPilotRouting.Request> requests = new List<CampaignPilotRouting.Request>();
        for (GTM_Integration_Run__c run : candidates) {
            CampaignPilotRouting.Request r = new CampaignPilotRouting.Request();
            r.marketingConsent = true;
            r.region = run.Region__c;
            r.interest = run.Interest__c;
            requests.add(r);
        }
        List<CampaignPilotRouting.Result> routes = CampaignPilotRouting.route(requests);

        Set<String> emails = new Set<String>();
        Set<String> lastNames = new Set<String>();
        Set<String> companies = new Set<String>();
        for (GTM_Integration_Run__c run : candidates) {
            emails.add(run.Email__c.toLowerCase());
            lastNames.add(run.Last_Name__c);
            companies.add(run.Company__c);
        }
        Map<String, List<Lead>> leadsByEmail = new Map<String, List<Lead>>();
        for (Lead l : [SELECT FirstName, LastName, Company, Email, IsConverted, GTM_Synthetic__c FROM Lead WHERE Email IN :emails]) {
            String key = l.Email.toLowerCase();
            if (!leadsByEmail.containsKey(key)) leadsByEmail.put(key, new List<Lead>());
            leadsByEmail.get(key).add(l);
        }
        Map<String, String> emailByPerson = new Map<String, String>();
        for (Lead l : [SELECT FirstName, LastName, Company, Email FROM Lead WHERE LastName IN :lastNames AND Company IN :companies]) {
            emailByPerson.put(person(l.FirstName, l.LastName, l.Company), l.Email == null ? '' : l.Email.toLowerCase());
        }
        Set<String> contactEmails = new Set<String>();
        for (Contact c : [SELECT Email FROM Contact WHERE Email IN :emails]) contactEmails.add(c.Email.toLowerCase());
        List<Group> queues = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'GTM_Korea_PreSales' LIMIT 1];

        Map<String, Lead> leads = new Map<String, Lead>();
        Map<String, String> batchPersonByEmail = new Map<String, String>();
        List<GTM_Integration_Run__c> accepted = new List<GTM_Integration_Run__c>();
        for (Integer i = 0; i < candidates.size(); i++) {
            GTM_Integration_Run__c run = candidates[i];
            run.Last_Stage__c = 'MATCH';
            String email = run.Email__c.toLowerCase();
            String who = person(run.First_Name__c, run.Last_Name__c, run.Company__c);
            List<Lead> matches = leadsByEmail.get(email);
            if (routes[i].route != 'KOREA_PRESALES') {
                stop(run, 'Human_Review', 'UNSUPPORTED_SEGMENT', routes[i].reason);
            } else if (contactEmails.contains(email)) {
                stop(run, 'Human_Review', 'CONTACT_MATCH_REVIEW', 'A Contact already uses this email; link manually');
            } else if (matches != null && !isGtm(matches)) {
                stop(run, 'Human_Review', 'EXISTING_NON_GTM_RECORD', 'A record outside this project uses this email; not modified');
            } else if (matches != null && (matches.size() > 1 || matches[0].IsConverted || person(matches[0].FirstName, matches[0].LastName, matches[0].Company) != who)) {
                stop(run, 'Human_Review', 'IDENTITY_MISMATCH', 'Email matches but identity differs or lead is converted; no automatic merge');
            } else if (batchPersonByEmail.containsKey(email) && batchPersonByEmail.get(email) != who) {
                stop(run, 'Human_Review', 'IDENTITY_MISMATCH', 'Same email with a different identity in this batch');
            } else if (matches == null && emailByPerson.containsKey(who) && emailByPerson.get(who) != email) {
                stop(run, 'Human_Review', 'POSSIBLE_DUPLICATE', 'Same name and company with a different email; review before creating');
            } else {
                batchPersonByEmail.put(email, who);
                emailByPerson.put(who, email);
                Lead l = leads.get(email);
                if (l == null) {
                    l = matches != null ? new Lead(Id = matches[0].Id) : new Lead(
                        FirstName = run.First_Name__c, LastName = run.Last_Name__c, Company = run.Company__c,
                        Email = run.Email__c, LeadSource = 'Web', GTM_Synthetic__c = true);
                    if (matches == null && !queues.isEmpty()) l.OwnerId = queues[0].Id;
                    leads.put(email, l);
                }
                l.GTM_Consent_Status__c = 'Granted';
                l.GTM_Consent_At__c = run.Consent_At__c;
                l.GTM_Consent_Source__c = run.Source__c;
                l.GTM_Region__c = run.Region__c;
                l.GTM_Interest__c = run.Interest__c;
                l.GTM_Route__c = routes[i].route;
                l.GTM_Route_Reason__c = routes[i].reason;
                accepted.add(run);
            }
        }
        persist(accepted, leads);
    }

    static Boolean isGtm(List<Lead> matches) {
        for (Lead l : matches) if (!l.GTM_Synthetic__c) return false;
        return true;
    }

    // Lead → Campaign Member → Task. 실패하면 마지막 단계를 남겨 재처리한다(각 단계 멱등).
    static void persist(List<GTM_Integration_Run__c> accepted, Map<String, Lead> leads) {
        if (accepted.isEmpty()) return;
        Database.DMLOptions options = new Database.DMLOptions();
        options.DuplicateRuleHeader.allowSave = true;
        options.OptAllOrNone = false;

        List<String> emails = new List<String>(leads.keySet());
        List<Lead> inserts = new List<Lead>();
        List<Lead> updates = new List<Lead>();
        for (String email : emails) {
            if (leads.get(email).Id == null) inserts.add(leads.get(email));
            else updates.add(leads.get(email));
        }
        Map<String, String> leadErrors = new Map<String, String>();
        if (failStage == 'LEAD') {
            for (String email : emails) leadErrors.put(email, 'Injected lead failure');
        } else {
            List<Database.SaveResult> saved = Database.insert(inserts, options);
            for (Integer i = 0; i < saved.size(); i++) {
                if (!saved[i].isSuccess()) leadErrors.put(inserts[i].Email.toLowerCase(), saved[i].getErrors()[0].getMessage());
            }
            saved = Database.update(updates, options);
            for (Integer i = 0; i < saved.size(); i++) {
                if (!saved[i].isSuccess()) leadErrors.put(emails[0], saved[i].getErrors()[0].getMessage());
            }
        }
        List<GTM_Integration_Run__c> live = new List<GTM_Integration_Run__c>();
        Set<Id> campaignIds = new Set<Id>();
        Set<Id> leadIds = new Set<Id>();
        for (GTM_Integration_Run__c run : accepted) {
            String email = run.Email__c.toLowerCase();
            run.Last_Stage__c = 'LEAD';
            if (leadErrors.containsKey(email) || leads.get(email).Id == null) {
                stop(run, 'Failed', 'SAVE_FAILED', leadErrors.containsKey(email) ? leadErrors.get(email) : 'Lead was not saved');
                continue;
            }
            run.Lead__c = leads.get(email).Id;
            campaignIds.add(run.Campaign__c);
            leadIds.add(run.Lead__c);
            live.add(run);
        }
        if (live.isEmpty()) return;

        ensureMemberStatuses(campaignIds);
        Map<String, CampaignMember> members = new Map<String, CampaignMember>();
        for (CampaignMember m : [SELECT CampaignId, LeadId, Status FROM CampaignMember WHERE CampaignId IN :campaignIds AND LeadId IN :leadIds]) {
            members.put('' + m.CampaignId + m.LeadId, m);
        }
        for (GTM_Integration_Run__c run : live) {
            String key = '' + run.Campaign__c + run.Lead__c;
            String wanted = 'attended'.equalsIgnoreCase(run.Event_Status__c) ? 'Attended' : 'Registered';
            CampaignMember m = members.get(key);
            if (m == null) members.put(key, new CampaignMember(CampaignId = run.Campaign__c, LeadId = run.Lead__c, Status = wanted));
            else if (m.Status != 'Attended') m.Status = wanted;
        }
        Set<String> memberFailed = new Set<String>();
        if (failStage == 'MEMBER') {
            memberFailed.addAll(members.keySet());
        } else {
            List<CampaignMember> rows = members.values();
            List<CampaignMember> newRows = new List<CampaignMember>();
            List<CampaignMember> oldRows = new List<CampaignMember>();
            for (CampaignMember m : rows) {
                if (m.Id == null) newRows.add(m);
                else oldRows.add(m);
            }
            List<Database.SaveResult> saved = Database.insert(newRows, false);
            for (Integer i = 0; i < saved.size(); i++) {
                if (!saved[i].isSuccess()) memberFailed.add('' + newRows[i].CampaignId + newRows[i].LeadId);
            }
            // 조회한 CampaignId·LeadId는 수정 불가 필드라 Id와 Status만 갱신한다.
            List<CampaignMember> changes = new List<CampaignMember>();
            for (CampaignMember m : oldRows) changes.add(new CampaignMember(Id = m.Id, Status = m.Status));
            saved = Database.update(changes, false);
            for (Integer i = 0; i < saved.size(); i++) {
                if (!saved[i].isSuccess()) memberFailed.add('' + oldRows[i].CampaignId + oldRows[i].LeadId);
            }
        }
        createTasks(live, memberFailed, campaignIds, leadIds);
    }

    static void createTasks(List<GTM_Integration_Run__c> live, Set<String> memberFailed, Set<Id> campaignIds, Set<Id> leadIds) {
        Map<String, String> existing = new Map<String, String>();
        for (GTM_Integration_Run__c prior : [SELECT Campaign__c, Lead__c, Task_Ref__c FROM GTM_Integration_Run__c
                WHERE Lead__c IN :leadIds AND Campaign__c IN :campaignIds AND Task_Ref__c != NULL]) {
            existing.put('' + prior.Campaign__c + prior.Lead__c, prior.Task_Ref__c);
        }
        Map<Id, Campaign> campaigns = new Map<Id, Campaign>([SELECT Name FROM Campaign WHERE Id IN :campaignIds]);
        Map<String, Task> tasks = new Map<String, Task>();
        for (GTM_Integration_Run__c run : live) {
            String key = '' + run.Campaign__c + run.Lead__c;
            if (memberFailed.contains(key) || existing.containsKey(key) || tasks.containsKey(key)) continue;
            tasks.put(key, new Task(
                WhoId = run.Lead__c, OwnerId = UserInfo.getUserId(), Priority = 'Normal',
                Subject = ('GTM 후속 연락 - ' + campaigns.get(run.Campaign__c).Name).left(255),
                ActivityDate = nextBusinessDay(Date.today()),
                Description = 'Campaign: ' + campaigns.get(run.Campaign__c).Name + '\nSource: ' + run.Source__c +
                    '\nRequest: ' + run.Request_Id__c + '\nRoute: KOREA_PRESALES (consent recorded)\n응답 목표: 다음 영업일'));
        }
        Map<String, String> taskErrors = new Map<String, String>();
        List<String> keys = new List<String>(tasks.keySet());
        if (failStage == 'TASK') {
            for (String key : keys) taskErrors.put(key, 'Injected task failure');
        } else {
            List<Database.SaveResult> saved = Database.insert(tasks.values(), false);
            for (Integer i = 0; i < saved.size(); i++) {
                if (!saved[i].isSuccess()) taskErrors.put(keys[i], saved[i].getErrors()[0].getMessage());
            }
        }
        for (GTM_Integration_Run__c run : live) {
            String key = '' + run.Campaign__c + run.Lead__c;
            if (memberFailed.contains(key)) {
                run.Last_Stage__c = 'MEMBER';
                stop(run, 'Failed', 'SAVE_FAILED', 'Campaign member was not saved');
            } else if (taskErrors.containsKey(key)) {
                run.Last_Stage__c = 'TASK';
                stop(run, 'Failed', 'SAVE_FAILED', taskErrors.get(key));
            } else {
                run.Last_Stage__c = 'DONE';
                run.Status__c = 'Succeeded';
                run.Task_Ref__c = existing.containsKey(key) ? existing.get(key) : (String) tasks.get(key).Id;
            }
        }
    }

    static void ensureMemberStatuses(Set<Id> campaignIds) {
        Map<Id, Set<String>> have = new Map<Id, Set<String>>();
        Map<Id, Integer> top = new Map<Id, Integer>();
        for (Id id : campaignIds) {
            have.put(id, new Set<String>());
            top.put(id, 2); // 기본 상태 두 개(1, 2)는 조회되지 않는 문맥(Apex 테스트)에서도 존재한다
        }
        for (CampaignMemberStatus s : [SELECT CampaignId, Label, SortOrder FROM CampaignMemberStatus WHERE CampaignId IN :campaignIds WITH SYSTEM_MODE]) {
            have.get(s.CampaignId).add(s.Label);
            top.put(s.CampaignId, Math.max(top.get(s.CampaignId), s.SortOrder));
        }
        List<CampaignMemberStatus> missing = new List<CampaignMemberStatus>();
        for (Id id : campaignIds) {
            Integer order = top.get(id);
            for (String label : new List<String>{ 'Registered', 'Attended' }) {
                if (!have.get(id).contains(label)) {
                    missing.add(new CampaignMemberStatus(CampaignId = id, Label = label, SortOrder = ++order, HasResponded = label == 'Attended'));
                }
            }
        }
        // Campaign 설정값 추가는 사용자의 객체 권한과 무관한 준비 작업이라 시스템 모드로 둔다.
        insert as system missing;
    }

    public static Date nextBusinessDay(Date from_x) {
        Date d = from_x.addDays(1);
        // 1900-01-07은 일요일
        while (Math.mod(Date.newInstance(1900, 1, 7).daysBetween(d), 7) == 0 || Math.mod(Date.newInstance(1900, 1, 7).daysBetween(d), 7) == 6) {
            d = d.addDays(1);
        }
        return d;
    }
}
