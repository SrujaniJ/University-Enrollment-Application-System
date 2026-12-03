import os
from datetime import date, datetime
from getpass import getpass
from pathlib import Path

import oracledb
from flask import Flask, abort, render_template, request

app = Flask(__name__)

SQL_DIR = Path(__file__).resolve().parent / 'sql'
DSN = 'orsrv1.cs.torontomu.ca:1521/orcldb'

ACTIONS = {
    'create': ('Create Tables', 'schema.sql'),
    'populate': ('Populate Tables', 'inserts.sql'),
    'drop': ('Drop Tables', 'drop.sql'),
    'queries': ('Run Simple Queries', 'queries.sql'),
    'views': ('Run Views and Join Queries', 'queries2.sql'),
    'advanced': ('Run Advanced Queries', 'advanced_queries.sql')
}


def get_conn():
    username = os.environ['ORACLE_USER']
    password = os.environ['ORACLE_PASSWORD']
    return oracledb.connect(user=username, password=password, dsn=DSN)


def fmt(value):
    if value is None:
        return 'NULL'
    if isinstance(value, datetime):
        if value.time() == datetime.min.time():
            return value.strftime('%Y-%m-%d')
        return value.strftime('%Y-%m-%d %H:%M:%S')
    if isinstance(value, date):
        return value.isoformat()
    return str(value)


def parse_script(path):
    statements = []
    title = ''
    sql = ''

    with open(path, encoding='utf-8') as file:
        for line in file:
            line = line.strip()

            if not sql:
                if not line or line.startswith('--'):
                    continue

                command = line.split()[0].upper()

                if command in ('SET', 'COLUMN', 'COL', 'SPOOL',
                               'EXIT', 'QUIT', 'REM'):
                    continue

                if command == 'PROMPT':
                    title = line[6:].strip()
                    continue

            sql += line + '\n'

            if line.endswith(';'):
                sql = sql.strip()[:-1].strip()

                if not title:
                    title = sql.splitlines()[0]

                statements.append((title, sql))
                sql = ''
                title = ''

    if sql.strip():
        sql = sql.strip()
        if not title:
            title = sql.splitlines()[0]
        statements.append((title, sql))

    return statements


def run_script(path):
    results = []

    with get_conn() as conn:
        with conn.cursor() as cursor:
            try:
                for title, sql in parse_script(path):
                    item = {
                        'title': title,
                        'columns': [],
                        'rows': [],
                        'message': ''
                    }

                    try:
                        cursor.execute(sql)

                    except oracledb.DatabaseError as e:
                        if sql.upper().startswith(('DROP TABLE ', 'DROP VIEW ')):
                            if e.args[0].code == 942:
                                item['message'] = 'Object does not exist.'
                                results.append(item)
                                continue
                        raise

                    if cursor.description:
                        for column in cursor.description:
                            item['columns'].append(column[0])

                        for row in cursor.fetchall():
                            values = []
                            for value in row:
                                values.append(fmt(value))
                            item['rows'].append(values)

                        item['message'] = str(len(item['rows'])) + ' row(s) selected.'

                    elif sql.upper().startswith(('INSERT ', 'UPDATE ', 'DELETE ')):
                        item['message'] = str(cursor.rowcount) + ' row(s) affected.'

                    else:
                        item['message'] = 'Executed successfully.'

                    results.append(item)

                conn.commit()

            except (oracledb.DatabaseError, ValueError) as e:
                conn.rollback()
                results.append({
                    'title': 'Execution stopped',
                    'columns': [],
                    'rows': [],
                    'message': str(e),
                    'error': True
                })

    return results


# Parts 2 and 3: view/search tables and add/edit/delete rows.
# They use the same Oracle connection (get_conn) as the main menu.
# The list of the 9 tables lives in part2.py (TABLES).
from part2 import init_part2, table_or_404
from part3 import init_part3

init_part2(app, get_conn)
init_part3(app, get_conn, table_or_404)


@app.route('/')
def home():
    return render_template('home.html', actions=ACTIONS)


@app.route('/run/<action>', methods=['POST'])
def run(action):
    if action not in ACTIONS:
        abort(404)

    if action == 'drop' and request.form.get('confirm') != 'yes':
        abort(400)

    title, filename = ACTIONS[action]

    try:
        results = run_script(SQL_DIR / filename)

    except (oracledb.Error, OSError, ValueError, KeyError) as e:
        results = [{
            'title': 'Could not run script',
            'columns': [],
            'rows': [],
            'message': str(e),
            'error': True
        }]

    return render_template('results.html', title=title, results=results)


@app.route('/exit')
def exit_app():
    return render_template('results.html', title='Goodbye!',
                           results=[], exited=True)


if __name__ == '__main__':
    if not os.environ.get('ORACLE_USER'):
        os.environ['ORACLE_USER'] = input('Oracle username: ')

    if not os.environ.get('ORACLE_PASSWORD'):
        os.environ['ORACLE_PASSWORD'] = getpass('Oracle password: ')

    try:
        with get_conn() as conn:
            with conn.cursor() as cursor:
                cursor.execute('SELECT 1 FROM dual')
                cursor.fetchone()

        print('Connected to Oracle.')

    except oracledb.Error as e:
        raise SystemExit('Could not connect to Oracle: ' + str(e))

    app.run(host='127.0.0.1', port=5000)
