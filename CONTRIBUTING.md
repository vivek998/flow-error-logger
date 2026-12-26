# Contributing

Thanks for helping improve Flow Error Logger.

## Before opening an issue

- Search existing issues first.
- For bugs, include your Salesforce edition, API version, the Flow or Apex
  entry point involved, and the smallest reproduction you can share.
- Never include customer data, org IDs, credentials, or fault messages that
  contain personal or confidential information. Redact record IDs unless they
  are from a disposable Developer Edition org.

## Pull requests

1. Keep changes focused and explain the maintainer problem they solve.
2. Add or update Apex tests for behaviour changes. The logger's core promise
   is that it never throws, including for null, empty, bulk, and oversized
   inputs.
3. Validate the SFDX metadata in a sandbox, scratch org, or Developer Edition
   org before submitting.
4. Update `CHANGELOG.md` for user-visible changes.

## Maintenance

Flow Error Logger is maintained by its primary maintainer as a personal
open-source project. Issues are triaged for correctness, installability, and
security before feature requests. Security-sensitive reports should follow
`SECURITY.md` instead of a public issue.
