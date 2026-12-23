# Docker volume fix and RMAN backup steps

## Problem

The Oracle container was created without a volume mount. RMAN had no persistent place to store backup files, and the backup failed because the directory `/backup/rman_backups` did not exist. Without a backup location outside the container, recovery after a failure would be impossible.

## Fix: recreate the container with a volume mount

Run in PowerShell on the Docker host:

```powershell
# Save the existing container as an image
docker commit oracle-container oracle_cyclon_image

# Stop and remove the old container
docker stop oracle-container
docker rm oracle-container

# Create the new container with a host folder mounted for RMAN backups
docker run -d `
  -p 1521:1521 `
  -v C:\data\oracle_backups:/backup/rman_backups `
  --name oracle_cyclon_container `
  oracle_cyclon_image

# Verify the mount from inside the container
docker exec -it oracle_cyclon_container bash
ls -l /backup/rman_backups
```

## RMAN backup steps

Inside the container:

```bash
rman target /
```

```
# Back up the control file automatically, into the mounted folder
CONFIGURE CONTROLFILE AUTOBACKUP ON;
CONFIGURE CONTROLFILE AUTOBACKUP FORMAT FOR DEVICE TYPE DISK TO '/backup/rman_backups/%F';

# Full database backup
BACKUP DATABASE;
```

`BACKUP DATABASE PLUS ARCHIVELOG;` also works, but only when the database runs in ARCHIVELOG mode. Check with:

```sql
SELECT log_mode FROM v$database;
```

## Verify

```bash
ls -l /backup/rman_backups
```

The same files should be visible on the host in `C:\data\oracle_backups`.

## Optional tuning

```
CONFIGURE DEVICE TYPE DISK PARALLELISM 2;          -- two channels in parallel
BACKUP AS COMPRESSED BACKUPSET DATABASE;           -- smaller backup files
```

## Notes

- Make sure Docker is running and the container `oracle_cyclon_container` is started.
- Schedule the backup (cron or Windows Task Scheduler) instead of running it by hand.
- Copy backups to a second location, such as cloud storage. A backup on the same machine does not survive that machine failing.
