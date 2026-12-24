# Problem Statement 2: Scripting

## Linux Automation Scripts using Bash

## Objective

The objective of this assignment was to develop Bash scripts to automate common Linux administration tasks. From the given problem statements, I selected the following two tasks:

1. System Health Monitoring
2. Automated Backup Solution

I focused on developing simple, reusable scripts that can be easily understood, configured, and maintained by different teams.

## Technologies and Tools Used

- Linux (Ubuntu)
- Bash Shell Scripting
- AWS CLI
- Amazon S3
- Cron
- Git and GitHub

## Project Structure

```text
linux-automation-scripts/
├── system-health-monitoring/
│   └── system_health.sh
├── automated-backup/
│   └── backup.sh
├── .gitignore
└── README.md
```

---

# Task 1: System Health Monitoring

## Problem Statement

Develop a script that monitors the health of a Linux system. It should check CPU usage, memory usage, disk space, and running processes. If any of these metrics exceed predefined thresholds, the script should send an alert to the console or a log file.

## My Approach

To solve this problem, I developed a Bash script named `system_health.sh`.

I divided the task into four monitoring categories:

- CPU utilization
- Memory utilization
- Disk utilization
- Running processes

I used standard Linux commands to collect these metrics and conditional statements to determine whether the system was operating within the configured limits.

Instead of hardcoding threshold values throughout the script, I used configurable variables so that the script could be reused by different teams without changing the main logic.

## Step 1: Collecting System Metrics

I used the following Linux commands to collect the required information.

| Metric | Command | Purpose |
|---|---|---|
| CPU | `top` | Collect CPU utilization |
| Memory | `free` | Collect memory utilization |
| Disk | `df` | Collect filesystem utilization |
| Processes | `ps` | Collect running processes |
| Process count | `wc` | Count processes |
| Data filtering | `awk` | Extract required values |

I stored the collected values in Bash variables so that they could be compared against the configured thresholds.

## Step 2: Configuring Threshold Values

I defined the following default thresholds:

| Resource | Threshold |
|---|---|
| CPU Usage | 80% |
| Memory Usage | 80% |
| Disk Usage | 80% |
| Total Processes | 500 |

I used environment variables with default values to make these thresholds configurable.

For example:

```bash
CPU_LIMIT=${CPU_LIMIT:-80}
MEMORY_LIMIT=${MEMORY_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROCESS_LIMIT=${PROCESS_LIMIT:-500}
```

This approach allows other teams to use their own thresholds without modifying the script.

## Step 3: Implementing Alerting Logic

I used Bash `if-else` conditions to compare each collected metric with its corresponding threshold.

If the metric exceeded the threshold, the script generated an alert. Otherwise, it displayed the status as Normal.

Example:

```bash
if [ "$CPU" -gt "$CPU_LIMIT" ]; then
    echo "ALERT: CPU usage exceeded threshold!"
else
    echo "STATUS: Normal"
fi
```

I followed the same approach for memory, disk, and running processes.

## Step 4: Configuring Logging

Initially, the script displayed its output on the terminal.

I added log file configuration inside the script so that both normal system health information and alerts could be stored for future reference.

I used `tee` to display the output on the console and append it to a log file at the same time.

```bash
LOG_FILE="${LOG_FILE:-$HOME/system_health.log}"

touch "$LOG_FILE"
exec > >(tee -a "$LOG_FILE") 2>&1
```

I also added blank lines between each monitoring category to improve readability in both the terminal and log file.

## Step 5: Executing the Script

I provided execution permission using:

```bash
chmod +x system_health.sh
```

I executed the script using:

```bash
./system_health.sh
```

### Sample Output

```text
CPU Usage: 3%
STATUS: Normal

Memory Usage: 37%
STATUS: Normal

Disk Usage: 22%
STATUS: Normal

Total Processes: 161
STATUS: Normal
```

### Example of Threshold Breach

```text
CPU Usage: 85%
ALERT: CPU usage exceeded threshold!

Memory Usage: 37%
STATUS: Normal

Disk Usage: 22%
STATUS: Normal

Total Processes: 161
STATUS: Normal
```

The above alert example illustrates how the script reports a threshold breach.

## Step 6: Testing Alerting Functionality

To test the alerting logic without waiting for actual resource utilization to increase, I used lower threshold values during testing.

Example:

```bash
CPU_LIMIT=1 MEMORY_LIMIT=1 DISK_LIMIT=1 ./system_health.sh
```

This approach can be used to verify whether the script generates alerts when the configured thresholds are exceeded.

## Step 7: Automating Monitoring Using Cron

I used Cron to automate script execution instead of running the script manually every time.

I opened the Cron configuration using:

```bash
crontab -e
```

Example Cron configuration:

```cron
* * * * * /home/ubuntu/shell_scripts/system-health-monitoring/system_health.sh
```

This configuration executes the script every minute.

I verified the Cron configuration using:

