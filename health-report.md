# Healthcheck / Health-Report / Report-Diff — Summary

This page summarizes findings from a codebase review and Q&A about the DSpace `healthcheck`, `health-report`, and `report-diff` scripts.

## Overview
- Both ~~healthcheck(obsolete script)~~ and `health-report` run the same set of checks configured by `healthcheck.checks` (dspace/config/modules/healthcheck.cfg).
- They invoke the same Check implementations (via Report.checks()) but have different entry points and features.

## Key classes / files
- ~~org.dspace.health.Report~~ (legacy standalone main)
- org.dspace.app.healthreport.HealthReport (DSpaceRunnable script)
- org.dspace.app.reportdiff.ReportDiff (DSpaceRunnable script to compare reports)
- dspace-api/src/main/resources/report-diff-fields.json (field labels and order used by report-diff)
- dspace/config/emails/healthcheck (email template used by both)

## Differences
- Entry:
  - ~~healthcheck(obsolete)~~ → org.dspace.health.Report (standalone main)
  - `health-report` → org.dspace.app.healthreport.HealthReport (script framework)
- Persistence:
  - `health-report` saves JSON to the DB in table `report_result` (entity: org.dspace.content.ReportResult), and can also send e-mai
  - ~~healthcheck(obsolete)~~ prints to stdout and can email; it does not persist to DB.
- Output:
  - Both show the same core check data (same Check.report output).
  - ~~healthcheck(obsolete)~~ supports `-v/--verbose` (passes verbose=true to ReportInfo) and formats text slightly differently.
  - `health-report` stores JSON, can write to a file (`-o`) and email, and records args + executor + last_modified.

## report-diff (how it works)
- Purpose: compares two stored `health-report` JSON snapshots and shows differences.
- Important files: ReportDiff.java and report-diff-fields.json (provides human labels & order for key metrics).
- Typical workflow:
  1. Run `dspace health-report` at least twice (different times).
  2. List available report dates: `dspace report-diff -d` (optionally `-l N` to limit)
  3. Compare two reports (defaults to last two when no dates provided):
     - `dspace report-diff`
     - Or specify dates: `dspace report-diff -f "yyyy-MM-dd HH:mm:ss.SSS" -t "yyyy-MM-dd HH:mm:ss.SSS"`
     - Scope to a single check: add `-c N` (index from health-report/healthcheck help)
     - Email diff: `-e user@example.org`
- Output: Executive Summary (key metrics with deltas), Detailed Change Log, full JSON-level diff.

## Database notes
- Primary table: `report_result` (entity org.dspace.content.ReportResult)
  - Columns: report_result_id, type, value (JSON), executor_id (FK to eperson), args, last_modified
- `health-report` sets `type = "healthcheck"` when saving reports.
- The `type` column is not restricted by enum; other scripts could use other types, but in this codebase only "healthcheck" is used.
- ReportDiff and helpers query the `report_result` table; ReportResultDAO supports findByLastModified and findByLastModifiedAndCheckType (matches `-c` via args LIKE "%-c: N%").

## Practical tips
- Use `health-report` when you want historical snapshots and diffing capabilities.
- Use ~~healthcheck(obsolete)~~ when you need an ad-hoc/legacy verbose run and direct stdout output.
- Date format for report-diff: `yyyy-MM-dd HH:mm:ss.SSS` (see DateFormatConstants)

## Example commands
- Show health-report help: `dspace health-report -h`
```
INFORMATION
This process creates a health report of your DSpace.
You can choose from these available options:
  -i, --info            Show help information
  -e, --email           Send report to specified email address
  -c, --check           Perform only specific check by index (0-5)
  -f, --for             Specify the last N days to consider
  -o, --output          Specify a file to save the report

If you want to execute only one check using -c, use check index:
   0. General Information
   1. Item summary
   2. User summary
   3. License summary
   4. Embargo check
   5. Metadata check
```

- Run report and save to DB: `dspace health-report`
- Run report for the "User summary" only: `dspace health-report -c 2`
- Show report dates: `dspace report-diff -d`
- Compare last two reports: `dspace report-diff`
- Compare specific dates: `dspace report-diff -f "2024-01-01 00:00:00.000" -t "2024-02-01 00:00:00.000" -c 1`

## Tests and integration
- Tests exist: ReportDiffIT and HealthReportIT demonstrate creating ReportResult rows and running report-diff.

---
Generated from an interactive analysis of the repository and follow-up Q&A.