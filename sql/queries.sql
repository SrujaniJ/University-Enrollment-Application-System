SET ECHO ON
SET LINESIZE 150
SET PAGESIZE 50
SET FEEDBACK ON

COLUMN Department FORMAT A25
COLUMN Program FORMAT A25
COLUMN Course_Title FORMAT A25
COLUMN First_Name FORMAT A12
COLUMN Last_Name FORMAT A12
COLUMN Reason FORMAT A22
COLUMN Specialty FORMAT A15
COLUMN Term     FORMAT A12

SPOOL a4_part1_output.txt

PROMPT Q1: All departments in alphabetical order
SELECT Department_Id, Name AS Department FROM Department ORDER BY Name;

PROMPT Q2: Programs offered by each department
SELECT d.Name AS Department, p.Program_Name AS Program
FROM Department d JOIN Program p ON p.Department_Id = d.Department_Id
ORDER BY d.Name, p.Program_Name;

PROMPT Q3: Students in each program
SELECT p.Program_Name AS Program, s.Student_Id, s.First_Name, s.Last_Name
FROM Student s JOIN Program p ON s.Program_Id = p.Program_Id
ORDER BY p.Program_Name, s.Last_Name;

PROMPT Q4: Students with a CGPA of 3.00 or higher
SELECT Student_Id, First_Name, Last_Name, CGPA
FROM Student WHERE CGPA >= 3.00 ORDER BY CGPA DESC;

PROMPT Q5: Courses offered by each department
SELECT d.Name AS Department, c.Course_Code, c.Course_Title
FROM Department d JOIN Course c ON c.Department_Id = d.Department_Id
ORDER BY d.Name, c.Course_Code;

PROMPT Q6: Sections offered for each course
SELECT c.Course_Code, c.Course_Title, s.Section_Id, s.Term, s.Capacity
FROM Course c JOIN Section s ON s.Course_Code = c.Course_Code
ORDER BY c.Course_Code, s.Section_Id;

PROMPT Q7: Students with an active hold
SELECT s.Student_Id, s.First_Name, s.Last_Name, h.Reason, h.Date_Issued
FROM Student s JOIN Hold h ON h.Student_Id = s.Student_Id
WHERE h.Status = 'ACTIVE' ORDER BY h.Date_Issued;

PROMPT Q8: Which students are enrolled in which courses
SELECT s.Last_Name, s.First_Name, e.Course_Code, e.Section_Id, e.Status
FROM Student s JOIN Enrollment e ON e.Student_Id = s.Student_Id
ORDER BY s.Last_Name, e.Course_Code;

PROMPT Q9: Number of students in each program
SELECT p.Program_Name AS Program, COUNT(*) AS Num_Students
FROM Student s JOIN Program p ON s.Program_Id = p.Program_Id
GROUP BY p.Program_Name ORDER BY Num_Students DESC;

PROMPT Q10: Average CGPA per program
SELECT p.Program_Name AS Program, ROUND(AVG(s.CGPA), 2) AS Avg_CGPA
FROM Student s JOIN Program p ON s.Program_Id = p.Program_Id
GROUP BY p.Program_Name ORDER BY Avg_CGPA DESC;

PROMPT Q11: Number of enrolled students per term
SELECT sec.Term, COUNT(*) AS Enrolled_Students
FROM Enrollment e JOIN Section sec
 ON e.Course_Code = sec.Course_Code AND e.Section_Id = sec.Section_Id
WHERE e.Status = 'ENROLLED'
GROUP BY sec.Term ORDER BY sec.Term;

PROMPT Q12: Number of instructors per specialty
SELECT Specialty, COUNT(*) AS Num_Instructors
FROM Instructor GROUP BY Specialty ORDER BY Specialty;

PROMPT Q13: Number of prerequisites per course
SELECT Course_Code, COUNT(*) AS Num_Prerequisites
FROM Course_Prerequisite GROUP BY Course_Code ORDER BY Course_Code;

PROMPT Q14: Terms in which sections are offered
SELECT DISTINCT Term FROM Section ORDER BY Term;

SPOOL OFF
