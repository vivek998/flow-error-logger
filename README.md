# Flow Error Logger

**Stop losing Flow faults in someone's inbox.**

When a Flow faults, Salesforce emails the person who last edited it — if anyone
still reads that mailbox. When Apex fails, the error vanishes entirely. Flow Error
Logger writes every fault to a custom object your whole admin team can actually
look at.

![Status](https://img.shields.io/badge/status-v0.1.0-green)

## What it does

- **Flows:** drag one invocable action — **Log Flow Error** — onto any fault path.
  One row per fault: flow name, element, fault message, record Id, running user.
- **Apex:** one line in your catch block:
  ```apex
  catch (Exception e) { ErrorLogger.logException('AccountService', e, recordId); }
  ```
- **Admins:** a `Flow Error Log` tab, a "Recent Errors (30 days)" list view, and a
  ready-made permission set. No profile surgery.

## The one promise

**The logger never throws.** Every method catches its own failures and swallows
them quietly — a logger that throws inside a fault path would make the original
error worse. This behaviour is unit-tested, along with bulk inserts (200 fault
requests = 1 DML statement).

## Verified

Installed and tested in a fresh Developer Edition org (API 62.0):
**6/6 Apex tests pass**; code coverage **90%** (`ErrorLogger`) and
**100%** (`FlowErrorLogger`); a deliberately faulted flow produced a real
log record end-to-end via its fault path.

## Install (under 10 minutes)

1. Deploy the source (SFDX):
   ```bash
   sf project deploy start --source-dir force-app --target-org <your-org>
   ```
   _(An unlocked-package install link may follow in a later release; for
   v0.1.0 the source deploy above is the supported install path.)_
2. Assign the **Flow Error Logger Admin** permission set to admins and to the
   user context your flows run under.
3. In Flow Builder, add a fault connector from any element that can fault to an
   **Action → Log Flow Error**, passing `{!$Flow.FaultMessage}`.
4. Fault a flow in a sandbox. Check the **Flow Error Logs** tab. Done.

## Data model

`Flow_Error_Log__c` — Source Type (Flow/Apex/API), Flow/Class Name, Fault Element,
Fault Message, Record Id (text — any object, survives deletion), Running User.

## Roadmap

- **v0.2:** scheduled auto-purge of old logs, optional email alert digest
- **Later, if people ask:** platform-event capture, Slack alerts, LWC dashboard

Deliberately not in scope: replacing your APM/observability platform. This is the
simple 80% tool for teams who currently have nothing.

## Contributing / feedback

Issues and ideas welcome — see [CONTRIBUTING.md](CONTRIBUTING.md) for how to
report bugs safely and [SECURITY.md](SECURITY.md) for security reports.
Built and maintained as a personal open-source project — no affiliation with
any employer's products or roadmap.

## License

MIT — see [LICENSE](LICENSE).
