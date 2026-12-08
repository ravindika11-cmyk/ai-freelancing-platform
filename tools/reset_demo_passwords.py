"""Give every sample account on YOUR laptop the password  Demo@1234  so you can log in as them.

The sample data (03 files) was typed by us and does not contain real password hashes. This script writes real ones.
It changes only the database on this laptop, never GitHub. Run it again after every rebuild (99_reset + 01..04).

    python tools/reset_demo_passwords.py

"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from werkzeug.security import generate_password_hash

from app.db import DatabaseError, execute, query_one

PASSWORD = "Demo@1234"

try:
    n = query_one("SELECT COUNT(*) AS N FROM UserAccount")["N"]
    answer = input(
        "This sets the password of all %d accounts in YOUR database to %s. Type YES to continue: "
        % (n, PASSWORD)
    )
    if answer.strip() != "YES":
        sys.exit("Cancelled. Nothing changed.")
    execute(
        "UPDATE UserAccount SET PasswordHash = ?",
        (generate_password_hash(PASSWORD, method="pbkdf2:sha256"),),
    )
    print(
        "Done. Now you can log in with any username from vw_UserDirectory and the password",
        PASSWORD,
    )
except DatabaseError as e:
    sys.exit("FAIL  " + str(e))
