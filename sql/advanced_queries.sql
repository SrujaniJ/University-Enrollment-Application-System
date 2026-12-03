SET LINESIZE 150
SET PAGESIZE 50
SET FEEDBACK ON
COLUMN First_Name FORMAT A12
COLUMN Last_Name FORMAT A12
COLUMN Flag FORMAT A14
COLUMN Program FORMAT A22
COLUMN Highest_CGPA FORMAT 9.99
COLUMN Avg_CGPA FORMAT 9.99

SPOOL a5_queries_output.txt

PROMPT Q1 (EXISTS): Students with at least one active hold
SELECT s.student_Id, s.First_Name, s.Last_Name
FROM Student s
WHERE EXISTS (SELECT 1 FROM Hold h
       WHERE h.Student_Id = s.Student_Id AND h.Status = 'ACTIVE')
ORDER BY s.Last_Name;

PROMPT Q2 (UNION): Students needing attention, either an active hold or a waitlisted course
SELECT Student_Id, 'ACTIVE hold' AS Flag FROM Hold WHERE STATUS = 'ACTIVE'
UNION
SELECT Student_Id, 'Waitlisted' FROM Enrollment WHERE STATUS = 'WAITLISTED'
ORDER BY Student_Id;

PROMPT Q3 (GROUP BY, HAVING, COUNT, AVG, MAX): Programs with an average CGPA of 3.00 or higher
SELECT p.Program_Name AS Program, COUNT(*) AS Num_Students,
     ROUND(AVG(s.CGPA), 2) AS Avg_CGPA, MAX(s.CGPA) AS Highest_CGPA
FROM Student s JOIN Program p ON s.Program_Id = p.Program_Id
GROUP BY p.Program_Name
HAVING AVG(s.CGPA) >= 3.00
ORDER BY Avg_CGPA DESC;

PROMPT Q4 (MINUS): Students not currently enrolled in any course

SELECT s.Student_Id, s.First_Name, s.Last_Name
FROM Student s
WHERE s.Student_Id IN (
  SELECT Student_Id FROM Student
  MINUS

  SELECT Student_Id FROM Enrollment
  WHERE Status = 'ENROLLED'
)
ORDER BY s.Last_Name;

PROMPT Q5 (SUBQUERY): Students with CGPA above their program average

SELECT s.Student_Id, s.First_Name, s.Last_Name,
   p.Program_Name AS Program, s.CGPA
FROM Student s
JOIN Program p ON s.Program_Id = p.Program_Id
WHERE s.CGPA > (
  SELECT AVG(s2.CGPA)
  FROM Student s2
  WHERE s2.Program_Id = s.Program_Id
)
ORDER BY p.Program_Name, s.CGPA DESC;

SPOOL OFF
