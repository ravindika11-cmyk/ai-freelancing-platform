"""Preview server for the HTML templates. It does NOT use the database.

Run from the project folder:   python tools/preview_app.py
Then open  http://127.0.0.1:5001/preview/freelancer   (or client, admin, manager)

This is a temporary tool for looking at the pages. The real routes (with the database calls)
are written module by module and live in app/routes_*.py.
Created with AI assistance (Claude).
"""
import os
import sys

from flask import Flask, redirect, render_template, request, session, url_for

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
app = Flask(__name__,
            template_folder=os.path.join(ROOT, "app", "templates"),
            static_folder=os.path.join(ROOT, "app", "static"))
app.secret_key = "preview-only"

@app.template_filter("money")
def money(value):
    try:
        return f"${float(value or 0):,.2f}"
    except (TypeError, ValueError):
        return "$0.00"


# endpoint, URL rule, role allowed, extra id argument (or None)
PAGES = [
    ("login", "/login", None, None),
    ("signup", "/signup", None, None),
    ("freelancer_browse_projects", "/freelancer/projects", "Freelancer", None),
    ("freelancer_project_details", "/freelancer/projects", "Freelancer", "project_id"),
    ("freelancer_my_proposals", "/freelancer/proposals", "Freelancer", None),
    ("freelancer_assignments", "/freelancer/assignments", "Freelancer", None),
    ("freelancer_payments", "/freelancer/payments", "Freelancer", None),
    ("freelancer_reviews", "/freelancer/reviews", "Freelancer", None),
    ("freelancer_complaints", "/freelancer/complaints", "Freelancer", None),
    ("freelancer_profile", "/freelancer/profile", "Freelancer", "freelancer_id"),
    ("freelancer_edit_profile", "/freelancer/profile/edit", "Freelancer", None),
    ("freelancer_skills_services", "/freelancer/skills-services", "Freelancer", None),
    ("client_dashboard", "/client/dashboard", "Client", None),
    ("client_post_project", "/client/projects/new", "Client", None),
    ("client_my_projects", "/client/projects", "Client", None),
    ("client_project_proposals", "/client/projects", "Client", "project_id"),
    ("client_payments", "/client/payments", "Client", None),
    ("client_reviews", "/client/reviews", "Client", None),
    ("client_complaints", "/client/complaints", "Client", None),
    ("client_profile", "/client/profile", "Client", None),
    ("assignment_tracking", "/assignment", "Freelancer,Client", "assignment_id"),
    ("admin_accounts", "/admin/accounts", "Admin,Manager", None),
    ("admin_categories_skills", "/admin/categories-skills", "Admin,Manager", None),
    ("admin_services", "/admin/services", "Admin,Manager", None),
    ("admin_complaints", "/admin/complaints", "Admin,Manager", None),
    ("admin_payments", "/admin/payments", "Admin", None),
    ("manager_dashboard", "/manager/dashboard", "Manager", None),
    ("manager_reports", "/manager/reports", "Manager", None),
]

# POST-only actions used by the confirm pop-ups
ACTIONS = [
    ("admin_toggle_account", "/admin/accounts/<int:user_id>/toggle"),
    ("admin_update_payment", "/admin/payments/<int:payment_id>/status"),
    ("admin_update_complaint", "/admin/complaints/<int:complaint_id>/status"),
    ("assignment_complete", "/assignment/<int:assignment_id>/complete"),
    ("client_cancel_project", "/client/projects/<int:project_id>/cancel"),
    ("client_accept_proposal", "/client/proposals/<int:proposal_id>/accept"),
    ("freelancer_withdraw_proposal", "/freelancer/proposals/<int:proposal_id>/withdraw"),
]

PEOPLE = {
    "freelancer": ("Freelancer", "Nimal Perera", "NP"),
    "client": ("Client", "TechNova Solutions", "TN"),
    "admin": ("Admin", "A. Wathsarani", "AW"),
    "manager": ("Manager", "E. Yeshika", "EY"),
}
LANDING = {"Freelancer": "freelancer_browse_projects", "Client": "client_dashboard",
           "Admin": "admin_accounts", "Manager": "manager_dashboard"}


def make_view(endpoint):
    def view(**kwargs):
        return render_template(endpoint + ".html")
    view.__name__ = endpoint
    return view


for endpoint, rule, _role, idarg in PAGES:
    view = make_view(endpoint)
    if idarg:
        app.add_url_rule(rule + "/<int:%s>" % idarg, endpoint, view, methods=["GET", "POST"])
        app.add_url_rule(rule + "/view", endpoint, view, defaults={idarg: None}, methods=["GET", "POST"])
    else:
        app.add_url_rule(rule, endpoint, view, methods=["GET", "POST"])

for endpoint, rule in ACTIONS:
    app.add_url_rule(rule, endpoint, (lambda **kw: redirect(request.referrer or "/")), methods=["POST"])


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


@app.route("/preview/<who>")
def preview(who):
    role, name, initials = PEOPLE[who]
    session.update(role=role, full_name=name, initials=initials)
    return redirect(url_for(LANDING[role]))


@app.errorhandler(404)
def not_found(e):
    return render_template("error.html"), 404


if __name__ == "__main__":
    app.run(port=5001, debug=True)
