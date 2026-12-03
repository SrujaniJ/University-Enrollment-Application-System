SET ECHO ON

SET LINESIZE 150

SET PAGESIZE 50

SET FEEDBACK ON

COLUMN Department FORMAT A22

COLUMN Program         FORMAT A22

COLUMN Course_Title FORMAT A22

COLUMN First_Name FORMAT A12

COLUMN Last_Name FORMAT A12

COLUMN Term          FORMAT A12

SPOOL a4_part2_output.txt

CREATE OR REPLACE VIEW Student_Enrollment_View AS

SELECT s.Student_Id, s.First_Name, s.Last_Name, c.Course_Code,

    c.Course_Title, sec.Section_Id, sec.Term, e.Status

FROM Student s

JOIN Enrollment e ON e.Student_Id = s.Student_Id

JOIN Section sec ON sec.Course_Code = e.Course_Code AND sec.Section_Id = e.Section_Id

JOIN Course c ON c.Course_Code = sec.Course_Code;

CREATE OR REPLACE VIEW Program_Summary_View AS

SELECT d.Name AS Department, p.Program_Name AS Program,

    COUNT(s.Student_Id) AS Num_Students,

    ROUND(AVG(s.CGPA), 2) AS Avg_CGPA

FROM Department d

JOIN Program p ON p.Department_Id = d.Department_Id

JOIN Student s ON s.Program_Id = p.Program_Id

GROUP BY d.Name, p.Program_Name;

CREATE OR REPLACE VIEW Section_Fill_View AS

SELECT sec.Course_Code, sec.Section_Id, sec.Term, sec.Capacity,

    COUNT(e.Student_Id) AS Enrolled,

    sec.Capacity - COUNT(e.Student_Id) AS Seats_Left

FROM Section sec

LEFT JOIN Enrollment e ON e.Course_Code = sec.Course_Code

  AND e.Section_Id = sec.Section_Id AND e.Status = 'ENROLLED'

GROUP BY sec.Course_Code, sec.Section_Id, sec.Term, sec.Capacity;

PROMPT V1: Every student's enrollments with course and term

SELECT * FROM Student_Enrollment_View ORDER BY Last_Name, Course_Code;

PROMPT V2: Students and average CGPA per program and department

SELECT * FROM Program_Summary_View ORDER BY Department, Program;

PROMPT V3: Seats used and remaining in each section

SELECT * FROM Section_Fill_View ORDER BY Course_Code, Section_Id;

PROMPT J1: Each student with their program and department

SELECT s.First_Name, s.Last_Name, p.Program_Name AS Program, d.Name AS Department

FROM Student s

JOIN Program p ON s.Program_Id = p.Program_Id

JOIN Department d ON p.Department_Id = d.Department_Id

ORDER BY d.Name, s.Last_Name;

PROMPT J2: Enrolled students per department

SELECT d.Name AS Department, COUNT(*) AS Enrolled_Students

FROM Department d

JOIN Course c ON c.Department_Id = d.Department_Id

JOIN Enrollment e ON e.Course_Code = c.Course_Code

WHERE e.Status = 'ENROLLED'

GROUP BY d.Name

ORDER BY Enrolled_Students DESC;

PROMPT J3: Students with a hold, with program and hold reason

SELECT s.First_Name, s.Last_Name, p.Program_Name AS Program, h.Reason, h.Status

FROM Student s

JOIN Program p ON s.Program_Id = p.Program_Id

JOIN Hold h ON h.Student_Id = s.Student_Id

ORDER BY h.Status, s.Last_Name;

PROMPT J4: Waitlisted students with course title and term

SELECT s.First_Name, s.Last_Name, c.Course_Code, c.Course_Title, sec.Term

FROM Student s

JOIN Enrollment e ON e.Student_Id = s.Student_Id

JOIN Section sec ON sec.Course_Code = e.Course_Code AND sec.Section_Id = e.Section_Id

JOIN Course c ON c.Course_Code = sec.Course_Code

WHERE e.Status = 'WAITLISTED'

ORDER BY s.Last_Name;

SPOOL OFF
