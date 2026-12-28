@IsTest
public class GTM_TestAccess {
    // API 68.0의 Apex DML/SOQL은 기본이 사용자 모드라 테스트 사용자에게도 권한 세트가 필요하다.
    public static void grantAdmin() {
        System.runAs(new User(Id = UserInfo.getUserId())) {
            List<PermissionSetAssignment> assignments = new List<PermissionSetAssignment>();
            for (PermissionSet p : [SELECT Id FROM PermissionSet WHERE Name IN ('GTM_Admin', 'GTM_Admin_CRM')
                                    AND Id NOT IN (SELECT PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId = :UserInfo.getUserId())]) {
                assignments.add(new PermissionSetAssignment(AssigneeId = UserInfo.getUserId(), PermissionSetId = p.Id));
            }
            insert assignments;
        }
    }
}
