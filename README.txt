CPS510 - Team 04
University Enrollment Application System

Part 1 - Database Connection and Main Menu
This part connects the web application to the school's Oracle database. It also provides the main menu where users can create, populate and drop tables, as well as run the queries from our previous assignments.

Files:
- app.py: Database connection, SQL execution and Flask routes.
- templates/: HTML pages for the main menu and query results.
- sql/: SQL scripts from our previous assignments.
- requirements.txt: Python libraries needed to run the application.

How to run:
1. Open the project folder in VS Code.
2. Open the terminal and install the required libraries:
   py -3.11 -m pip install -r requirements.txt
3. Run the application:
   py -3.11 app.py
4. Enter your Oracle username and password.
5. Open http://127.0.0.1:5000/ in your browser.

Database connection:
Host: orsrv1.cs.torontomu.ca
Port: 1521
Service: orcldb
The username and password are entered when running the program and are not stored in the code.

Main menu options:
- Create Tables
- Populate Tables
- Drop Tables
- Run Simple Queries
- Run Views and Join Queries
- Run Advanced Queries
- Exit

If the tables already exist and contain data, the queries can be run directly without creating or populating the tables again.
The drop option removes the project tables and their data, so it should only be used when needed.

Integration:
Parts 2 and 3 will use the same database connection and main HTML template for viewing, searching, adding, editing and deleting records.

Notes:
The SQL scripts are based on our previous assignments. The drop statements were moved into a separate file so that creating tables does not automatically delete existing data.
The Python syntax and SQL parser have been checked. Testing with the actual Oracle database is still pending due to connection issues.