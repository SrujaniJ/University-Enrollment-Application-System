"""
PART 3: Add, edit and delete rows in any of our 9 tables.

How it connects to the rest of the app (these two lines go in app.py):
    from part3 import init_part3
    init_part3(app, get_conn, table_or_404)

Pages added:
    /table/<name>/add      form to add a new row
    /table/<name>/edit     form to change a row   (row picked by its key in the URL)
    /table/<name>/delete   shows a row, button deletes it

Safety: anything the user types is sent to Oracle as a bind variable
(:v0, :v1, ...), never pasted into the SQL itself, so it can't change the SQL.
"""
from flask import request, redirect, render_template, abort, url_for


# Primary key of each table (from schema.sql).
# The key is how we find exactly one row to edit or delete.
PRIMARY_KEYS = {
    "DEPARTMENT": ["DEPARTMENT_ID"],
    "PROGRAM": ["PROGRAM_ID"],
    "STUDENT": ["STUDENT_ID"],
    "COURSE": ["COURSE_CODE"],
    "COURSE_PREREQUISITE": ["COURSE_CODE", "PREREQUISITE"],
    "INSTRUCTOR": ["INSTRUCTOR_ID"],
    "SECTION": ["COURSE_CODE", "SECTION_ID"],
    "ENROLLMENT": ["STUDENT_ID", "COURSE_CODE", "SECTION_ID"],
    "HOLD": ["HOLD_ID"],
}


# Helper functions


"""Returns the table's columns in order
e.g. [{"name": "STUDENT_ID", "type": "NUMBER", "pk": True}, ...]"""
def get_columns(conn, table):
    cur = conn.cursor()
    cur.execute("SELECT column_name, data_type FROM user_tab_columns "
                "WHERE table_name = :t ORDER BY column_id", {"t": table})
    cols = []
    for name, data_type in cur.fetchall():
        cols.append({"name": name,
                     "type": data_type,
                     "pk": name in PRIMARY_KEYS[table]})
    return cols



"""SQL for one value from the form
Dates arrive as text like '2026-10-01', so they need TO_DATE."""
def value_expr(col, bind):
    if col["type"] == "DATE":
        return "TO_DATE(:" + bind + ", 'YYYY-MM-DD')"
    return ":" + bind


"""Reads the chosen row's key from the URL.
Example: /table/student/edit?STUDENT_ID=501000001  ->  {"STUDENT_ID": "501000001"}"""
def pk_from_request(table):
    key = {}
    for col in PRIMARY_KEYS[table]:
        value = request.args.get(col)
        if not value:
            abort(400, "Missing " + col + " in the URL")
        key[col] = value
    return key



"""Turns a key into a WHERE clause and its values.
Example: {"STUDENT_ID": "501000001"}  ->  ("STUDENT_ID = :k0", {"k0": "501000001"})"""
def key_where(key):
    conditions = []
    binds = {}
    for i, col in enumerate(key):
        conditions.append(col + " = :k" + str(i))
        binds["k" + str(i)] = key[col]
    return " AND ".join(conditions), binds


"""Fetches one row by its key, as {column: value} ready to show in the form.
Stops with a 404 page if the row doesn't exist."""
def get_row(conn, table, cols, key):
    where, binds = key_where(key)
    cur = conn.cursor()
    cur.execute("SELECT * FROM " + table + " WHERE " + where, binds)
    row = cur.fetchone()
    if row is None:
        abort(404, "That row does not exist")

    values = {}
    for col, value in zip(cols, row):
        if value is None:
            values[col["name"]] = ""                          # NULL -> empty box
        elif col["type"] == "DATE":
            values[col["name"]] = value.strftime("%Y-%m-%d")  # format the date box needs
        else:
            values[col["name"]] = str(value)
    return values



# The three pages


"""Adds the add/edit/delete pages to the app.
    get_conn comes from Part 1 (opens an Oracle connection) and
    table_or_404 comes from Part 2 (only allows our 9 table names)."""
