CREATE TABLE Department (
     Department_Id   VARCHAR2(7) PRIMARY KEY,
     Name         VARCHAR2(100) NOT NULL
);

CREATE TABLE Program (
     Program_Id   VARCHAR2(10) PRIMARY KEY,
     Program_Name    VARCHAR2(100) NOT NULL,
     Department_Id   VARCHAR2(7) NOT NULL REFERENCES
Department(Department_Id)
);

CREATE TABLE Student (
     Student_Id   NUMBER(9) PRIMARY KEY,
     First_Name   VARCHAR2(100) NOT NULL,
     Last_Name    VARCHAR2(100) NOT NULL,
     Year_of_Study   NUMBER(2) CHECK (Year_of_Study >= 1),
     CGPA         NUMBER(3, 2) CHECK (CGPA BETWEEN 0.00 AND 4.33),
     Program_Id   VARCHAR2(10) NOT NULL REFERENCES Program(Program_Id)
);

CREATE TABLE Course (
     Course_Code VARCHAR2(8) PRIMARY KEY,
     Course_Title    VARCHAR2(100) NOT NULL,
     Credit       NUMBER(1) NOT NULL,
     Course_Hours    NUMBER(4) NOT NULL,
     Department_Id   VARCHAR2(7) NOT NULL     REFERENCES
Department(Department_Id)

);

CREATE TABLE Course_Prerequisite (
     Course_Code VARCHAR2(8) REFERENCES Course(Course_Code),
     Prerequisite     VARCHAR2(8) REFERENCES Course(Course_Code),
     PRIMARY KEY (Course_Code, Prerequisite),
     CHECK (Course_Code <> Prerequisite)
);

CREATE TABLE Instructor (
     Instructor_Id    VARCHAR2(9) PRIMARY KEY,
     First_Name    VARCHAR2(100) NOT NULL,
     Last_Name     VARCHAR2(100) NOT NULL,
     Specialty     VARCHAR2(100)
);

CREATE TABLE Section (
     Course_Code VARCHAR2(8) REFERENCES Course(Course_Code),
     Section_Id    VARCHAR2(6),
     Term          VARCHAR2(30) NOT NULL,
     Capacity      NUMBER(4) NOT NULL CHECK (Capacity > 0),
     PRIMARY KEY (Course_Code, Section_Id)
);

CREATE TABLE Enrollment (
     Student_Id    NUMBER(9) REFERENCES Student(Student_Id),
     Course_Code VARCHAR2(8),
     Section_Id    VARCHAR2(6),
     Status        VARCHAR2(10) DEFAULT 'ENROLLED' NOT NULL
               CHECK (Status IN ('ENROLLED', 'WAITLISTED', 'DROPPED',
'COMPLETED')),
     Grade         VARCHAR2(3),
     PRIMARY KEY (Student_Id, Course_Code, Section_Id),
     FOREIGN KEY (Course_Code, Section_Id) REFERENCES Section(Course_Code,
Section_Id)
);

CREATE TABLE Hold (
     Hold_Id       NUMBER(5)   PRIMARY KEY,
     Student_Id    NUMBER(9)   NOT NULL REFERENCES Student(Student_Id),

     Reason       VARCHAR2(100)       NOT NULL,
     Date_Issued DATE DEFAULT SYSDATE NOT NULL,
     Status       VARCHAR2(10)        NOT NULL CHECK (Status IN ('ACTIVE',
'CLEARED'))
);
