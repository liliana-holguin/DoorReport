Door Access Report Generator

A PowerShell script that cross-references badge/card access logs against a cardholder roster to produce daily door-access reports, broken out by department.

What It Does
Loads the cardholder roster (cardholder.ttx) and builds a lookup table mapping each person's name to their department ("Group").
Loads the access log (test.ttx) and finds every access event that falls within a configured time window (default: 12:00 AM – 9:00 AM).
Filters and deduplicates:
Skips anyone whose group is Unknown or Outside Contractors.
Keeps only the first event per person per day (later swipes by the same person on the same day are ignored).
Exports results to a master CSV plus five department-specific CSVs.
Input Files
File	Path	Purpose
Cardholder roster	I:\DNAFusion Test\cardholder.ttx	Maps names to departments
Access log	I:\DNAFusion Test\test.ttx	Raw door-swipe events
Cardholder file format

The script expects section headers like:

"Group: HR"
"Smith, John"    ...
"Doe, Jane"      ...
A line matching "Group: <name>" sets the current group for all names that follow.
Rows starting with "Name" are treated as cardholders and assigned to the current group.
Lines containing "ID", "Group:", "Unknown", or "Outside Contractors" are skipped when identifying names.
Names are normalized from "Last, First" to "Last,First" (comma with no trailing space) so they match the format used in the access log.
Access log format

Each row is expected to look like:

7/28/2026  6:45:12AM  "Front Door"  "Smith,John"  ...

Parsed as: Date, Time, Address (door name), Name.

Output Files

All reports are written to I:\DNAFusion Test\Door Reports\:

File	Contents
Door_Report.csv	All qualifying events (every department combined)
SystemOps_Linecrew_SubstationTech_Engineering_Metering_Door_Reports.csv	System Operators, lineCrew, Substation Techs, Engineering, Metering
Accounting_CSR_Warehouse_Door_Report.csv	Accounting, CSR, Warehouse
HR_Door_Report.csv	HR
IT_Door_Report.csv	IT
Executive_Door_Report.csv	Executive

Each CSV row includes: Date, Name, Time, Address, Group.

A summary of record counts per report is printed to the console in green after the export.

Configuration

These variables near the top of the script control behavior:

powershell
$cardholderFile = "I:\DNAFusion Test\cardholder.ttx"
$accessLogFile  = "I:\DNAFusion Test\test.ttx"
$startTime      = [DateTime]::Parse("12:00:00AM")
$endTime        = [DateTime]::Parse("9:00:00AM")
Change file paths if your .ttx files live elsewhere.
Change $startTime / $endTime to adjust the reporting window (e.g., "6:00:00PM" to "11:59:00PM" for an evening window).
Department groupings are hardcoded in the if / elseif block — edit the group name lists there if departments are renamed or reorganized.
Requirements
Windows PowerShell (or PowerShell Core on Windows) with access to the I:\ drive.
Read access to cardholder.ttx and test.ttx.
Write access to I:\DNAFusion Test\Door Reports\ (the folder must already exist — the script does not create it).
Notes / Gotchas
Same-day duplicate swipes are dropped — only the first event per person per day survives, using a Date|Name key.
Unmatched names (not found in the cardholder file) are labeled "Unknown" and excluded from all reports.
Name matching is exact and case-sensitive as parsed — mismatched formatting between the roster and access log (e.g., extra spaces, nicknames) will cause a person to fall into "Unknown".
The script overwrites the output CSVs on every run (Export-Csv without -Append).
Example Run
powershell
.\DoorReport.ps1

Console output:

Door Report: 42 records exported to Door_Report.csv
Operations: 18 records exported to SystemOps_Linecrew_SubstationTech_Engineering_Metering_Door_Reports.csv
Accounting: 9 records exported to Accounting_CSR_Warehouse_Door_Report.csv
HR: 5 records exported to HR_Door_Report.csv
IT: 6 records exported to IT_Door_Report.csv
Executive: 4 records exported to Executive_Door_Report.csv
