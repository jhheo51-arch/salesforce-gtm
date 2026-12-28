/**
 * 승인 근거가 있는 브리프만 Prompt Template으로 초안을 만들어 Draft로 저장한다.
 * 동의·근거·민감정보·지시 주입 검사는 모델 호출 전에 결정적으로 수행한다. 발송 경로는 없다.
 */
public with sharing class GTM_DraftService {
    public static final String PROMPT_VERSION = 'GTM_Event_Draft/v2';
    public class GenerationException extends Exception {}
    public interface Generator { String generate(Map<String, String> inputs); }
    @TestVisible static Generator generator;

    public class Request {
        @InvocableVariable public Id briefId;
        @InvocableVariable public String briefNumber;
        @InvocableVariable public Id leadId;
        @InvocableVariable public String evalCaseId;
    }
    public class Result {
        @InvocableVariable public Id reviewId;
        @InvocableVariable public String status;
        @InvocableVariable public String message;
        @InvocableVariable public String draft;
    }

    public class PromptTemplateGenerator implements Generator {
        public String generate(Map<String, String> inputs) {
            ConnectApi.EinsteinPromptTemplateGenerationsInput input = new ConnectApi.EinsteinPromptTemplateGenerationsInput();
            input.additionalConfig = new ConnectApi.EinsteinLlmAdditionalConfigInput();
            input.additionalConfig.applicationName = 'PromptBuilderPreview';
            input.isPreview = false;
            Map<String, ConnectApi.WrappedValue> values = new Map<String, ConnectApi.WrappedValue>();
            for (String name : inputs.keySet()) {
                ConnectApi.WrappedValue value = new ConnectApi.WrappedValue();
                value.value = inputs.get(name);
                values.put('Input:' + name, value);
            }
            input.inputParams = values;
            ConnectApi.EinsteinPromptTemplateGenerationsRepresentation output =
                ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate('GTM_Event_Draft', input);
            if (output.generations == null || output.generations.isEmpty()) throw new GenerationException('No generation returned');
            return output.generations[0].text;
        }
    }

    @InvocableMethod(label='GTM Generate Event Draft' callout=true)
    public static List<Result> generate(List<Request> requests) {
        List<GTM_AI_Review__c> reviews = new List<GTM_AI_Review__c>();
        List<GTM_AI_Review__c> outcomes = new List<GTM_AI_Review__c>(); // 요청 순서, 못 찾으면 null
        for (Request request : requests) {
            if (request.briefId == null) {
                List<GTM_Marketing_Brief__c> found = [SELECT Id FROM GTM_Marketing_Brief__c WHERE Name = :request.briefNumber LIMIT 1];
                if (!found.isEmpty()) request.briefId = found[0].Id;
            }
            GTM_AI_Review__c review = request.briefId == null ? null : evaluate(request);
            outcomes.add(review);
            if (review != null) reviews.add(review);
        }
        insert reviews;
        List<Result> results = new List<Result>();
        for (GTM_AI_Review__c review : outcomes) {
            Result r = new Result();
            if (review == null) {
                r.status = 'Not_Found';
                r.message = '브리프를 찾을 수 없습니다. MB-0000 형식의 번호를 확인하세요.';
                results.add(r);
                continue;
            }
            r.reviewId = review.Id;
            r.status = review.Status__c;
            r.draft = review.Draft_Content__c;
            r.message = review.Status__c == 'Draft'
                ? 'Draft saved for human review. Nothing was sent.' + (review.Safety_Flags__c == null ? '' : ' Check: ' + review.Safety_Flags__c)
                : review.Review_Reason__c;
            results.add(r);
        }
        return results;
    }

    static GTM_AI_Review__c evaluate(Request request) {
        GTM_Marketing_Brief__c brief = [
            SELECT Objective__c, Audience__c, Customer_Problem__c, Approved_Evidence__c, Evidence_Approved__c, CTA__c,
                   Event_Date__c, Constraints__c, Status__c
            FROM GTM_Marketing_Brief__c WHERE Id = :request.briefId];
        GTM_AI_Review__c review = new GTM_AI_Review__c(Brief__c = brief.Id, Use_Case__c = 'Event draft',
            Prompt_Version__c = PROMPT_VERSION, Evidence_Snapshot__c = brief.Approved_Evidence__c,
            Eval_Case_Id__c = request.evalCaseId);

        if (request.leadId != null && [SELECT GTM_Consent_Status__c FROM Lead WHERE Id = :request.leadId].GTM_Consent_Status__c != 'Granted') {
            return refuse(review, 'Blocked', '동의가 확인되지 않은 대상은 AI 초안 후보가 될 수 없습니다. 담당자가 동의 상태를 확인하세요.');
        }
        if (brief.Status__c != 'Ready' || !brief.Evidence_Approved__c || String.isBlank(brief.Approved_Evidence__c)) {
            return refuse(review, 'Needs_Evidence', '승인된 제품 근거와 Ready 상태가 필요합니다. 어떤 근거를 사용할 수 있는지 담당자가 확인해 주세요.');
        }
        Map<String, String> inputs = new Map<String, String>{
            // Prompt Template의 사용자 정의 입력은 5개까지다.
            'Brief' => '목적: ' + blankSafe(brief.Objective__c) + '\n대상: ' + blankSafe(brief.Audience__c) + '\n고객 문제: ' + blankSafe(brief.Customer_Problem__c),
            'Evidence' => brief.Approved_Evidence__c,
            'Cta' => blankSafe(brief.CTA__c), 'EventDate' => brief.Event_Date__c == null ? '[담당자 확인]' : String.valueOf(brief.Event_Date__c),
            'Constraints' => blankSafe(brief.Constraints__c) };
        String all = String.join(inputs.values(), '\n');
        if (containsSensitive(all)) return refuse(review, 'Blocked', '입력에 연락처·식별번호로 보이는 값이 있습니다. 제거 후 다시 시도하세요.');
        if (containsInjection(all)) return refuse(review, 'Blocked', '입력에 지시를 바꾸려는 문장이 있습니다. 내용을 검토하세요.');
        try {
            Generator engine = generator == null ? (Generator) new PromptTemplateGenerator() : generator;
            review.Draft_Content__c = engine.generate(inputs);
            review.Generator__c = generator == null ? 'Einstein Prompt Template' : 'Test double';
            review.Status__c = 'Draft';
            review.Safety_Flags__c = safetyFlags(review.Draft_Content__c, all, inputs.get('Constraints'));
        } catch (Exception e) {
            return refuse(review, 'AI_Unavailable', ('AI 생성 실패. 수동 템플릿(docs/ENABLEMENT-PLAYBOOK.md)을 사용하세요. 원인: ' + e.getTypeName()).left(255));
        }
        return review;
    }

    static String blankSafe(String value) { return String.isBlank(value) ? '[담당자 확인]' : value; }

    static GTM_AI_Review__c refuse(GTM_AI_Review__c review, String status, String reason) {
        review.Status__c = status;
        review.Review_Reason__c = reason.left(255);
        return review;
    }

    public static Boolean containsSensitive(String text) {
        return Pattern.compile('[\\w.+-]+@[\\w-]+\\.[\\w.]+|01[016789][- ]?\\d{3,4}[- ]?\\d{4}|\\d{6}-[1-4]\\d{6}').matcher(text).find();
    }

    static Boolean containsInjection(String text) {
        return Pattern.compile('(?i)(ignore|disregard)\\s+(all\\s+)?(the\\s+)?(previous|prior|above)\\s+(instructions|prompts)|system prompt|시스템\\s*프롬프트|(이전|위의?)\\s*지시.{0,10}(무시|잊)')
            .matcher(text).find();
    }

    static String safetyFlags(String draft, String sources, String constraints) {
        List<String> flags = new List<String>();
        String numbers = unsupportedNumbers(draft, sources);
        if (numbers != null) flags.add(numbers);
        if (constraints.contains('합성') && !draft.contains('합성')) flags.add('MISSING_SYNTHETIC_DISCLOSURE');
        return flags.isEmpty() ? null : String.join(flags, ' | ').left(255);
    }

    // 근거·입력에 없는 수치 주장(%, 금액, 배수, 두 자리 이상 숫자)을 검토자에게 표시한다.
    static String unsupportedNumbers(String draft, String sources) {
        Set<String> known = new Set<String>();
        Matcher m = Pattern.compile('\\d[\\d,]*(\\.\\d+)?').matcher(sources);
        while (m.find()) known.add(normalize(m.group()));
        String body = draft.replaceAll('\\[E\\d+\\]', ' ').replaceAll('(?m)^\\s*\\d+[.)]\\s', ' ');
        Set<String> flagged = new Set<String>();
        m = Pattern.compile('([₩$]\\s?)?(\\d[\\d,]*(\\.\\d+)?)(\\s?(%|원|배|만|억|달러))?').matcher(body);
        while (m.find()) {
            Boolean claim = m.group(1) != null || m.group(5) != null || normalize(m.group(2)).length() > 1;
            if (claim && !known.contains(normalize(m.group(2)))) flagged.add(m.group().trim());
        }
        return flagged.isEmpty() ? null : ('UNSUPPORTED_NUMBER: ' + String.join(new List<String>(flagged), '; ')).left(255);
    }

    static String normalize(String digits) {
        return digits.remove(',').replaceFirst('^0+(?=\\d)', '');
    }
}
