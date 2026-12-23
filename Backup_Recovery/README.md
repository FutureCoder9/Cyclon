# Backup and Recovery

RMAN backups of the Cyclon Oracle database, which runs in a Docker container. Performance tuning is covered separately in [SQL_Query_Optimization_Project](../SQL_Query_Optimization_Project/).

## Files

| File | Contents |
|------|----------|
| `docker_volume_fix_and_rman_steps.md` | The problem found (no persistent backup location), the fix, and the RMAN steps |
| `rman_full_backup_log.md` | Environment details and the RMAN output of a full database backup |
| `recovery_summary.md` | The recovery attempt: what was run, what happened, what is still open |
| `docker_container_snapshot.md` | A script that snapshots the container. This is not a database backup (see the warning inside) |

## What was done

1. **Found a problem.** The container was created without a volume mount, so RMAN had no persistent place to write backups and the backup failed on the missing directory `/backup/rman_backups`.
2. **Fixed it.** Recreated the container with a host folder mounted at `/backup/rman_backups`.
3. **Configured RMAN.** Control file autobackup on, backup format set.
4. **Ran a full database backup** with `BACKUP DATABASE`.
5. **Verified** that the backup files exist inside the container and on the host.
6. **Attempted a recovery.** See `recovery_summary.md`.

## Backup and snapshot are different things

RMAN is the database backup: it copies the database files in a consistent state and can restore them. `docker commit` and `docker export` only save the container's file system. They do not replace RMAN.
