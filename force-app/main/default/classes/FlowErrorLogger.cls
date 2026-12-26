/**
 * FlowErrorLogger — invocable action for Flow fault paths.
 *
 * Admin usage: on any element that can fault, draw the FAULT connector to an
 * Action element of type "Log Flow Error" and pass:
 *   Flow Name     — the Flow's API name (hardcode it per flow, or use
 *                   {!$Flow.CurrentFlow} style variables where available)
 *   Fault Message — {!$Flow.FaultMessage}
 *   Record Id     — the record the flow was processing (optional)
 *   Fault Element — the element name you are wiring from (optional)
 *
 * The action creates one Flow_Error_Log__c row per request and never throws,
 * so the user still sees the original fault behaviour of the flow itself.
 */
public with sharing class FlowErrorLogger {

    public class Request {
        @InvocableVariable(label='Flow Name' description='API name of the flow that faulted' required=true)
        public String flowName;

        @InvocableVariable(label='Fault Message' description='Pass {!$Flow.FaultMessage}' required=true)
        public String faultMessage;

        @InvocableVariable(label='Record Id' description='Id of the record being processed, if any')
        public String recordId;

        @InvocableVariable(label='Fault Element' description='Name of the element that faulted, if known')
        public String faultElement;
    }

    @InvocableMethod(label='Log Flow Error'
                     description='Writes one Flow Error Log record per request. Drag onto a Flow fault path.'
                     category='Error Logging')
    public static void logFlowErrors(List<Request> requests) {
        if (requests == null || requests.isEmpty()) {
            return;
        }
        List<Flow_Error_Log__c> logs = new List<Flow_Error_Log__c>();
        for (Request req : requests) {
            if (req == null) {
                continue;
            }
            logs.add(ErrorLogger.buildLog(
                'Flow',
                req.flowName,
                req.faultElement,
                req.faultMessage,
                req.recordId
            ));
        }
        // Single bulk insert; ErrorLogger.insertLogs never throws.
        ErrorLogger.insertLogs(logs);
    }
}
