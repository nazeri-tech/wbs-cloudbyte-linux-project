# CloudByte Solutions: Server Handbook

Runbook for the CloudByte Linux file server. Written for a new junior
sysadmin who needs to understand, operate and check the system without
anyone sitting next to them.

## Server overview

This is the shared file server for CloudByte Solutions, a 12-person
startup split across Engineering, Marketing and Operations. It gives
every team its own private folder, a company notice board, a shared
dropbox and a reports area, with access controlled by Linux groups
rather than per-user permissions. It was built on a local VM first and
later deployed to AWS EC2.

The server has grown in four steps: foundations (groups, users and the
`/shared` tree), permissions hardening (setgid team folders and a sticky
dropbox), automation (an onboarding script, nightly backups and weekly
cleanup) and this handbook.

*Rationale: group-based access means a new hire needs one group
membership, not a dozen permission edits.*

## Users and groups

CloudByte runs with twelve staff across three teams: Engineering,
Marketing, and Operations. <!-- Paste the original intro sentence from the course page here. -->

| Username | Full name | Group(s) | Department |
|---|---|---|---|
| alice | Alice Tan | engineering | Engineering |
| bob | Bob Patel | engineering | Engineering |
| carol | Carol O'Sullivan | engineering | Engineering |
| dave | Dave Yamamoto | engineering | Engineering |
| morgan | Morgan Park | engineering | Engineering |
| emma | Emma Kowalski | marketing | Marketing |
| frank | Frank Nguyen | marketing | Marketing |
| grace | Grace Okafor | marketing | Marketing |
| henry | Henry Mendez | operations | Operations |
| iris | Iris Brennan | operations | Operations |
| jack | Jack Hossain | operations | Operations |
| kate | Kate Reilly | operations, admins | Operations |
| leo | Leo Costa | operations, admins | Operations |

| Group | Members | Access |
|---|---|---|
| engineering | alice, bob, carol, dave | Read/write to `/shared/engineering` |
| marketing | emma, frank, grace | Read/write to `/shared/marketing` |
| operations | henry, iris, jack, kate, leo | Read/write to `/shared/operations` |
| admins | kate, leo | Write to `/shared/company-docs` and `/logs/reports`; read dropbox submissions |

<!-- Paste the original closing rationale line from the course page here. -->

## Server layout

Everything shared lives under `/shared/`. Team folders are private to
their group, the notice board is readable by everyone, and the dropbox
lets anyone submit files without being able to see or delete each
other's.

| Path | Owner:Group | Mode | Purpose |
|---|---|---|---|
| `/shared/engineering` | `root:engineering` | `2770` | Engineering team files (setgid) |
| `/shared/marketing` | `root:marketing` | `2770` | Marketing team files (setgid) |
| `/shared/operations` | `root:operations` | `2770` | Operations team files (setgid) |
| `/shared/company-docs` | `root:admins` | `775` | Company notice board, admin-writable |
| `/shared/dropbox` | `root:admins` | `1773` | Submissions (sticky; others write, not list) |
| `/shared/backups` | `root:admins` | `2770` | Nightly backup archives |
| `/logs/reports` | `root:admins` | `775` | Admin reports |

Log files for the automation live in `/var/log/`:
`cloudbyte-backup.log`, `cloudbyte-cleanup.log` and
`cloudbyte-onboarding.log` (the last only with `--log`).

*Rationale: setgid keeps team ownership consistent, and the sticky bit
stops one user deleting another's dropbox submissions.*

## Scripts inventory

All scripts live in `scripts/` and need root (`sudo`).

| Script | Purpose | Trigger |
|---|---|---|
| `onboard-user.sh` | Create a user, set a temporary password, add to a group, force a change at first login. Supports `--csv`, `--dry-run`, `--log`, `--help` | Manual |
| `backup-shared.sh` | Archive `/shared` (excluding `/shared/backups`) into a dated `.tar.gz`; removes a partial archive if interrupted | Cron, nightly |
| `cleanup-backups.sh` | Delete archives older than 7 days. Supports `--preview` and `--help` | Cron, weekly |
| `restore-backup.sh` | Interactive restore of a chosen archive into a safe directory; refuses `/shared` | Manual |

Exit codes for `onboard-user.sh`: `0` success or skipped, `1` not root or
bad argument, `3` CSV not found, `4` CSV ran but a row failed.

*Rationale: every script that changes the system has a safe mode
(`--dry-run`, `--preview` or a confirmation prompt), so mistakes are
cheap to catch.*

## Scheduled jobs

Both jobs live in root's crontab (`sudo crontab -l`). Cron uses the
system timezone, which is UTC on EC2.

| Schedule | Command | Log |
|---|---|---|
| `0 2 * * *` (daily, 02:00) | `/host/scripts/backup-shared.sh` | `/var/log/cloudbyte-backup.log` |
| `0 3 * * 0` (Sundays, 03:00) | `/host/scripts/cleanup-backups.sh` | `/var/log/cloudbyte-cleanup.log` |

Each entry ends with `>> LOGFILE 2>&1`, so errors land in the log too.
Entries use absolute paths because cron runs with a minimal
environment. Retention is 7 days.

To confirm cron fired, check three things: the new archive in
`/shared/backups/`, the log file, and `sudo journalctl -t CROND --since "2 minutes ago"`.

*Rationale: cleanup runs an hour after the backup on a different day so
the two jobs never overlap.*

## Common operations

| Task | Command |
|---|---|
| Onboard one user interactively | `sudo bash scripts/onboard-user.sh` |
| Preview a batch of new hires | `sudo bash scripts/onboard-user.sh --csv data/new-hires.csv --dry-run` |
| Onboard a batch with an audit trail | `sudo bash scripts/onboard-user.sh --csv data/new-hires.csv --log` |
| Run a backup now | `sudo bash scripts/backup-shared.sh` |
| List backups | `sudo ls -l /shared/backups/` |
| Preview what cleanup would delete | `sudo bash scripts/cleanup-backups.sh --preview` |
| Restore a backup safely | `sudo bash scripts/restore-backup.sh` |
| Check the scheduled jobs | `sudo crontab -l` |
| Read the latest backup log | `tail /var/log/cloudbyte-backup.log` |
| Check the OS and kernel | `hostnamectl` |

*Rationale: these are the tasks that come up weekly. Anything rarer
should be read from the script's `--help` output first.*

## Self-checks

Each section has a verifier that prints a pass or fail per check. Run
them after any change.

| Script | Confirms |
|---|---|
| `01-verify-foundations.sh` | Groups, users, directories and the setup log |
| `02-verify-permissions.sh` | Team folders, dropbox, sample files and setgid propagation |
| `03-verify-onboarding.sh` | Onboarding results |
| `04-verify-backups.sh` | Backup pipeline (placeholder name, replace with yours) |
| `06-verify-ec2.sh` | Users, groups, directories, docs, scripts, cron and differences-log |
| `07-verify-logs.sh` | both scripts present and runnable, a generated log carrying every severity, a report with all three sections, and the hourly cron entry |

Run them with `bash /host/<script>` (Lima) or `bash /vagrant/<script>`
(Vagrant).

*Rationale: an untested system is an assumption. The verifiers turn
"I think it works" into evidence.*
