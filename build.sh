#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# build.sh — Render executes this script every single time
# a new deployment is triggered (i.e., every time you push
# to your main branch on GitHub).
#
# The first line (#!/usr/bin/env bash) is called a "shebang."
# It tells the operating system: "use the bash shell to run
# this file." Without it, the OS wouldn't know how to execute
# a plain .sh file.
# ─────────────────────────────────────────────────────────────

# "set -o errexit" means: if ANY command in this script fails
# (returns a non-zero exit code), stop immediately and fail
# the entire build. This prevents a terrifying scenario where
# one step fails silently and subsequent steps run on broken
# state — for example, your app starting up without having
# run migrations, leading to database errors for real users.
set -o errexit


# ── STEP 1: Install Python packages ──────────────────────────
# Render's servers are fresh each time. They don't remember
# what was installed previously. So we always install from
# requirements.txt to ensure the exact packages are present.
# pip reads each line, downloads the package from PyPI, and
# installs it into the Python environment on the server.
pip install -r requirements.txt


# ── STEP 2: Collect Static Files ─────────────────────────────
# This command scans every installed app in INSTALLED_APPS,
# finds their static/ directories, and copies everything into
# the STATIC_ROOT folder we defined in settings.py.
# It also picks up Django's own admin static files.
#
# Without this step, your blog would have no styling in
# production. The Bootstrap CSS you use, your own CSS files,
# the Django admin interface — all would be missing.
#
# The "--no-input" flag suppresses the confirmation prompt
# ("Are you sure you want to overwrite files? [yes/no]")
# since this is an automated script and nobody is there to
# type "yes."
python manage.py collectstatic --no-input


# ── STEP 3: Run Database Migrations ──────────────────────────
# This applies any pending migrations to the production
# database. On your first ever deployment, this creates all
# the tables (auth_user, posts_post, django_session, etc.).
# On subsequent deployments, it only runs new migrations
# that you've added since the last deployment.
#
# This is safe to run every time because Django tracks which
# migrations have already been applied in a special table
# called "django_migrations" in your database. It only runs
# migrations that aren't already in that table.
python manage.py migrate