"""add_route(): the one way everybody registers a page. It checks the role on the SERVER for you.

    from app.routing import add_route

    def register(app):
        add_route(app, "freelancer_assignments", "/freelancer/assignments", assignments_view, roles="Freelancer")
        add_route(app, "assignment_tracking", "/assignment", tracking_view, roles="Freelancer,Client",
                  idarg="assignment_id", methods=("GET", "POST"))
        add_route(app, "admin_payments", "/admin/payments", payments_view, roles="Admin,Manager",
                  post_roles="Admin", methods=("GET", "POST"))       # Manager may look, only Admin may press buttons

With idarg the page gets TWO addresses (/assignment/5 and /assignment/view). The second passes
assignment_id=None, so url_for("assignment_tracking") in base.html still works.

"""

from functools import wraps

from flask import abort, flash, redirect, session, url_for


def _split(roles):
    return tuple(r.strip() for r in roles.split(",")) if roles else ()


def guarded(view, roles, post_roles=None):
    """Wrap a view with the login check and the role check."""
    from flask import request

    allowed = _split(roles)
    post_allowed = _split(post_roles) if post_roles else allowed

    @wraps(view)
    def wrapped(*args, **kwargs):
        if "user_id" not in session:
            flash("Please log in first.", "error")
            return redirect(url_for("login"))
        need = post_allowed if request.method == "POST" else allowed
        if need and session.get("role") not in need:
            abort(403)
        return view(*args, **kwargs)

    return wrapped


def add_route(
    app, endpoint, rule, view, roles=None, post_roles=None, idarg=None, methods=("GET",)
):
    wrapped = guarded(view, roles, post_roles) if roles else view
    wrapped.__name__ = endpoint
    methods = list(methods)
    if idarg:
        app.add_url_rule(
            "%s/<int:%s>" % (rule, idarg), endpoint, wrapped, methods=methods
        )
        app.add_url_rule(
            "%s/view" % rule, endpoint, wrapped, methods=methods, defaults={idarg: None}
        )
    else:
        app.add_url_rule(rule, endpoint, wrapped, methods=methods)
