# Web Application Implementation

## Overview

The AI Freelance Hub web application provides a user-friendly interface for managing AI freelancing activities. It is developed using Python Flask and integrated with Microsoft SQL Server through pyodbc.

The application supports four user roles: Freelancer, Client, Administrator and Manager, with role-based access to relevant system functionalities.

## Technology Stack

| Component | Technology |
|---|---|
| Backend | Python, Flask |
| Frontend | HTML, CSS, JavaScript |
| Template Engine | Jinja2 |
| Database | Microsoft SQL Server |
| Database Connectivity | pyodbc |
| Data Visualization | Chart.js |
| Interface Icons | Lucide |

## Application Structure

| File or Directory | Purpose |
|---|---|
| `__init__.py` | Flask application initialization |
| `auth.py` | Authentication and authorization |
| `db.py` | Database connectivity |
| `endpoints.py` | Application endpoint definitions |
| `routing.py` | Application routing |
| `routes_a.py` | Accounts and profile management |
| `routes_b.py` | Catalogue, skills and services |
| `routes_c.py` | Projects and proposals |
| `routes_d.py` | Assignments and payments |
| `routes_e.py` | Reviews, complaints and reporting |
| `templates/` | HTML and Jinja2 page templates |
| `static/` | CSS, JavaScript, images and frontend libraries |

## Application Modules

| Module | Functionality |
|---|---|
| Module A | Registration, authentication, profiles and account management |
| Module B | AI categories, skills and service management |
| Module C | Project posting, project browsing and proposal management |
| Module D | Assignment tracking and payment management |
| Module E | Reviews, complaints, dashboards and management reporting |

## Individual Web Application Contributions

| Member | Contributions |
|---|---|
| Wathsarani | Initial shared web application architecture, Flask configuration, database connectivity, authentication, registration, role-based access control, shared page templates, navigation, Module A functionality, UI improvements and system integration. |
| Onadi | Module B implementation, AI category and skill management, service management, freelancer skills and service interfaces, and database integration. |
| Yuhaska | Module C implementation, client project posting, freelancer project browsing, project details, proposal submission and management, and source code review. |
| Hiruni | Module D implementation, assignment tracking, client and freelancer payment interfaces, administrative payment management and client dashboard functionality. |
| Yeshika | Module E implementation, client and freelancer reviews, complaint management, management dashboards, reporting interfaces and database integration. |

The team collaborated through GitHub using individual branches, commits, pull requests and application integration activities.

## Frontend Libraries

The following JavaScript libraries are stored locally in the `static/` directory:

- Chart.js – Dashboard charts and data visualization.
- Lucide – Application interface icons.

Third-party libraries remain subject to their respective licenses.

## Running the Application

Complete the database setup, dependency installation and application configuration described in the [main project README](../README.md).

From the repository root, execute:

```cmd
python tools/check_connection.py
python run.py
```

Open the application in a web browser:

http://127.0.0.1:5000

## Security and Validation

The application incorporates:

- Password hashing
- Session-based authentication
- Role-based access control
- Parameterized SQL queries
- Server-side input validation
- Database integrity constraints
- Private application configuration

## Application Testing

Functional testing focuses on authentication, role-based access, database connectivity, user operations and module integration.

Detailed implementation and testing evidence are provided in the accompanying coursework report.

The application is intended for academic demonstration and local testing. Payment functionality records simulated transactions rather than processing real payments.

---

PUSL2019 – Information Management and Retrieval

AI Freelance Hub | Group 45