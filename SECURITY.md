# Security Policy

## Supported versions

The latest release on the `main` branch is supported with security fixes.

## Reporting a vulnerability

Please do not open a public issue containing exploit details, credentials,
org IDs, customer data, or unredacted fault messages.

Use GitHub's private vulnerability reporting for this repository if it is
available. Include the affected version, impact, and a minimal reproduction
using synthetic data from a disposable org.

## Security notes for adopters

- Fault messages can contain record data. Grant the
  `Flow Error Logger Admin` permission set only to users who should see
  operational error details.
- Review retention for `Flow_Error_Log__c` records in your org. Scheduled
  auto-purge is on the roadmap; until then, delete old logs according to your
  organisation's data-retention policy.
- The logger intentionally swallows its own failures so it never masks the
  original Flow or Apex error.
