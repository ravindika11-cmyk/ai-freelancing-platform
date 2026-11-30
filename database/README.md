# Database scripts

These files are the **master copy** of the database. Each member pastes their own code into their own files (from their guide),
runs it in SSMS, and pushes it to GitHub. Anyone who pulls the repository can build the whole database in order.

## Run order
| Step | File | Owner |
| --- | --- | --- |
| 1 | `01_create_database.sql` | Yuhaska |
| 2 | `02A_tables_accounts.sql` | Wathsarani |
| 3 | `02B_tables_catalogue.sql` | Onadi |
| 4 | `02C_tables_projects.sql` | Yuhaska |
| 5 | `02D_tables_payments.sql` | Hiruni |
| 6 | `02E_tables_reviews.sql` | Yeshika |
| 7 | `03A_sample_accounts.sql` | Wathsarani |
| 8 | `03B_sample_catalogue.sql` | Onadi |
| 9 | `03C_sample_projects.sql` | Yuhaska |
| 10 | `03D_sample_payments.sql` | Hiruni |
| 11 | `03E_sample_reviews.sql` | Yeshika |
| 12 | `04A_objects_accounts.sql` | Wathsarani |
| 13 | `04B_objects_catalogue.sql` | Onadi |
| 14 | `04C_objects_projects.sql` | Yuhaska |
| 15 | `04D_objects_payments.sql` | Hiruni |
| 16 | `04E_objects_reviews.sql` | Yeshika |
| 17 | `05_indexes.sql` | Yuhaska |

`99_reset.sql` deletes the database so you can start again from step 1.
`tests/` holds a test file for each module and the row-count check.
`AIFreelanceDB_full_build.sql` (made with `tools/build_full_sql.py`) joins all the steps into the one SQL file for submission.

## Rules
- Database name: `AIFreelanceDB` (the same for everyone). Use SSMS and SQL Server 2016 SP1 or newer.
- Never change the database only by clicking in SSMS. Put the change in the script first, then run the script.
- Table and column names are frozen. If something must change, tell the group lead first.
- Only edit your own files.
- Pull from GitHub before you edit a file, and push when you finish.
