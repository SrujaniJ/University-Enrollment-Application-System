"""
PART 2: View and search any of our 9 tables.

How it connects to the rest of the app (these lines go in app.py):
    from part2 import init_part2, table_or_404
    init_part2(app, get_conn)
    init_part3(app, get_conn, table_or_404)      # Part 3 uses our table_or_404

Pages added:
    /tables                  list of all tables with their row counts
    /table/<name>            every row of one table, with a search box
    /table/<name>?col=X&q=Y  only rows where column X contains Y
                             (col left empty = search every column)

Safety: table and column names can't be sent as bind variables, so they are
only ever taken from our own lists (TABLES, and the columns Oracle reports).
The search text itself is always a bind variable (:q).
"""
from flask import request, render_template, abort


# The 9 tables in our schema, in the order they are shown on /tables.
TABLES = [
    "DEPARTMENT",
    "PROGRAM",
    "STUDENT",
    "COURSE",
    "COURSE_PREREQUISITE",
    "INSTRUCTOR",
    "SECTION",
    "ENROLLMENT",
    "HOLD",
]


# Helper functions


"""Checks the name from the URL is one of our 9 tables (any case).
Returns the name in upper case, e.g. "student" -> "STUDENT".
Anything else gets a 404 page, so no other name ever reaches the SQL."""
def table_or_404(name):
    table = name.upper()
    if table not in TABLES:
        abort(404, "No table called " + name)
    return table


"""Returns the table's columns in order, with their Oracle types.
e.g. [{"name": "STUDENT_ID", "type": "NUMBER"}, {"name": "DOB", "type": "DATE"}, ...]"""
def table_columns(conn, table):
    cur = conn.cursor()
    cur.execute("SELECT column_name, data_type FROM user_tab_columns "
                "WHERE table_name = :t ORDER BY column_id", {"t": table})
    return [{"name": name, "type": data_type} for name, data_type in cur.fetchall()]


"""SQL that turns a column into text we can search with LIKE.
Dates are written as YYYY-MM-DD so the search matches what the page shows."""
def as_text(col):
    if col["type"] == "DATE":
        return "TO_CHAR(" + col["name"] + ", 'YYYY-MM-DD')"
    return "TO_CHAR(" + col["name"] + ")"


"""Turns one value from Oracle into the text shown in the table."""
def show(value, col):
    if value is None:
        return ""
    if col["type"] == "DATE":
        return value.strftime("%Y-%m-%d")
    return str(value)


# The two pages


"""Adds the /tables and /table/<name> pages to the app.
    get_conn comes from Part 1 (opens an Oracle connection)."""
def init_part2(app, get_conn):
    @app.route("/tables")
    def list_tables():
        counts = []
        with get_conn() as conn:
            cur = conn.cursor()
            for table in TABLES:
                try:
                    cur.execute("SELECT COUNT(*) FROM " + table)
                    counts.append((table, cur.fetchone()[0]))
                except Exception:
                    # e.g. ORA-00942: tables not created yet, or dropped
                    counts.append((table, None))
        return render_template("tables.html", counts=counts)

    @app.route("/table/<name>")
    def view_table(name):
        table = table_or_404(name)
        col = request.args.get("col", "").upper()    # column to search ("" = all)
        q = request.args.get("q", "").strip()        # text to search for
        error = None

        with get_conn() as conn:
            cols = table_columns(conn, table)
            names = [c["name"] for c in cols]
            if col and col not in names:
                abort(400, "No column called " + col + " in " + table)

            sql = "SELECT * FROM " + table
            binds = {}
            if q:
                # Case-insensitive "contains" search
                search_in = [c for c in cols if c["name"] == col] if col else cols
                sql += " WHERE " + " OR ".join(
                    "UPPER(" + as_text(c) + ") LIKE :q" for c in search_in)
                binds["q"] = "%" + q.upper() + "%"
            sql += " ORDER BY 1"

            rows = []
            try:
                cur = conn.cursor()
                cur.execute(sql, binds)
                for row in cur.fetchall():
                    rows.append([show(v, c) for v, c in zip(row, cols)])
            except Exception as e:
                error = str(e)

        # columns = plain names, which is what Part 3's row_url() expects
        return render_template("table.html", name=name.lower(), table=table,
                               columns=names, rows=rows,
                               col=col, q=q, error=error)
