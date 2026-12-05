# Web pages: routes, owners and what each owner still has to do

The 29 pages are Flask templates. They all extend `base.html` and share `static/style.css` and `static/app.js`.
Right now they show **sample data typed into the HTML**. Each owner replaces that data with real results from the database for their own pages.

Preview without the database: `python tools/preview_app.py`, then open `http://127.0.0.1:5001/preview/freelancer` (or `client`, `admin`, `manager`).

## Pages by owner

### Module A: Wathsarani

| Template (endpoint) | URL | Who can open it | Form fields it posts |
|---|---|---|---|
| `login.html` | `/login` | Everyone | `username`, `password` |
| `signup.html` | `/signup` | Everyone | `role`, `first_name`, `last_name`, `username`, `email`, `password`, `country`, `client_type`, `organisation_name`, `staff_code` |
| `freelancer_profile.html` | `/freelancer/profile/<id>` | Freelancer | - |
| `freelancer_edit_profile.html` | `/freelancer/profile/edit` | Freelancer | `first_name`, `last_name`, `phone`, `country`, `hourly_rate`, `bio` |
| `client_profile.html` | `/client/profile` | Client | `organisation_name`, `contact_name`, `phone`, `country` |
| `admin_accounts.html` | `/admin/accounts` | Admin,Manager | - |

### Module B: Onadi

| Template (endpoint) | URL | Who can open it | Form fields it posts |
|---|---|---|---|
| `freelancer_skills_services.html` | `/freelancer/skills-services` | Freelancer | `form_name=add_skill`: `skill_id`, `proficiency_level`, `years_experience`; `form_name=offer_service`: `service_id`, `service_rate`, `availability` |
| `admin_categories_skills.html` | `/admin/categories-skills` | Admin,Manager | `form_name=add_skill`: `skill_name`, `category_id`, `description`; `form_name=add_category`: `category_name`, `description` |
| `admin_services.html` | `/admin/services` | Admin,Manager | `service_name`, `category_id`, `base_fee`, `description` |

### Module C: Yuhaska

| Template (endpoint) | URL | Who can open it | Form fields it posts |
|---|---|---|---|
| `freelancer_browse_projects.html` | `/freelancer/projects` | Freelancer | - |
| `freelancer_project_details.html` | `/freelancer/projects/<id>` | Freelancer | `proposed_amount`, `estimated_days`, `cover_letter` |
| `freelancer_my_proposals.html` | `/freelancer/proposals` | Freelancer | - |
| `client_post_project.html` | `/client/projects/new` | Client | `title`, `service_id`, `budget`, `deadline`, `description` |

### Module D: Hiruni

| Template (endpoint) | URL | Who can open it | Form fields it posts |
|---|---|---|---|
| `freelancer_assignments.html` | `/freelancer/assignments` | Freelancer | - |
| `freelancer_payments.html` | `/freelancer/payments` | Freelancer | - |
| `client_dashboard.html` | `/client/dashboard` | Client | - |
| `client_my_projects.html` | `/client/projects` | Client | - |
| `client_project_proposals.html` | `/client/projects/<id>` | Client | - |
| `client_payments.html` | `/client/payments` | Client | - |
| `assignment_tracking.html` | `/assignment/<id>` | Freelancer,Client | `form_name=record_payment`: `amount`, `payment_method`, `transaction_ref`; `form_name=raise_complaint`: `description` |
| `admin_payments.html` | `/admin/payments` | Admin | - |

### Module E: Yeshika

| Template (endpoint) | URL | Who can open it | Form fields it posts |
|---|---|---|---|
| `freelancer_reviews.html` | `/freelancer/reviews` | Freelancer | `rating`, `comment` |
| `freelancer_complaints.html` | `/freelancer/complaints` | Freelancer | `assignment_id`, `description` |
| `client_reviews.html` | `/client/reviews` | Client | `rating`, `comment` |
| `client_complaints.html` | `/client/complaints` | Client | `assignment_id`, `description` |
| `admin_complaints.html` | `/admin/complaints` | Admin,Manager | - |
| `manager_dashboard.html` | `/manager/dashboard` | Manager | - |
| `manager_reports.html` | `/manager/reports` | Manager | - |

## Action buttons (POST only)

