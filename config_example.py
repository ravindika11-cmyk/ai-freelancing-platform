"""Copy this file to config.py (same folder) and fill in YOUR values.
config.py is private: it is listed in .gitignore and must NEVER be committed.
Only config_example.py goes to GitHub.
Created with AI assistance (Claude).
"""

# The "Server name" you type in the SSMS connect window, e.g. localhost\SQLEXPRESS or .\SQLEXPRESS
DB_SERVER = r"localhost\SQLEXPRESS"
DB_NAME = "AIFreelanceDB"

# Name of the ODBC driver installed on your laptop. Run:  python -c "import pyodbc; print(pyodbc.drivers())"
DB_DRIVER = "ODBC Driver 18 for SQL Server"

# Windows login (the usual SSMS choice "Windows Authentication"): leave both empty.
# SQL Server login: fill both in.
DB_USER = ""
DB_PASSWORD = ""

# Any long random text. It signs the login cookie.
SECRET_KEY = "change-this-to-a-long-random-text"

# The code a person must type to create an Admin or Manager account. Tell the group in person, not on GitHub.
STAFF_CODE = "change-this-staff-code"