def init_part3(app, get_conn, table_or_404):
    @app.context_processor
    def link_helper():
        """Gives table.html a row_url() function to make each row's Edit/Delete link."""
        def row_url(page, name, columns, row):
            values = dict(zip([c.upper() for c in columns], row))
            key = {col: values[col] for col in PRIMARY_KEYS[name.upper()]}
            return url_for(page, name=name, **key)
        return {"row_url": row_url}

    @app.route("/table/<name>/add", methods=["GET", "POST"])
    def add_row(name):
        table_or_404(name)
        table = name.upper()
        error = None
        with get_conn() as conn:
            cols = get_columns(conn, table)

            if request.method == "GET":
                values = {c["name"]: "" for c in cols}       # empty form
            else:
                values = {c["name"]: request.form.get(c["name"], "").strip() for c in cols}

                # Only use the boxes that were filled in. Blank ones are left out
                # so the column's DEFAULT (e.g. SYSDATE) or NULL is used.
                filled = [c for c in cols if values[c["name"]] != ""]
                names = ", ".join(c["name"] for c in filled)
                exprs = ", ".join(value_expr(c, "v" + str(i)) for i, c in enumerate(filled))
                binds = {"v" + str(i): values[c["name"]] for i, c in enumerate(filled)}

                try:
                    conn.cursor().execute(
                        "INSERT INTO " + table + " (" + names + ") VALUES (" + exprs + ")", binds)
                    conn.commit()
                    return redirect("/table/" + name)        # back to the table
                except Exception as e:
                    error = str(e)      # Oracle's message, e.g. ORA-00001 duplicate key

        return render_template("edit.html", mode="add", name=name,
                               cols=cols, values=values, error=error)

    @app.route("/table/<name>/edit", methods=["GET", "POST"])
    def edit_row(name):
        table_or_404(name)
        table = name.upper()
        key = pk_from_request(table)
        error = None
        with get_conn() as conn:
            cols = get_columns(conn, table)
            values = get_row(conn, table, cols, key)        # current values

            if request.method == "POST":
                # Only non-key columns can change. Changing a key would break the rows in other tables that point to this one.
                to_update = [c for c in cols if not c["pk"]]
                if not to_update:    # e.g. COURSE_PREREQUISITE: every column is the key
                    error = "Every column is part of the key. Delete the row and add a new one."
                    return render_template("edit.html", mode="edit", name=name,
                                           cols=cols, values=values, error=error)
                for c in to_update:
                    values[c["name"]] = request.form.get(c["name"], "").strip()

                sets = ", ".join(c["name"] + " = " + value_expr(c, "v" + str(i))
                                 for i, c in enumerate(to_update))
                binds = {"v" + str(i): values[c["name"]] or None   # blank box -> NULL
                         for i, c in enumerate(to_update)}
                where, key_binds = key_where(key)
                binds.update(key_binds)

                try:
                    conn.cursor().execute(
                        "UPDATE " + table + " SET " + sets + " WHERE " + where, binds)
                    conn.commit()
                    return redirect("/table/" + name)
                except Exception as e:
                    error = str(e)      # e.g. ORA-02290 CHECK constraint failed

        return render_template("edit.html", mode="edit", name=name,
                               cols=cols, values=values, error=error)

    @app.route("/table/<name>/delete", methods=["GET", "POST"])
    def delete_row(name):
        # GET shows the row so the user can check it.
        # POST (pressing the Delete button) actually deletes it.
        table_or_404(name)
        table = name.upper()
        key = pk_from_request(table)
        error = None
        with get_conn() as conn:
            cols = get_columns(conn, table)
            values = get_row(conn, table, cols, key)

            if request.method == "POST":
                where, binds = key_where(key)
                try:
                    conn.cursor().execute("DELETE FROM " + table + " WHERE " + where, binds)
                    conn.commit()
                    return redirect("/table/" + name)
                except Exception as e:
                    error = str(e)      # e.g. ORA-02292 other rows still use this one

        return render_template("edit.html", mode="delete", name=name,
                               cols=cols, values=values, error=error)
