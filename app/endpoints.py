"""The master list of every page and action in the site (29 pages + 7 actions).

base.html links to ALL of these with url_for(), so every endpoint name must exist or every page breaks.
create_app() adds a temporary "not built yet" page for any endpoint nobody has written yet,
so the site always works while the five of us add our real routes one by one.

"""

# (endpoint, URL, roles allowed to open it, name of the id in the URL or None)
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

# POST-only buttons (the confirm pop-ups). Only these roles may press them.
ACTIONS = [
    ("admin_toggle_account", "/admin/accounts/<int:user_id>/toggle", "Admin"),
    ("admin_update_payment", "/admin/payments/<int:payment_id>/status", "Admin"),
    ("admin_update_complaint", "/admin/complaints/<int:complaint_id>/status", "Admin"),
    (
        "assignment_complete",
        "/assignment/<int:assignment_id>/complete",
        "Freelancer,Client",
    ),
    ("client_cancel_project", "/client/projects/<int:project_id>/cancel", "Client"),
    ("client_accept_proposal", "/client/proposals/<int:proposal_id>/accept", "Client"),
    (
        "freelancer_withdraw_proposal",
        "/freelancer/proposals/<int:proposal_id>/withdraw",
        "Freelancer",
    ),
]

# Where each role lands after login
LANDING = {
    "Freelancer": "freelancer_browse_projects",
    "Client": "client_dashboard",
    "Admin": "admin_accounts",
    "Manager": "manager_dashboard",
}
