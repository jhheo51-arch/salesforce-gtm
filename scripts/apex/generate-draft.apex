// 시드 브리프로 실제 Prompt Template 초안을 1건 생성한다. 발송하지 않으며 Draft는 사람 검토를 기다린다.
GTM_DraftService.Request r = new GTM_DraftService.Request();
r.briefId = [SELECT Id FROM GTM_Marketing_Brief__c WHERE CTA__c = '사전 질문 남기기' ORDER BY CreatedDate LIMIT 1].Id;
r.evalCaseId = 'DEMO';
GTM_DraftService.Result out = GTM_DraftService.generate(new List<GTM_DraftService.Request>{ r })[0];
System.debug('DRAFT ' + out.status + ' ' + out.message);
