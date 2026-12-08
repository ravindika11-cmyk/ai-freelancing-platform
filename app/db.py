"""Database helper (pyodbc). Everybody uses these functions; nobody writes their own connection code.

    from app.db import query_all, query_one, execute, call_proc, DatabaseError

    rows = query_all("SELECT * FROM vw_UserDirectory WHERE Role = ?", ("Client",))   # list of dicts
    row  = query_one("SELECT * FROM Project WHERE ProjectID = ?", (5,))               # one dict or None
    rows = call_proc("sp_GetLoginInfo", {"Username": "nethmi.perera"})                # EXEC procedure

Every function raises DatabaseError(message) when SQL Server refuses something (a trigger, a CHECK rule,
a duplicate). The message is already written in plain English, so a route can do:

    try:
        call_proc("sp_SomethingThatMayFail", {...})
        flash("Saved.", "success")
    except DatabaseError as e:
        flash(str(e), "error")

"""

import re

import pyodbc

try:
    import config
except ImportError:  # config.py is private and not on GitHub
    config = None


class DatabaseError(Exception):
    """A database problem with a message that is safe to show to the user."""


def _connection_string():
    if config is None:
        raise DatabaseError(
            "config.py is missing. Copy config_example.py to config.py and fill it in."
        )
    parts = [
        "DRIVER={%s}" % config.DB_DRIVER,
        "SERVER=%s" % config.DB_SERVER,
        "DATABASE=%s" % config.DB_NAME,
        "TrustServerCertificate=yes",
    ]
    if getattr(config, "DB_USER", ""):
        parts.append("UID=%s" % config.DB_USER)
        parts.append("PWD=%s" % config.DB_PASSWORD)
    else:
        parts.append("Trusted_Connection=yes")
    return ";".join(parts) + ";"


def friendly_error(exc):
    """Turn a pyodbc error into a short message for the user."""
    text = " ".join(str(a) for a in exc.args)
    if any(
        k in text
        for k in (
            "08001",
            "IM002",
            "IM004",
            "28000",
            "4060",
            "Login failed",
            "Cannot open database",
        )
    ):
        return (
            "Cannot connect to the database. Check that SQL Server is running and that DB_SERVER, "
            "DB_NAME and DB_DRIVER in config.py are correct."
        )
    # pyodbc text looks like: [42000] [Microsoft][ODBC Driver 18 for SQL Server][SQL Server]MESSAGE (50003) (SQLExecDirectW)
    msg = text.split("[SQL Server]")[-1]
    msg = re.sub(r"\s*\(SQL\w+\)\s*$", "", msg)  # remove (SQLExecDirectW)
    msg = re.sub(r"\s*\(\d{3,6}\)\s*$", "", msg)  # remove (50003)
    msg = msg.strip(" )'\"")
    return msg or "The database refused this action."


def _fetch(cursor):
    """Return the first result set as a list of dicts (empty list if the statement returned no rows)."""
    while True:
        if cursor.description:
            cols = [c[0] for c in cursor.description]
            return [dict(zip(cols, row)) for row in cursor.fetchall()]
        if not cursor.nextset():
            return []


def run(sql, params=()):
    """Run any SQL, return the rows of the first result set. Autocommit: each call is saved straight away."""
    try:
        conn = pyodbc.connect(_connection_string(), autocommit=True, timeout=5)
    except pyodbc.Error as e:
        raise DatabaseError(friendly_error(e)) from e
    try:
        cur = conn.cursor()
        cur.execute(sql, tuple(params))
        return _fetch(cur)
    except pyodbc.Error as e:
        raise DatabaseError(friendly_error(e)) from e
    finally:
        conn.close()


def query_all(sql, params=()):
    return run(sql, params)


def query_one(sql, params=()):
    rows = run(sql, params)
    return rows[0] if rows else None


def execute(sql, params=()):
    """INSERT / UPDATE / DELETE with no rows back."""
    run(sql, params)


def call_proc(name, args=None):
    """EXEC a stored procedure with named parameters.  call_proc("sp_X", {"Id": 5})  ->  EXEC sp_X @Id=?"""
    args = args or {}
    assign = ", ".join("@%s=?" % k for k in args)
    return run("SET NOCOUNT ON; EXEC %s %s" % (name, assign), tuple(args.values()))
