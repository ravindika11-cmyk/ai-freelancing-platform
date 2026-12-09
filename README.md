\# AI Freelance Hub



\*\*AI Projects and Services Freelancing Platform\*\*



PUSL2019 – Information Management and Retrieval  

Academic Year 2026/2027  

Group 45



\---



\## Project Overview



AI Freelance Hub is a database-driven web application that connects clients seeking AI services with skilled freelancers. The platform supports project management, proposals, assignments, payments, reviews, complaints and management reporting.



\## Key Features



\- User authentication and role-based access control

\- Freelancer and client profile management

\- AI categories, skills and service management

\- Project posting and proposal management

\- Assignment tracking and payment recording

\- Reviews, ratings and complaint management

\- Administrative and management dashboards



\## Technology Stack



| Component | Technology |

|---|---|

| Frontend | HTML, CSS, JavaScript, Jinja2 |

| Backend | Python, Flask |

| Database | Microsoft SQL Server |

| Connectivity | pyodbc |

| Libraries | Chart.js, Lucide |

| Version Control | Git and GitHub |



\## Repository Structure



```text

ai-freelancing-platform/

├── app/

│   ├── static/

│   ├── templates/

│   └── Python application files

├── database/

│   ├── SQL scripts

│   ├── tests/

│   └── README.md

├── tools/

├── config\_example.py

├── requirements.txt

├── run.py

└── README.md

```



\## Installation and Setup



\### Prerequisites



\- Python 3.13

\- Microsoft SQL Server or SQL Server Express

\- SQL Server Management Studio (SSMS)

\- Microsoft ODBC Driver 17 or 18 for SQL Server

\- Git



\### 1. Clone the Repository



```cmd

git clone https://github.com/ravindika11-cmyk/ai-freelancing-platform.git

cd ai-freelancing-platform

```



\### 2. Install Dependencies



```cmd

py -m venv .venv

.venv\\Scripts\\activate

python -m pip install -r requirements.txt

```



\### 3. Set Up the Database



Open SSMS and execute the following script for a fresh database installation:



```text

database/AIFreelanceDB\_full\_build.sql

```



Alternatively, follow the individual SQL script execution order provided in \[database/README.md](database/README.md).



The database contains 16 relational tables, stored procedures, views, functions, triggers and indexes.



> Do not execute `99\_reset.sql` unless a database reset is required and existing data has been backed up.



\### 4. Configure the Application



```cmd

copy config\_example.py config.py

```



Update `config.py` with your local SQL Server instance, ODBC driver, authentication settings and application secret key.



Do not overwrite an existing configuration file unnecessarily or commit private configuration details.



\### 5. Verify the Database Connection



```cmd

python tools/check\_connection.py

```



\### 6. Initialize Demonstration Accounts



For a newly created local demonstration database, execute:



```cmd

python tools/reset\_demo\_passwords.py

```



\### 7. Run the Application



```cmd

python run.py

```



Open \[http://127.0.0.1:5000](http://127.0.0.1:5000) in your browser.



\## Demonstration Accounts



| Role | Username |

|---|---|

| Freelancer | `nethmi.perera` |

| Client | `technova` |

| Administrator | `admin.malsha` |

| Manager | `mgr.chamari` |



Use the demonstration password configured by the local password initialization utility.



\## Administrator and Manager Registration



1\. Open the Sign Up page.

2\. Select Administrator or Manager as the account role.

3\. Enter the required account details.

4\. Enter the staff registration code configured for the selected role.

5\. Submit the registration form.

6\. Log in using the newly created account.



Staff registration codes should be configured locally and kept private.



\## Testing



SQL test scripts for all five database modules are available in the `database/tests/` directory.



Execute the relevant scripts through SSMS using a local test database.



Detailed implementation and testing evidence are provided in the accompanying coursework report.



\## Team Members and Contributions



| Member | Database Contributions | Web Application and Other Contributions |

|---|---|---|

| Wathsarani | Module A – Accounts and profiles | Shared web architecture, authentication, database connectivity, Module A functionality, system integration and report coordination |

| Onadi | Module B – Catalogue, skills and services | Catalogue management, freelancer skills and services, testing and documentation |

| Yuhaska | Modules C and D – Projects, proposals, assignments and payments | Module C web functionality, database testing and code review |

| Hiruni | Supporting database activities for Module D | Assignment tracking, payment management, client dashboard and Module D web functionality |

| Yeshika | Module E – Reviews, complaints and reporting | Review and complaint management, management dashboards, reporting and testing |



The team collaborated using GitHub branches, commits and pull requests.



\## Acknowledgements



The project uses the following third-party libraries and technologies, subject to their respective licenses:



\- \[Flask](https://flask.palletsprojects.com/)

\- \[pyodbc](https://github.com/mkleehammer/pyodbc)

\- \[Chart.js](https://www.chartjs.org/)

\- \[Lucide](https://lucide.dev/)



Generative AI tools, including ChatGPT and Claude, were used to assist with selected development tasks, including technical guidance, code generation, debugging, interface development and documentation refinement. Further details are to be recorded in the coursework report and Generative AI Declaration.



\---



Developed for academic and educational purposes.



NSBM Green University | University of Plymouth

