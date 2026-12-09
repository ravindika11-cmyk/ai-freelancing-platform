# Database Implementation

## Overview

The AI Freelance Hub database, `AIFreelanceDB`, is implemented using Microsoft SQL Server to support the AI Projects and Services Freelancing Platform.

The database consists of 16 relational tables designed using normalization principles up to Third Normal Form (3NF). It incorporates integrity constraints, stored procedures, user-defined functions, views, triggers and indexes to support data management and business operations.

## Database Modules

| Module | Description | Tables |
|---|---|---|
| A | Accounts and Profiles | UserAccount, Freelancer, Client, Staff |
| B | Catalogue and Skills | AICategory, AISkill, AIService, FreelancerSkill, FreelancerService |
| C | Projects and Proposals | Project, ProjectRequirement, Proposal |
| D | Assignments and Payments | Assignment, Payment |
| E | Reviews and Complaints | Review, Complaint |

## Database Setup

### Requirements

- Microsoft SQL Server 2016 SP1 or newer
- SQL Server Management Studio (SSMS)
- Database name: `AIFreelanceDB`

### Method 1 – Full Database Build

For a fresh installation, open and execute the following script in SSMS:

```text
AIFreelanceDB_full_build.sql
```

This consolidated script combines the database creation, table definitions, sample data, advanced database objects and indexes.

### Method 2 – Individual SQL Scripts

Alternatively, execute the SQL scripts in the following order.

| Step | SQL Script | Purpose |
|---|---|---|
| 1 | `01_create_database.sql` | Create the database |
| 2 | `02A_tables_accounts.sql` | Account and profile tables |
| 3 | `02B_tables_catalogue.sql` | Catalogue and skill tables |
| 4 | `02C_tables_projects.sql` | Project and proposal tables |
| 5 | `02D_tables_payments.sql` | Assignment and payment tables |
| 6 | `02E_tables_reviews.sql` | Review and complaint tables |
| 7 | `03A_sample_accounts.sql` | Account sample data |
| 8 | `03B_sample_catalogue.sql` | Catalogue sample data |
| 9 | `03C_sample_projects.sql` | Project sample data |
| 10 | `03D_sample_payments.sql` | Assignment and payment sample data |
| 11 | `03E_sample_reviews.sql` | Review and complaint sample data |
| 12 | `04A_objects_accounts.sql` | Module A database objects |
| 13 | `04B_objects_catalogue.sql` | Module B database objects |
| 14 | `04C_objects_projects.sql` | Module C database objects |
| 15 | `04D_objects_payments.sql` | Module D database objects |
| 16 | `04E_objects_reviews.sql` | Module E database objects |
| 17 | `05_indexes.sql` | Database indexes |

Use either the consolidated build script or the individual scripts for a fresh installation.

## Database Testing

The `tests/` directory contains SQL scripts for database validation.

| Test Script | Purpose |
|---|---|
| `check_row_counts.sql` | Sample data and record count verification |
| `test_A_accounts.sql` | Account and profile functionality |
| `test_B_catalogue.sql` | Catalogue, skills and service functionality |
| `test_C_projects.sql` | Project and proposal functionality |
| `test_D_payments.sql` | Assignment and payment functionality |
| `test_E_reviews.sql` | Review, complaint and reporting functionality |

Execute the relevant test scripts in SSMS using a dedicated local test database.

## Individual Database Contributions

| Member | Contributions |
|---|---|
| Wathsarani | Module A – User accounts, freelancer and client profiles, staff management, sample data and account-related database objects. |
| Onadi | Module B – AI categories, skills, services, freelancer catalogue relationships, sample data and catalogue-related database objects. |
| Yuhaska | Modules C and D database development, project and proposal management, assignment and payment functionality, database creation, indexing and SQL code review. |
| Hiruni | Module D – Contributions to assignment and payment database implementation, sample data and supporting database activities. |
| Yeshika | Module E – Reviews, complaints, rating calculations, reporting views, sample data and database testing. |

Database development was carried out collaboratively using GitHub branches, commits and pull requests.

## Supporting Utilities

The following utilities are available in the repository's `tools/` directory:

- `build_full_sql.py` – Generates the consolidated database build script.
- `check_connection.py` – Verifies application connectivity to SQL Server.
- `reset_demo_passwords.py` – Initializes passwords for local demonstration accounts.

After completing the database setup, follow the [main project README](../README.md) to configure and run the web application.

## Important Notes

- SQL scripts are the master source of the database implementation.
- Database changes should be reflected in the corresponding SQL scripts.
- Private credentials and configuration details must not be committed to GitHub.
- The `99_reset.sql` script deletes the database. Back up existing data before executing it.
- Demonstration data is intended for academic testing and evaluation.

---

PUSL2019 – Information Management and Retrieval

AI Freelance Hub | Group 45