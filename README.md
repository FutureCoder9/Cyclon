# Cyclon

An Oracle database portfolio project. Cyclon is a fictional local e-commerce marketplace in South Africa, where independent vendors sell to customers. The repository covers four areas of database work: schema design, PL/SQL, query tuning, and backup and recovery.

Tested on Oracle Database 23ai Free, running in Docker and accessed with SQL Developer.

## Subprojects

| Folder | What it contains |
|--------|------------------|
| [Database_Schema](Database_Schema/) | Ten-table schema with constraints and indexes, an ERD, and sample data |
| [SQL_Procedures_Triggers](SQL_Procedures_Triggers/) | Three procedures and three triggers, each with tests |
| [SQL_Query_Optimization_Project](SQL_Query_Optimization_Project/) | Tuning a sales-per-customer report: execution plans, indexes, materialized view |
| [Backup_Recovery](Backup_Recovery/) | RMAN backups of the Oracle container, and a recovery attempt |

## How to run

1. `Database_Schema/schema.sql`
2. `Database_Schema/sample_data.sql`
3. The procedures and triggers in `SQL_Procedures_Triggers/`
4. The scripts in `SQL_Query_Optimization_Project/scripts/`

Each folder's README has the details.

## License

MIT. See [LICENSE](LICENSE).

## Author

Nadiya Koss. [LinkedIn](https://www.linkedin.com/in/nadiya-koss/)
