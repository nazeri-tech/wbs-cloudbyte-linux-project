# CloudByte Solutions: Linux SysAdmin Project

A Linux system administration project, built first on a local VM
and later deployed to AWS EC2. The scenario is CloudByte Solutions, a
fictional 12-person startup that needs a properly configured multi-user
Linux server: user accounts, group-based file access, automated backups,
log analysis, and system health reporting.

## Section 1: Server Foundations

Built the core of the server: four groups (`engineering`, `marketing`,
`operations`, `admins`), twelve user accounts, and a directory tree under
`/shared` with group-based access control.

### Groups and users

| Group | Members |
|---|---|
| `engineering` | alice, bob, carol, dave, morgan |
| `marketing` | emma, frank, grace |
| `operations` | henry, iris, jack, kate, leo |
| `admins` | kate, leo |

### Directory structure

| Path | Group | Mode |
|---|---|---|
| `/shared/engineering` | engineering | `770` |
| `/shared/marketing` | marketing | `770` |
| `/shared/operations` | operations | `770` |
| `/shared/company-docs` | admins | `775` |
| `/logs/reports` | admins | `775` |

### Verification

`01-verify-foundations.sh` checks the groups, users, directories and setup
log in one go. Run it on the VM with:

    # Track 1 (Vagrant): repo is mounted at /vagrant
    bash /vagrant/01-verify-foundations.sh

    # Track 2 (Lima): repo is mounted at /host inside the VM
    bash /host/01-verify-foundations.sh

## Section 2: File Management and Permissions

Hardened the team folders and added a shared dropbox. Setgid makes team
ownership reliable; the sticky bit makes the dropbox tamper-resistant.
A permissions test report records what was attempted and what happened.

### Updated directory modes

| Path | Owner:Group | Mode | What's special |
|---|---|---|---|
| `/shared/engineering` | `root:engineering` | `2770` | setgid set |
| `/shared/marketing` | `root:marketing` | `2770` | setgid set |
| `/shared/operations` | `root:operations` | `2770` | setgid set |
| `/shared/dropbox` | `root:admins` | `1773` | sticky bit; others can write but not list |

### Verification

`02-verify-permissions.sh` checks the team folders, the dropbox, the sample
files, and setgid propagation. Run it on the VM with:

    # Track 1 (Vagrant): repo is mounted at /vagrant
    bash /vagrant/02-verify-permissions.sh

    # Track 2 (Lima): repo is mounted at /host inside the VM
    bash /host/02-verify-permissions.sh

## Section 3: User Onboarding Automation

Automated new-hire onboarding with `scripts/03-onboard-user.sh`. The script
creates a user, sets a temporary password, adds them to a team group and
forces a password change on first login. It runs interactively or in
batch mode from a CSV file, and it is safe to re-run: existing users are
skipped. A dry-run mode previews what would happen without touching the
user database.

### Usage

| Command | What it does |
|---|---|
| `sudo bash scripts/onboard-user.sh` | Prompts for username, group and full name |
| `sudo bash scripts/onboard-user.sh --csv data/new-hires.csv` | Onboards every row of the CSV |
| `sudo bash scripts/onboard-user.sh --dry-run` | Prints what would be created, changes nothing |
| `sudo bash scripts/onboard-user.sh --csv FILE --dry-run` | Previews a whole batch (flags work in any order) |
| `sudo bash scripts/onboard-user.sh --help` | Prints the usage lines |

### CSV format

`data/new-hires.csv` has a header row and one row per new hire. The
columns map to the three arguments of `create_user`:

    username,group,fullname
    testuser1,engineering,Test User One
    testuser2,marketing,Test User Two
    testuser3,operations,Test User Three

### Behaviour

- **Missing group:** the row fails with an error, and the batch carries on.
- **Existing user:** the row is skipped with a `Skip:` message.
- **Temporary password:** set from the `TEMP_PASSWORD` constant, and `chage -d 0` forces a change at first login.
- **Root required:** the script exits with an error if not run via `sudo`.

### Exit codes

| Code | Meaning |
|---|---|
| `0` | Success (all rows created or skipped), or `--help` shown |
| `1` | Not run as root, or unknown argument |
| `3` | CSV file not found |
| `4` | CSV run finished, but at least one row failed |

### Verification

`03-verify-onboarding.sh` checks the onboarding results on the VM. Run it
with:

    # Track 1 (Vagrant): repo is mounted at /vagrant
    bash /vagrant/03-verify-onboarding.sh

    # Track 2 (Lima): repo is mounted at /host inside the VM
    bash /host/03-verify-onboarding.sh

## Section 4: Backup Automation

Built two scheduled scripts to keep the team folders backed up.
`scripts/backup-shared.sh` archives the whole `/shared` tree (excluding the
backup directory itself) into a date-stamped `.tar.gz` under
`/shared/backups`, with a `trap` that removes a partial archive if the
script is interrupted mid-run. `scripts/cleanup-backups.sh` prunes archives
older than seven days, with a `--preview` flag that lists what would go
without deleting anything. Root cron drives both.

### Schedule

| Script                       | Schedule    | Log file                         |
|------------------------------|-------------|----------------------------------|
| `scripts/backup-shared.sh`   | `0 2 * * *` | `/var/log/cloudbyte-backup.log`  |
| `scripts/cleanup-backups.sh` | `0 3 * * 0` | `/var/log/cloudbyte-cleanup.log` |

### Verification

`03-verify-backup.sh` walks the backup directory, both scripts, and the
crontab in one go and prints a ✅ or ❌ for each requirement. Run it on
the VM with:

    # Vagrant: repo is mounted at /vagrant
    bash /vagrant/04-verify-backup.sh

    # Lima: repo is mounted at /host inside the VM
    bash /host/04-verify-backup.sh

## Section 6: EC2 Deployment

Deployed the CloudByte server to a t3.micro Amazon Linux 2023 EC2 instance.
Rebuilt the four groups, the twelve users (kate and leo dual-grouped into
`admins`), and the full `/shared/` tree from scratch on the new host. Sent the
two existing docs and the three scripts across with `scp`, re-established the
backup and cleanup cron pipeline with EC2-absolute paths, and wrote a reflective
`differences-log.txt` recording what changed between the local VM and the cloud.

Files added this section:
- `06-verify-ec2.sh`: runs on EC2, checks the whole deployment from scratch.
- `data/cloudbyte-users.csv`: the twelve-staffer production roster.
- `docs/differences-log.txt`: local-VM-versus-EC2 reflection.

## Section 7: Log Analysis Tools

Built two log-analysis scripts on the EC2 server. `log-generator.sh` fabricates a
synthetic application log at `/logs/cloudbyte-app.log` with weighted severity
levels spread across the day. `analyse-logs.sh` summarises it into a timestamped
report under `/logs/reports/`: counts by severity, the busiest hour, and every
CRITICAL entry, using a `sort | uniq -c | sort -rn` pipeline. Scheduled the
analysis hourly via cron, and added `verify-logs.sh` to check the lot.