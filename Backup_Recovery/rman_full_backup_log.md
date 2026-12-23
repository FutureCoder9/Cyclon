# Full database backup with RMAN

## Environment

| Item | Value |
|------|-------|
| Container name | oracle-container |
| Database | Oracle Database 23ai Free, version 23.6.0.24.10 (database name FREE, DBID 1459905065) |
| Client | SQL Developer, connection name Cyclon |
| Backup tool | RMAN (Recovery Manager) |
| Backup type | Full database backup |

## Backup location

- First run, before the volume fix: the default location inside the container, `/opt/oracle/product/23ai/dbhomeFree/dbs/`
- After the fix: `/backup/rman_backups`, mounted from `C:\data\oracle_backups` on the host. See `docker_volume_fix_and_rman_steps.md`.

## What the backup contains

- Datafile backups
- Control file autobackup
- SPFILE autobackup

## Commands

```bash
docker exec -it oracle-container bash
rman target /
```

```
RMAN> backup database;
```

## RMAN output (excerpt)

```
PS C:\Users\Hp> docker exec -it oracle-container bash
bash-4.4$ rman target / as sysdba

Recovery Manager: Release 23.0.0.0.0 - Production on Tue Feb 25 09:02:50 2025
Version 23.6.0.24.10

connected to target database: FREE (DBID=1459905065)

RMAN> backup database;
Starting backup at 25-FEB-25
using target database control file instead of recovery catalog
allocated channel: ORA_DISK_1

Starting Control File and SPFILE Autobackup at 25-FEB-25
piece handle=/tmp/c-1459905065-20250225-00 comment=NONE
Finished Control File and SPFILE Autobackup at 25-FEB-25
```

## Check the backup

List what RMAN has recorded:

```
RMAN> LIST BACKUP SUMMARY;
```
