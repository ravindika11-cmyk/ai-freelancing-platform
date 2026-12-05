import os

DB = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "database")

ORDER = [
    "01_create_database.sql",
    "02A_tables_accounts.sql", "02B_tables_catalogue.sql", "02C_tables_projects.sql",
    "02D_tables_payments.sql", "02E_tables_reviews.sql",
    "03A_sample_accounts.sql", "03B_sample_catalogue.sql", "03C_sample_projects.sql",
    "03D_sample_payments.sql", "03E_sample_reviews.sql",
    "04A_objects_accounts.sql", "04B_objects_catalogue.sql", "04C_objects_projects.sql",
    "04D_objects_payments.sql", "04E_objects_reviews.sql",
    "05_indexes.sql",
]

parts = ["-- AIFreelanceDB full build: all scripts in run order.\n\n"]
for name in ORDER:
    with open(os.path.join(DB, name), encoding="utf-8") as f:
        parts.append(f"-- ==== FILE: {name} ====\n")
        parts.append(f.read() + "\n")

out_path = os.path.join(DB, "AIFreelanceDB_full_build.sql")
with open(out_path, "w", encoding="utf-8", newline="\n") as out:
    out.write("".join(parts))
print("Written", out_path)