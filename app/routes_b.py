# Module B - Catalogue
from decimal import Decimal, InvalidOperation
from flask import abort, flash, redirect, render_template, request, session, url_for
from app.db import query_all, execute, call_proc, DatabaseError
from app.routing import add_route


def text(name, limit, required=True):
    value = request.form.get(name, "").strip()
    if len(value) > limit or (required and not value):
        raise ValueError("Invalid " + name.replace("_", " "))
    return value or None


def number(name, low, high, places):
    try:
        n = Decimal(request.form.get(name, ""))
        if (
            not n.is_finite()
            or not low <= n <= high
            or n != n.quantize(Decimal(10) ** -places)
        ):
            raise ValueError("Invalid " + name)
        return n
    except InvalidOperation:
        raise ValueError("Invalid " + name)


def ident(name):
    n = int(request.form.get(name, "0"))
    if n <= 0:
        raise ValueError("Select a valid item.")
    return n


def choice(name, options):
    value = request.form.get(name)
    if value not in options:
        raise ValueError("Invalid " + name)
    return value


def freelancer():
    fid = session.get("freelancer_id")
    if not fid:
        abort(403)
    if request.method == "POST":
        try:
            action = request.form.get("form_name")
            if action == "add_skill":
                call_proc(
                    "sp_AddFreelancerSkill",
                    dict(
                        FreelancerID=fid,
                        SkillID=ident("skill_id"),
                        ProficiencyLevel=choice(
                            "proficiency_level",
                            ("Beginner", "Intermediate", "Advanced", "Expert"),
                        ),
                        YearsExperience=number("years_experience", 0, 60, 1),
                    ),
                )
            elif action == "offer_service":
                call_proc(
                    "sp_AddFreelancerService",
                    dict(
                        FreelancerID=fid,
                        ServiceID=ident("service_id"),
                        ServiceRate=number(
                            "service_rate", Decimal("0.01"), Decimal("99999999.99"), 2
                        ),
                        Availability=choice(
                            "availability", ("Available", "Busy", "Unavailable")
                        ),
                    ),
                )
            else:
                raise ValueError("Unknown action.")
            flash("Saved successfully.", "success")
        except (ValueError, DatabaseError) as e:
            flash(str(e), "error")
        return redirect(url_for("freelancer_skills_services"))
    return render_template(
        "freelancer_skills_services.html",
        myskills=query_all(
            "SELECT * FROM vw_FreelancerSkills WHERE FreelancerID=? ORDER BY SkillName",
            (fid,),
        ),
        myservices=query_all(
            "SELECT s.ServiceName,s.BaseFee,f.ServiceRate,f.Availability FROM FreelancerService f JOIN AIService s ON s.ServiceID=f.ServiceID WHERE f.FreelancerID=? ORDER BY s.ServiceName",
            (fid,),
        ),
        skills=query_all(
            "SELECT k.SkillID,k.SkillName,c.CategoryName FROM AISkill k JOIN AICategory c ON c.CategoryID=k.CategoryID ORDER BY k.SkillName"
        ),
        services=query_all("SELECT * FROM AIService ORDER BY ServiceName"),
    )


def save_catalogue(kind):
    # All SQL identifiers below are fixed by this server-side mapping.
    specs = {
        "category": ("AICategory", "CategoryID", "CategoryName", 60, 300),
        "skill": ("AISkill", "SkillID", "SkillName", 80, 300),
        "service": ("AIService", "ServiceID", "ServiceName", 100, 500),
    }
    table, key, col, limit, desc_limit = specs[kind]
    columns = [col, "Description"]
    values = [text(kind + "_name", limit), text("description", desc_limit, False)]
    if kind != "category":
        columns.append("CategoryID")
        values.append(ident("category_id"))
    if kind == "service":
        columns.append("BaseFee")
        values.append(number("base_fee", Decimal("0.01"), Decimal("99999999.99"), 2))
    if request.form.get("record_id"):
        rid = ident("record_id")
        execute(
            "UPDATE "
            + table
            + " SET "
            + ",".join(c + "=?" for c in columns)
            + " WHERE "
            + key
            + "=?",
            tuple(values + [rid]),
        )
    else:
        execute(
            "INSERT INTO "
            + table
            + " ("
            + ",".join(columns)
            + ") VALUES ("
            + ",".join("?" for c in columns)
            + ")",
            tuple(values),
        )


def categories():
    if request.method == "POST":
        try:
            kind = choice("kind", ("category", "skill"))
            save_catalogue(kind)
            flash("Saved successfully.", "success")
        except (ValueError, DatabaseError) as e:
            flash(str(e), "error")
        return redirect(url_for("admin_categories_skills"))
    return render_template(
        "admin_categories_skills.html",
        categories=query_all("SELECT * FROM AICategory ORDER BY CategoryName"),
        skills=query_all(
            "SELECT k.*,c.CategoryName,dbo.fn_CountFreelancersBySkill(k.SkillID) AS FreelancerCount FROM AISkill k JOIN AICategory c ON c.CategoryID=k.CategoryID ORDER BY k.SkillName"
        ),
    )


def services():
    if request.method == "POST":
        try:
            save_catalogue("service")
            flash("Saved successfully.", "success")
        except (ValueError, DatabaseError) as e:
            flash(str(e), "error")
        return redirect(url_for("admin_services"))
    return render_template(
        "admin_services.html",
        categories=query_all("SELECT * FROM AICategory ORDER BY CategoryName"),
        services=query_all(
            "SELECT s.*,d.CategoryName,d.ProjectCount,d.TotalBudget FROM AIService s JOIN vw_ServiceDemand d ON d.ServiceID=s.ServiceID ORDER BY s.ServiceName"
        ),
    )


def register(app):
    add_route(
        app,
        "freelancer_skills_services",
        "/freelancer/skills-services",
        freelancer,
        roles="Freelancer",
        methods=("GET", "POST"),
    )
    add_route(
        app,
        "admin_categories_skills",
        "/admin/categories-skills",
        categories,
        roles="Admin,Manager",
        post_roles="Admin",
        methods=("GET", "POST"),
    )
    add_route(
        app,
        "admin_services",
        "/admin/services",
        services,
        roles="Admin,Manager",
        post_roles="Admin",
        methods=("GET", "POST"),
    )
