INSERT INTO Department VALUES ('CPS', 'Computer Science');

INSERT INTO Department VALUES ('MTH', 'Mathematics');

INSERT INTO Department VALUES ('BUS', 'Business Management');

INSERT INTO Program VALUES ('CSC', 'Computer Science', 'CPS');

INSERT INTO Program VALUES ('CYS', 'CyberSecurity', 'CPS');

INSERT INTO Program VALUES ('MTH', 'Mathemathics', 'MTH');

INSERT INTO Program VALUES ('BM', 'Business Management', 'BUS');

INSERT INTO Student VALUES (501000001, 'Nicole', 'Choi', 4, 4.33, 'CSC');

INSERT INTO Student VALUES (501000002, 'Adem', 'Patel', 3, 2.67, 'MTH');

INSERT INTO Student VALUES (501000003, 'Ethan', 'Pedro', 1, 3.33, 'CYS');

INSERT INTO Student VALUES (501000004, 'Lucas', 'Chen', 2, 2.33, 'BM');

INSERT INTO Student VALUES (501000005, 'Lara', 'Raj', 4, 3.67, 'CSC');

INSERT INTO Student VALUES (501000006, 'Daniel', 'Chow', 3, 1.67, 'CYS');

INSERT INTO Student VALUES (501000007, 'Zara', 'Ali', 2, 2.33, 'MTH');

INSERT INTO Student VALUES (501000008, 'Noah', 'Nolan', 1, 4.00, 'BM');

INSERT INTO Course VALUES ('CPS109', 'Computer Science I', 1, 40, 'CPS');

INSERT INTO Course VALUES ('CPS209', 'Computer Science II', 1, 40, 'CPS');

INSERT INTO Course VALUES ('CPS393', 'Intro to Unix', 1, 40, 'CPS');

INSERT INTO Course VALUES ('CPS510', 'Database Systems I', 1, 39, 'CPS');

INSERT INTO Course VALUES ('MTH110', 'Discrete Mathematics', 1, 39, 'MTH');

INSERT INTO Course VALUES ('MTH207', 'Calculus I', 1, 39, 'MTH');

INSERT INTO Course VALUES ('BM100', 'Intro to Business', 1, 35, 'BUS');

INSERT INTO Course_Prerequisite VALUES ('CPS209', 'CPS109');

INSERT INTO Course_Prerequisite VALUES ('CPS510', 'CPS209');

INSERT INTO Course_Prerequisite VALUES ('CPS510', 'MTH110');

INSERT INTO Course_Prerequisite VALUES ('MTH207', 'MTH110');

INSERT INTO Instructor VALUES ('I001', 'Sarach', 'Lee', 'Databases');

INSERT INTO Instructor VALUES ('I002', 'Ali', 'Reza', 'Calculus');

INSERT INTO Instructor VALUES ('I003', 'Elena', 'George', 'Calculus');

INSERT INTO Instructor VALUES ('I004', 'Gini', 'Mean', 'Marketing');

INSERT INTO Section VALUES ('CPS109', 'S01', 'Fall 2026', 60);

INSERT INTO Section VALUES ('CPS109', 'S02', 'Fall 2026', 60);

INSERT INTO Section VALUES ('CPS209', 'S01', 'Winter 2027', 55);

INSERT INTO Section VALUES ('CPS393', 'S01', 'Fall 2026', 45);

INSERT INTO Section VALUES ('CPS510', 'S01', 'Fall 2026', 80);

INSERT INTO Section VALUES ('MTH110', 'S01', 'Fall 2026', 65);

INSERT INTO Section VALUES ('MTH110', 'S02', 'Fall 2026', 65);

INSERT INTO Section VALUES ('MTH207', 'S01', 'Winter 2027', 45);

INSERT INTO Section VALUES ('BM100', 'S01', 'Winter 2027', 95);

INSERT INTO Enrollment VALUES (501000001, 'CPS510', 'S01', 'ENROLLED', NULL);

INSERT INTO Enrollment VALUES (501000002, 'CPS510', 'S01', 'ENROLLED', NULL);

INSERT INTO Enrollment VALUES (501000002, 'CPS209', 'S01', 'WAITLISTED', NULL);

INSERT INTO Enrollment VALUES (501000003, 'CPS109', 'S01', 'COMPLETED', 'A+');

INSERT INTO Enrollment VALUES (501000004, 'MTH110', 'S01', 'ENROLLED', NULL);

INSERT INTO Enrollment VALUES (501000008, 'CPS109', 'S01', 'WAITLISTED', NULL);

INSERT INTO Enrollment VALUES (501000008, 'MTH207', 'S01', 'ENROLLED', NULL);

INSERT INTO Hold VALUES (1, 501000005, 'Unpaid tuition', TO_DATE('2026-09-29', 'YYYY-MM-DD'), 'ACTIVE');

INSERT INTO Hold VALUES (2, 501000007, 'Missing Documents', TO_DATE('2026-09-26', 'YYYY-MM-DD'), 'ACTIVE');

INSERT INTO Hold VALUES (3, 501000008, 'Library fine unpaid', TO_DATE('2026-09-12', 'YYYY-MM-DD'), 'CLEARED');

INSERT INTO Hold VALUES (4, 501000002, 'Late Fee', TO_DATE('2026-09-25', 'YYYY-MM-DD'), 'CLEARED');

COMMIT;
