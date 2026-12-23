# Recovery attempt

## Objective

Recover the Oracle database with RMAN after errors when opening the database.

## Steps taken

1. **Backed up the control file** first, so there was a way back if the control file was damaged or lost.
2. **Connected to RMAN** with `rman target /`.
3. **Ran the recovery.**
   - `RECOVER DATABASE USING BACKUP CONTROLFILE;` gave a syntax error. That clause belongs to the SQL*Plus command `RECOVER DATABASE`, not to RMAN.
   - `RECOVER DATABASE;` in RMAN completed, and media recovery finished.
4. **Opened the database.** `ALTER DATABASE OPEN;` returned `ORA-01531: a database already open by the instance`, which means the database was already open and nothing else was needed.
5. **Checked the data.** `SELECT * FROM USERS;` failed because the table `USERS` did not exist. Other tables were found.

## Result

The database is open and running, but the expected table `USERS` is missing. **The recovery is not complete.**

## Open question

Why is `USERS` missing? Possible causes to check:

- The schema was never created in this database instance.
- The table is in a different schema from the one used in the query.
- The data was not part of what the container snapshot or backup captured.

## Lessons

- Prove a recovery by querying the data, not by the absence of errors.
- Keep a record of every backup (`LIST BACKUP SUMMARY;`) so a restore can be tested against a known point in time.
- Test restores regularly, on a copy, before they are needed.
