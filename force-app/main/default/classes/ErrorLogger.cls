/**
 * ErrorLogger — core utility behind Flow Error Logger.
 *
 * One job: turn a Flow fault or an Apex exception into one Flow_Error_Log__c
 * row, and NEVER throw while doing it. A logger that throws inside a fault
 * path makes the original error worse, so every public method here catches
 * its own exceptions and swallows them (debug log only).
 */
public with sharing class ErrorLogger {

    @TestVisible
    private static final Integer MAX_MESSAGE_LENGTH = 32000;

    /**
     * Log a single error from Apex (e.g. from a catch block).
     * @param sourceType  'Apex', 'Flow' or 'API'
     * @param sourceName  Class or Flow API name where the error happened
     * @param element     Method / flow element context, may be null
     * @param message     Error message (exception message, fault message, ...)
     * @param recordId    Related record Id as text, may be null
     */
    public static void log(String sourceType, String sourceName, String element, String message, String recordId) {
        try {
            insertLogs(new List<Flow_Error_Log__c>{
                buildLog(sourceType, sourceName, element, message, recordId)
            });
        } catch (Exception e) {
            // Never throw from a logger.
            System.debug(LoggingLevel.ERROR, 'ErrorLogger.log failed quietly: ' + e.getMessage());
        }
    }

    /**
     * Log an exception directly — convenience overload for catch blocks:
     *   catch (Exception e) { ErrorLogger.logException('MyClass', e, recordId); }
     */
    public static void logException(String sourceName, Exception ex, String recordId) {
        if (ex == null) {
            return;
        }
        log('Apex', sourceName, 'Line ' + ex.getLineNumber(), ex.getMessage(), recordId);
    }

    /**
     * Build (but do not insert) a log record. Shared by the Flow invocable
     * action so bulk fault paths can insert once.
     */
    public static Flow_Error_Log__c buildLog(String sourceType, String sourceName, String element, String message, String recordId) {
        return new Flow_Error_Log__c(
            Source_Type__c   = String.isBlank(sourceType) ? 'Flow' : sourceType,
            Flow_Name__c     = truncate(sourceName, 255),
            Fault_Element__c = truncate(element, 255),
            Fault_Message__c = truncate(message, MAX_MESSAGE_LENGTH),
            Record_Id__c     = truncate(recordId, 18),
            Running_User__c  = UserInfo.getUserId()
        );
    }

    /**
     * Insert logs in one DML statement. Swallows every failure by design.
     */
    public static void insertLogs(List<Flow_Error_Log__c> logs) {
        try {
            if (logs == null || logs.isEmpty()) {
                return;
            }
            if (!Schema.sObjectType.Flow_Error_Log__c.isCreateable()) {
                System.debug(LoggingLevel.ERROR, 'ErrorLogger: user lacks create access to Flow_Error_Log__c; log skipped.');
                return;
            }
            insert logs;
        } catch (Exception e) {
            // Never throw from a logger — the caller is already in a fault path.
            System.debug(LoggingLevel.ERROR, 'ErrorLogger.insertLogs failed quietly: ' + e.getMessage());
        }
    }

    private static String truncate(String value, Integer maxLength) {
        if (value == null || value.length() <= maxLength) {
            return value;
        }
        return value.substring(0, maxLength);
    }
}