The confirm pop-ups call `confirmPost(...)` in `static/app.js`. It sends a POST request to these endpoints. The route must check the role and then call the database.

| Endpoint | URL | Extra field | Used on |
|---|---|---|---|
| `admin_toggle_account` | `/admin/accounts/<user_id>/toggle` | - | Accounts (Suspend / Activate) |
| `admin_update_payment` | `/admin/payments/<payment_id>/status` | `status` | Admin payments |
| `admin_update_complaint` | `/admin/complaints/<complaint_id>/status` | `status` | Admin complaints |
| `assignment_complete` | `/assignment/<assignment_id>/complete` | - | Assignment tracking |
| `client_cancel_project` | `/client/projects/<project_id>/cancel` | - | Client my projects |
| `client_accept_proposal` | `/client/proposals/<proposal_id>/accept` | - | Client project proposals (calls the accept-proposal procedure) |
| `freelancer_withdraw_proposal` | `/freelancer/proposals/<proposal_id>/withdraw` | - | Freelancer my proposals |

## Rules for everyone

1. **Check the role on the server.** Hiding a button is not security. Every route must refuse the wrong role, and a Manager must not be able to POST on admin pages (managers only see them read-only).
2. **Show database errors as messages.** When a trigger or CHECK rule rejects something (overpayment, service rate below 50 percent of the base fee, review before completion), catch the error and use `flash(message, "error")`, or pass `form_error=message` to the template where the page has that slot (assignment tracking, freelancer skills and services).
3. **Replace the sample data** in your own pages with Jinja loops over the rows your route passes. Keep the existing classes so the design stays the same.
4. **Dropdowns must send IDs.** Options such as `Python|AI Development` in the skills page are placeholders. Use `<option value="{{ row.SkillID }}">`.
5. **Dynamic links.** `url_for("assignment_tracking")`, `client_project_proposals`, `freelancer_project_details` and `freelancer_profile` work without an id for now. When you loop over rows, pass the id, for example `url_for("assignment_tracking", assignment_id=row.AssignmentID)`, and register both URL rules as in `tools/preview_app.py`.
6. **Status words must match the database lists (assumption 23).** Account: Active, Suspended, Deactivated. Project: Open, Assigned, In Progress, Completed, Cancelled. Proposal: Pending, Accepted, Rejected, Withdrawn. Assignment: Active, Completed, Cancelled. Payment: Pending, Paid, Failed, Refunded. Complaint: Open, Under Review, Resolved, Closed. Payment methods: Credit Card, Bank Transfer, Online Wallet.
7. **Shared files** (`base.html`, `style.css`, `app.js`, the main app file) belong to Wathsarani. Ask her to change them, do not edit them yourself.
8. **AI use.** Each template starts with a comment saying it was converted with AI assistance. Keep it, add it to your own log, and be ready to explain your pages on the video.

## What changed from the HTML mock-ups

- One shared stylesheet and one shared script instead of copies in every page; the sidebar comes from `base.html` and depends on the logged-in role.
- All demo JavaScript that pretended to be the database (adding table rows, checking the overpayment rule, fake login) was removed. The server now does this.
- The login page no longer has the role preview list or a pre-filled password. The `?role=manager` trick was replaced by the real role.
- Added the Freelancer Complaints page, a third chart (top freelancers by rating) and a Complaints link for freelancers.
- Account status "Available" is now "Active"; the payment method "Stripe Connect" is now "Online Wallet"; "escrow" wording was removed.
- Table action cells, the browse filter bar and the phone layout were fixed. Chart.js is pinned to version 4.4.1. The two manager pages load it from `app/static/chart.umd.min.js` first and from the internet only if that file is missing.

## One file to add: Chart.js (for offline charts)

Save this address in your browser as `chart.umd.min.js` into `app/static/`:
`https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js`
Then open `http://127.0.0.1:5000/static/chart.umd.min.js`. You should see JavaScript, not "Not Found".

## Reports page (Yeshika)

- Sort works in the browser. The two date boxes reload the page with `?date_from=...&date_to=...` (and `tab=`). The route should read `request.args.get("date_from")` and `"date_to"`, filter the data, and pass `date_from`, `date_to` and `report_data` to the template.
