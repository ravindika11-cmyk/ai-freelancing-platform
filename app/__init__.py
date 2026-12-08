"""The Flask application. create_app() builds it.

How it fits together:
  * app/db.py       database helper (everybody)
  * app/auth.py     login, sign-up, logout, role checks
  * app/routing.py  add_route(): how a page is registered (with the role check built in)
  * app/routes_*.py ONE file per member (routes_a.py, routes_b.py ...). Each has  def register(app):
                    They are found and loaded automatically, so nobody has to edit this file.
  * app/endpoints.py  list of all pages. Any page nobody has built yet shows its sample HTML ("not built yet").

"""

import importlib
import os
import pkgutil

from flask import Flask, flash, redirect, render_template, request, session, url_for

try:
    import config
except ImportError:
    config = None


def create_app():
    app = Flask(__name__)
    app.secret_key = getattr(config, "SECRET_KEY", "dev-only-change-me")

    # ---- shared pages
    from app import auth
    from app.routing import add_route
    from app.endpoints import ACTIONS, PAGES

    app.add_url_rule("/", "home", auth.home)
    app.add_url_rule("/login", "login", auth.login, methods=["GET", "POST"])
    app.add_url_rule("/signup", "signup", auth.signup, methods=["GET", "POST"])
    app.add_url_rule("/logout", "logout", auth.logout)

    # ---- each member's routes: app/routes_*.py with a register(app) function
    for mod in pkgutil.iter_modules([os.path.dirname(__file__)]):
        if mod.name.startswith("routes_"):
            try:
                module = importlib.import_module("app." + mod.name)
                if hasattr(module, "register"):
                    module.register(app)
            except Exception as exc:  # one broken file must not stop the others
                print(
                    "!! Could not load app/%s.py: %s: %s"
                    % (mod.name, type(exc).__name__, exc)
                )

    # ---- pages nobody has built yet: show the sample HTML so the sidebar links never break
    def make_placeholder(endpoint):
        def view(**kwargs):
            return render_template(endpoint + ".html")

        return view

    for endpoint, rule, roles, idarg in PAGES:
        if endpoint not in app.view_functions:
            add_route(
                app,
                endpoint,
                rule,
                make_placeholder(endpoint),
                roles=roles,
                idarg=idarg,
                methods=("GET", "POST"),
            )

    def make_action_placeholder():
        def view(**kwargs):
            flash("This button is not connected to the database yet.", "error")
            return redirect(request.referrer or url_for("home"))

        return view

    for endpoint, rule, roles in ACTIONS:
        if endpoint not in app.view_functions:
            add_route(
                app,
                endpoint,
                rule,
                make_action_placeholder(),
                roles=roles,
                methods=("POST",),
            )

    # ---- nice formats for templates:  {{ row.CreatedDate|date }}   {{ row.Amount|money }}
    @app.template_filter("date")
    def date_filter(value, fmt="%d %b %Y"):
        return value.strftime(fmt) if hasattr(value, "strftime") else (value or "")

    @app.template_filter("money")
    def money_filter(value):
        return "${:,.2f}".format(value) if value is not None else ""

    # ---- error pages
    @app.errorhandler(403)
    @app.errorhandler(404)
    @app.errorhandler(500)
    def error_page(e):
        return render_template("error.html"), getattr(e, "code", 500)

    return app
