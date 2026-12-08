"""Check that your laptop can reach the database.   Run from the project folder:   python tools/check_connection.py"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

try:
    import pyodbc
except ImportError:
    sys.exit("FAIL  pyodbc is not installed. Run:  pip install -r requirements.txt")

try:
    import config
except ImportError:
    sys.exit(
        "FAIL  config.py not found. Copy config_example.py to config.py and fill it in."
    )

from app.db import DatabaseError, query_all, query_one

print("Drivers on this laptop:", pyodbc.drivers())
print(
    "config.py says        :",
    config.DB_DRIVER,
    "|",
    config.DB_SERVER,
    "|",
    config.DB_NAME,
)

problems = 0


def step(label, fn):
    global problems
    try:
        print("OK    " + label + " -> " + str(fn()))
    except DatabaseError as e:
        problems += 1
        print("FAIL  " + label + "\n      " + str(e))


step("connect to SQL Server", lambda: query_one("SELECT @@SERVERNAME AS Name")["Name"])
step(
    "view vw_UserDirectory (file 04A)",
    lambda: str(query_one("SELECT COUNT(*) AS N FROM vw_UserDirectory")["N"])
    + " users",
)
step(
    "function fn_GetDisplayName (file 04A)",
    lambda: query_one("SELECT dbo.fn_GetDisplayName(1) AS N")["N"],
)
step(
    "procedures sp_RegisterUser, sp_GetLoginInfo, sp_RecordLogin (file 04A)",
    lambda: [
        r["name"]
        for r in query_all(
            "SELECT name FROM sys.procedures WHERE name IN ('sp_RegisterUser','sp_GetLoginInfo','sp_RecordLogin') ORDER BY name"
        )
    ],
)
step(
    "tables Freelancer, Client, Staff",
    lambda: [
        (r["T"], r["N"])
        for r in query_all(
            "SELECT 'Freelancer' AS T, COUNT(*) AS N FROM Freelancer UNION ALL SELECT 'Client', COUNT(*) FROM Client "
            "UNION ALL SELECT 'Staff', COUNT(*) FROM Staff"
        )
    ],
)

print()
print(
    "ALL GOOD - you can run the web app:  python run.py"
    if not problems
    else "%d problem(s). Fix the first FAIL line first." % problems
)
