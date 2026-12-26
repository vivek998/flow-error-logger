# Changelog

## v0.1.0 — 2026-12-25

First public release.

- `Flow_Error_Log__c` custom object (auto-numbered `ERR-{000000}`) with Source
  Type (Flow / Apex / API), Flow Name, Fault Element, Fault Message,
  Record Id and Running User fields, plus a "Recent Errors (30 days)" list view
  and a custom tab.
- `Log Flow Error` invocable Apex action (`FlowErrorLogger`) for Flow fault
  paths — pass `{!$Flow.FaultMessage}` and the failing element's name.
- `ErrorLogger` Apex utility for code: `log(...)` and `logException(...)`.
  Never throws, bulkified (200 requests = 1 DML), truncates oversized
  messages instead of failing.
- `Flow Error Logger Admin` permission set (object + field access, tab
  visible). Note: it deliberately carries no field permissions for the
  required Source Type field — Salesforce does not allow deploying field
  permissions for universally required fields, and access is implicit.
- Verified in a fresh Developer Edition org (API 62.0): clean deploy,
  6/6 unit tests passing, 90% / 100% code coverage, and an end-to-end
  fault-path smoke test that logged a real error record.