```bash
crontab -l
```

## Step 8: Monitoring Log Files

To monitor system health continuously through the generated logs, I used:

```bash
tail -f ~/system_health.log
```

To filter only alert messages:

```bash
grep "ALERT" ~/system_health.log
```

## Reusability

The script supports configurable threshold values and log file locations.

For example:

```bash
CPU_LIMIT=70 MEMORY_LIMIT=75 DISK_LIMIT=85 \
LOG_FILE=/tmp/team_health.log \
./system_health.sh
```

This allows different teams to use the same script according to their monitoring requirements.

## Result

I developed a reusable Linux system health monitoring script that collects system metrics, compares them against configured thresholds, generates alerts, and maintains monitoring logs. Cron can be used to execute the script automatically at regular intervals.

---

# Task 2: Automated Backup Solution

## Problem Statement

Write a script to automate the backup of a specified directory to a remote server or a cloud storage solution. The script should provide a report on the success or failure of the backup operation.

## My Approach

To solve this problem, I developed a Bash script named `backup.sh`.

For remote backup storage, I selected Amazon S3 because it provides centralized cloud object storage and can be accessed using AWS CLI.

I divided the backup process into the following steps:

1. Configure the source and destination directories.
2. Validate the source directory.
3. Create a timestamped backup archive.
4. Compress the source directory.
5. Upload the compressed archive to Amazon S3.
6. Check whether the upload succeeded or failed.
7. Generate a backup report.
8. Maintain backup logs.
9. Schedule automatic backup execution.

## Step 1: Configuring Backup Variables

I defined configurable variables for the source directory, local backup directory, and S3 destination.

```bash
SOURCE_DIR="${SOURCE_DIR:-$HOME/data}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
S3_BUCKET="${S3_BUCKET:-s3://your-backup-bucket}"
```

Using these variables makes the script reusable for different applications, directories, and teams.

## Step 2: Generating a Timestamped Backup File

I used the Linux `date` command to generate a unique timestamp for each backup.

```bash
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="backup_$DATE.tar.gz"
```

Example backup filename:

```text
backup_2026-12-25_01-30-00.tar.gz
```

This naming approach helps identify when a backup was created and reduces the chance of overwriting previous backups.

## Step 3: Validating the Source Directory

Before starting the backup, I added a condition to check whether the specified source directory exists.

```bash
if [ ! -d "$SOURCE_DIR" ]; then
    echo "STATUS: FAILURE"
    echo "ERROR: Source directory does not exist!"
    exit 1
fi
```

If the directory does not exist, the script stops and reports the failure instead of continuing with an invalid source.

## Step 4: Compressing the Directory

I used the Linux `tar` command to create a compressed archive of the source directory.

```bash
tar -czf "$BACKUP_DIR/$BACKUP_FILE" -C "$SOURCE_DIR" .
```

The compressed archive is stored temporarily in the local backup directory before being uploaded to S3.

| Option | Description |
|---|---|
| `-c` | Create an archive |
| `-z` | Compress using gzip |
| `-f` | Specify the archive filename |
| `-C` | Change to the source directory |

## Step 5: Uploading the Backup to Amazon S3

I used AWS CLI to upload the compressed backup archive to the configured S3 bucket.

```bash
aws s3 cp "$BACKUP_DIR/$BACKUP_FILE" \
    "$S3_BUCKET/$BACKUP_FILE"
```

This command copies the local archive to the remote S3 storage location.

## Step 6: Checking Backup Success or Failure

To determine whether the backup upload was successful, I used the Bash exit status variable `$?`.

An exit status of `0` indicates successful command execution, while a non-zero exit status indicates failure.

```bash
if [ $? -eq 0 ]; then
    echo "Upload: SUCCESS"
    echo "STATUS: SUCCESS"
    echo "Backup completed successfully!"
else
    echo "Upload: FAILED"
    echo "STATUS: FAILURE"
    echo "ALERT: Backup upload failed!"
    exit 1
fi
```

This allows the script to automatically generate a report based on the actual upload result.

## Step 7: Managing Local Backup Files

After a successful upload, I configured the script to remove the temporary local backup archive.

```bash
rm -f "$BACKUP_DIR/$BACKUP_FILE"
```

This helps reduce unnecessary local disk usage.

If the upload fails, the local archive is retained so that it remains available for recovery or troubleshooting.

## Step 8: Configuring Backup Logging

I configured a separate log file for backup operations.

```bash
LOG_FILE="${LOG_FILE:-$HOME/backup.log}"

touch "$LOG_FILE"
exec > >(tee -a "$LOG_FILE") 2>&1
```

The backup report includes:

- Execution date and time
- Source directory
- S3 destination
- Backup filename
- Compression status
- Upload status
- Success or failure messages

## Step 9: Executing the Backup Script

I provided execution permission using:

```bash
chmod +x backup.sh
```

