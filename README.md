# AI Projects and Services Freelancing Platform

PUSL2019 coursework. A database-driven web application where clients post AI projects, freelancers submit proposals,
and staff manage the platform.

## Technology
- Database: Microsoft SQL Server (SSMS)
- Web application: Python Flask, pyodbc, Bootstrap 5, Chart.js

## Team and modules
| Member | Module |
| --- | --- |
| Wathsarani | A: Accounts |
| Onadi | B: Catalogue and skills |
| Yuhaska | C: Projects and proposals |
| Hiruni | D: Assignments and payments |
| Yeshika | E: Reviews, complaints and reports |

## Folder guide
- `database/` - SQL scripts (the master copy of the database)
- `app/` - the Flask web application (built after the database)
- `docs/` - ER diagram, report material, screenshots, presentation files
- `tools/` - helper scripts

## Git rules
- Repository: https://github.com/ravindika11-cmyk/ai-freelancing-platform
- Never edit `main` directly. For each piece of work: `git switch main`, `git pull`, `git switch -c yourname/stage-name`, do the work, commit, `git push -u origin yourname/stage-name`, then open a pull request on GitHub and merge it.
- Commit small changes with clear messages.
- Only edit your own files. Ask the owner before changing someone else's file.
- Never commit `config.py` or passwords.
