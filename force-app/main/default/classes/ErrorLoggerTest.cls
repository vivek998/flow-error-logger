/**
 * Tests for Flow Error Logger.
 * The never-throw guarantee is tested as a first-class behaviour, not an
 * afterthought — it is the product's core promise.
 */
@IsTest
private class ErrorLoggerTest {

    @IsTest
    static void invocable_createsOneLog() {
        FlowErrorLogger.Request req = new FlowErrorLogger.Request();
        req.flowName = 'Update_Account_Risk';
        req.faultMessage = 'Test fault message';
        req.faultElement = 'Update_Records_1';

        Test.startTest();
        FlowErrorLogger.logFlowErrors(new List<FlowErrorLogger.Request>{ req });
        Test.stopTest();

        List<Flow_Error_Log__c> logs = [SELECT Source_Type__c, Flow_Name__c, Fault_Message__c, Fault_Element__c, Running_User__c
                                        FROM Flow_Error_Log__c];
        System.assertEquals(1, logs.size(), 'One log row expected');
        System.assertEquals('Flow', logs[0].Source_Type__c);
        System.assertEquals('Update_Account_Risk', logs[0].Flow_Name__c);
        System.assertEquals('Test fault message', logs[0].Fault_Message__c);
        System.assertEquals(UserInfo.getUserId(), logs[0].Running_User__c);
    }

    @IsTest
    static void invocable_bulkCreatesAllLogsInOneCall() {
        List<FlowErrorLogger.Request> requests = new List<FlowErrorLogger.Request>();
        for (Integer i = 0; i < 200; i++) {
            FlowErrorLogger.Request req = new FlowErrorLogger.Request();
            req.flowName = 'Bulk_Flow_' + i;
            req.faultMessage = 'Fault ' + i;
            requests.add(req);
        }

        Test.startTest();
        Integer dmlBefore = Limits.getDmlStatements();
        FlowErrorLogger.logFlowErrors(requests);
        Integer dmlUsed = Limits.getDmlStatements() - dmlBefore;
        Test.stopTest();

        System.assertEquals(200, [SELECT COUNT() FROM Flow_Error_Log__c], 'All 200 logs expected');
        System.assertEquals(1, dmlUsed, 'Bulk path must use exactly one DML statement');
    }

    @IsTest
    static void invocable_emptyAndNullDoNotThrow() {
        Test.startTest();
        FlowErrorLogger.logFlowErrors(null);
        FlowErrorLogger.logFlowErrors(new List<FlowErrorLogger.Request>());
        FlowErrorLogger.logFlowErrors(new List<FlowErrorLogger.Request>{ null });
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Flow_Error_Log__c], 'No logs expected');
    }

    @IsTest
    static void apexLog_writesRow() {
        Test.startTest();
        ErrorLogger.log('Apex', 'AccountService', 'recalculate', 'Something broke', null);
        Test.stopTest();

        Flow_Error_Log__c log = [SELECT Source_Type__c, Flow_Name__c, Fault_Element__c, Fault_Message__c
                                 FROM Flow_Error_Log__c LIMIT 1];
        System.assertEquals('Apex', log.Source_Type__c);
        System.assertEquals('AccountService', log.Flow_Name__c);
        System.assertEquals('recalculate', log.Fault_Element__c);
    }

    @IsTest
    static void logException_writesRowAndHandlesNull() {
        Test.startTest();
        try {
            Integer boom = 1 / 0;
        } catch (Exception e) {
            ErrorLogger.logException('MathService', e, null);
        }
        ErrorLogger.logException('MathService', null, null); // must not throw
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Flow_Error_Log__c], 'One log expected');
    }

    @IsTest
    static void oversizedMessage_isTruncatedNotAnError() {
        String huge = 'x'.repeat(40000);

        Test.startTest();
        ErrorLogger.log('Flow', 'Big_Flow', null, huge, null);
        Test.stopTest();

        Flow_Error_Log__c log = [SELECT Fault_Message__c FROM Flow_Error_Log__c LIMIT 1];
        System.assertEquals(32000, log.Fault_Message__c.length(), 'Message must be truncated to the safe length');
    }
}