The script can be executed with a specified source directory and S3 bucket:

```bash
SOURCE_DIR="$HOME/backup-test-data" \
S3_BUCKET="s3://your-actual-bucket-name" \
./backup.sh
```

The destination bucket must exist and the AWS credentials must have the required upload permissions.

### Example Successful Backup Report

```text
==================================
Automated Backup Report
Date: Fri Dec 25 01:30:00 IST 2026
Source: /home/ubuntu/backup-test-data
Destination: s3://your-actual-bucket-name

Compression: SUCCESS
Backup File: backup_2026-12-25_01-30-00.tar.gz

Upload: SUCCESS
STATUS: SUCCESS
Backup completed successfully!

==================================
```

### Example Failed Backup Report

```text
Compression: SUCCESS
Backup File: backup_2026-12-25_01-35-00.tar.gz

Upload: FAILED
STATUS: FAILURE
ALERT: Backup upload failed!
Local backup retained for recovery.
```

## Step 10: Verifying the Backup in S3

To verify whether the backup archive is available in the S3 bucket, I used the following AWS CLI command:

```bash
aws s3 ls s3://your-actual-bucket-name/
```

This command lists the objects stored in the specified bucket.

## Step 11: Backup Restoration

To understand how the backup can be restored, I prepared the following restoration procedure.

Create a restoration directory:

```bash
mkdir -p ~/restore-test
```

Download the backup archive:

```bash
aws s3 cp \
s3://your-actual-bucket-name/backup_2026-12-25_01-30-00.tar.gz \
~/restore-test/
```

Extract the backup:

```bash
tar -xzf ~/restore-test/backup_2026-12-25_01-30-00.tar.gz \
-C ~/restore-test/
```

Verify the restored files:

```bash
ls -l ~/restore-test
```

## Step 12: Automating Backup Using Cron

To automate the backup process, I used the Cron scheduler.

Open the Cron configuration:

```bash
crontab -e
```

Example Cron configuration:

```cron
0 2 * * * SOURCE_DIR=/home/ubuntu/backup-test-data S3_BUCKET=s3://your-actual-bucket-name /home/ubuntu/shell_scripts/automated-backup/backup.sh
```

This configuration schedules the backup every day at 2:00 AM according to the server's local time.

Verify the Cron configuration:

```bash
crontab -l
```

## Step 13: Monitoring Backup Logs

To view the backup execution history:

```bash
cat ~/backup.log
```

To monitor logs in real time:

```bash
tail -f ~/backup.log
```

To check successful backups:

```bash
grep "STATUS: SUCCESS" ~/backup.log
```

To check failed backups:

```bash
grep "STATUS: FAILURE" ~/backup.log
```

## Reusability

The backup script supports configurable source directories, temporary backup locations, S3 destinations, and log files.

This allows different teams to use the same script without modifying the main backup logic.

For example:

```bash
SOURCE_DIR="/opt/application" \
S3_BUCKET="s3://team-application-backups" \
./backup.sh
```

## Result

I developed a reusable Bash backup solution designed to compress a specified directory, upload the archive to Amazon S3, report success or failure, and maintain backup logs. The script can be scheduled using Cron for automated daily backups.

---

# Comparison of Both Scripts

| Feature | System Health Monitoring | Automated Backup |
|---|---|---|
| Language | Bash | Bash |
| Main purpose | Monitor system resources | Back up directories |
| Linux commands | top, free, df, ps | tar |
| Cloud service | Not required | AWS S3 |
| AWS CLI | Not required | Used for upload |
| Validation | Threshold comparison | Command exit status |
| Success status | Normal | SUCCESS |
| Failure status | ALERT | FAILURE |
| Logging | system_health.log | backup.log |
| Automation | Cron | Cron |
| Scheduling | Every minute | Daily |
| Reusable | Yes | Yes |

# Key Concepts Learned

Through this assignment, I worked with the following Linux and Bash scripting concepts:

- Variables and environment variables
- Command substitution
- Conditional statements
- Exit status handling
- Linux system monitoring commands
- File and directory validation
- File compression and archiving
- AWS CLI and Amazon S3 integration
- Standard output and logging
- Automated task scheduling using Cron
- Git and GitHub version control

# Conclusion

Through this assignment, I developed two reusable Bash automation scripts for Linux system administration.

The System Health Monitoring script focuses on monitoring system resources and generating alerts when configured thresholds are exceeded.

The Automated Backup Solution focuses on compressing a specified directory, transferring the backup to cloud storage, and reporting the success or failure of the operation.

Both scripts were designed with simple logic, configurable variables, logging, and support for automated execution using Cron. The main focus of my implementation was simplicity, reusability, readability, and ease of maintenance.

## Scope for Future Improvements

- Email and Slack alert notifications
- Log rotation
- Backup retention policies
- Automatic retry mechanisms
- Backup integrity verification
- Encryption and enhanced security
- Monitoring dashboards
