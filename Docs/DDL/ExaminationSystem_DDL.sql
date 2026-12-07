

IF DB_ID(N'ExaminationSystem') IS NULL
    CREATE DATABASE ExaminationSystem;
GO
USE ExaminationSystem;
GO

/* ---------------------------------------------------------------------
   0) Reset: drop tables in reverse dependency order
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS dbo.Student_Answer;
DROP TABLE IF EXISTS dbo.Student_Exam;
DROP TABLE IF EXISTS dbo.Exam_Question;
DROP TABLE IF EXISTS dbo.Exam;
DROP TABLE IF EXISTS dbo.Model_Answer;
DROP TABLE IF EXISTS dbo.Choice;
DROP TABLE IF EXISTS dbo.Question;
DROP TABLE IF EXISTS dbo.Question_Type;
DROP TABLE IF EXISTS dbo.Student_Course;
DROP TABLE IF EXISTS dbo.Instructor_Course;
DROP TABLE IF EXISTS dbo.Topic;
DROP TABLE IF EXISTS dbo.Course;
DROP TABLE IF EXISTS dbo.Student;
DROP TABLE IF EXISTS dbo.Instructor;
DROP TABLE IF EXISTS dbo.Department;
DROP TABLE IF EXISTS dbo.Branch;
DROP TABLE IF EXISTS dbo.ITI;
GO

/* ---------------------------------------------------------------------
   1) Organization
   --------------------------------------------------------------------- */
CREATE TABLE dbo.ITI (
    ITI_ID    INT IDENTITY(1,1) NOT NULL,
    ITI_Name  NVARCHAR(100)     NOT NULL,
    CONSTRAINT PK_ITI PRIMARY KEY (ITI_ID)
);
GO

CREATE TABLE dbo.Branch (
    Branch_ID    INT IDENTITY(1,1) NOT NULL,
    Branch_Name  NVARCHAR(100)     NOT NULL,
    Location     NVARCHAR(150)     NOT NULL,
    ITI_ID       INT               NOT NULL,
    CONSTRAINT PK_Branch PRIMARY KEY (Branch_ID),
    CONSTRAINT FK_Branch_ITI FOREIGN KEY (ITI_ID) REFERENCES dbo.ITI (ITI_ID)
);
GO

CREATE TABLE dbo.Department (
    Department_ID    INT IDENTITY(1,1) NOT NULL,
    Department_Name  NVARCHAR(100)     NOT NULL,
    Branch_ID        INT               NOT NULL,
    CONSTRAINT PK_Department PRIMARY KEY (Department_ID),
    CONSTRAINT FK_Department_Branch FOREIGN KEY (Branch_ID) REFERENCES dbo.Branch (Branch_ID)
);
GO

CREATE TABLE dbo.Instructor (
    Instructor_ID    INT IDENTITY(1,1) NOT NULL,
    Instructor_Name  NVARCHAR(100)     NOT NULL,
    Email            NVARCHAR(150)     NOT NULL,
    Department_ID    INT               NOT NULL,
    CONSTRAINT PK_Instructor PRIMARY KEY (Instructor_ID),
    CONSTRAINT UQ_Instructor_Email UNIQUE (Email),
    CONSTRAINT FK_Instructor_Department FOREIGN KEY (Department_ID) REFERENCES dbo.Department (Department_ID)
);
GO

CREATE TABLE dbo.Student (
    Student_ID     INT IDENTITY(1,1) NOT NULL,
    Student_Name   NVARCHAR(100)     NOT NULL,
    Email          NVARCHAR(150)     NOT NULL,
    Department_ID  INT               NOT NULL,
    CONSTRAINT PK_Student PRIMARY KEY (Student_ID),
    CONSTRAINT UQ_Student_Email UNIQUE (Email),
    CONSTRAINT FK_Student_Department FOREIGN KEY (Department_ID) REFERENCES dbo.Department (Department_ID)
);
GO

/* ---------------------------------------------------------------------
   2) Courses
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Course (
    Course_ID      INT IDENTITY(1,1) NOT NULL,
    Course_Name    NVARCHAR(100)     NOT NULL,
    Department_ID  INT               NOT NULL,
    CONSTRAINT PK_Course PRIMARY KEY (Course_ID),
    CONSTRAINT FK_Course_Department FOREIGN KEY (Department_ID) REFERENCES dbo.Department (Department_ID)
);
GO

CREATE TABLE dbo.Topic (
    Topic_ID    INT IDENTITY(1,1) NOT NULL,
    Topic_Name  NVARCHAR(100)     NOT NULL,
    Course_ID   INT               NOT NULL,
    CONSTRAINT PK_Topic PRIMARY KEY (Topic_ID),
    CONSTRAINT FK_Topic_Course FOREIGN KEY (Course_ID) REFERENCES dbo.Course (Course_ID)
);
GO

CREATE TABLE dbo.Instructor_Course (
    Instructor_ID  INT NOT NULL,
    Course_ID      INT NOT NULL,
    CONSTRAINT PK_Instructor_Course PRIMARY KEY (Instructor_ID, Course_ID),
    CONSTRAINT FK_InstructorCourse_Instructor FOREIGN KEY (Instructor_ID) REFERENCES dbo.Instructor (Instructor_ID),
    CONSTRAINT FK_InstructorCourse_Course     FOREIGN KEY (Course_ID)     REFERENCES dbo.Course (Course_ID)
);
GO

CREATE TABLE dbo.Student_Course (
    Student_ID  INT NOT NULL,
    Course_ID   INT NOT NULL,
    CONSTRAINT PK_Student_Course PRIMARY KEY (Student_ID, Course_ID),
    CONSTRAINT FK_StudentCourse_Student FOREIGN KEY (Student_ID) REFERENCES dbo.Student (Student_ID),
    CONSTRAINT FK_StudentCourse_Course  FOREIGN KEY (Course_ID)  REFERENCES dbo.Course (Course_ID)
);
GO

/* ---------------------------------------------------------------------
   3) Question bank
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Question_Type (
    Type_ID    INT          NOT NULL,          -- fixed rows: 1 = True/False, 2 = MCQ
    Type_Name  NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_Question_Type PRIMARY KEY (Type_ID),
    CONSTRAINT UQ_Question_Type_Name UNIQUE (Type_Name),
    CONSTRAINT CK_Question_Type_ID CHECK (Type_ID IN (1, 2))
);
GO

CREATE TABLE dbo.Question (
    Question_ID    INT IDENTITY(1,1) NOT NULL,
    Question_Text  NVARCHAR(500)     NOT NULL,
    Grade          INT               NOT NULL,
    Type_ID        INT               NOT NULL,
    Course_ID      INT               NOT NULL,
    CONSTRAINT PK_Question PRIMARY KEY (Question_ID),
    CONSTRAINT CK_Question_Grade CHECK (Grade > 0),
    CONSTRAINT FK_Question_Type   FOREIGN KEY (Type_ID)   REFERENCES dbo.Question_Type (Type_ID),
    CONSTRAINT FK_Question_Course FOREIGN KEY (Course_ID) REFERENCES dbo.Course (Course_ID)
);
GO

CREATE TABLE dbo.Choice (
    Choice_ID    INT IDENTITY(1,1) NOT NULL,
    Choice_Text  NVARCHAR(300)     NOT NULL,
    Question_ID  INT               NOT NULL,
    CONSTRAINT PK_Choice PRIMARY KEY (Choice_ID),
    -- lets other tables reference "this choice AND this question" together
    CONSTRAINT UQ_Choice_Choice_Question UNIQUE (Choice_ID, Question_ID),
    CONSTRAINT FK_Choice_Question FOREIGN KEY (Question_ID) REFERENCES dbo.Question (Question_ID)
);
GO

CREATE TABLE dbo.Model_Answer (
    Question_ID        INT NOT NULL,
    Correct_Choice_ID  INT NOT NULL,
    CONSTRAINT PK_Model_Answer PRIMARY KEY (Question_ID),          -- one model answer per question
    CONSTRAINT FK_ModelAnswer_Question FOREIGN KEY (Question_ID) REFERENCES dbo.Question (Question_ID),
    -- the correct choice must belong to the same question
    CONSTRAINT FK_ModelAnswer_Choice FOREIGN KEY (Correct_Choice_ID, Question_ID)
        REFERENCES dbo.Choice (Choice_ID, Question_ID)
);
GO

/* ---------------------------------------------------------------------
   4) Exams
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Exam (
    Exam_ID       INT IDENTITY(1,1) NOT NULL,   -- unique across all courses
    Course_ID     INT               NOT NULL,
    Model_No      INT               NOT NULL,
    Total_Degree  INT               NOT NULL,
    Duration      INT               NOT NULL,   -- minutes
    CONSTRAINT PK_Exam PRIMARY KEY (Exam_ID),
    CONSTRAINT UQ_Exam_Course_Model UNIQUE (Course_ID, Model_No),
    CONSTRAINT CK_Exam_Total_Degree CHECK (Total_Degree > 0),
    CONSTRAINT CK_Exam_Duration CHECK (Duration > 0),
    CONSTRAINT FK_Exam_Course FOREIGN KEY (Course_ID) REFERENCES dbo.Course (Course_ID)
);
GO

CREATE TABLE dbo.Exam_Question (
    Exam_ID         INT NOT NULL,
    Question_ID     INT NOT NULL,
    Question_Order  INT NOT NULL,
    CONSTRAINT PK_Exam_Question PRIMARY KEY (Exam_ID, Question_ID),
    CONSTRAINT UQ_Exam_Question_Order UNIQUE (Exam_ID, Question_Order),
    CONSTRAINT CK_Exam_Question_Order CHECK (Question_Order BETWEEN 1 AND 10),
    CONSTRAINT FK_ExamQuestion_Exam     FOREIGN KEY (Exam_ID)     REFERENCES dbo.Exam (Exam_ID),
    CONSTRAINT FK_ExamQuestion_Question FOREIGN KEY (Question_ID) REFERENCES dbo.Question (Question_ID)
);
GO

CREATE TABLE dbo.Student_Exam (
    Student_ID  INT NOT NULL,
    Exam_ID     INT NOT NULL,
    Score       INT NULL,                         -- NULL until sp_Exam_Correct runs
    CONSTRAINT PK_Student_Exam PRIMARY KEY (Student_ID, Exam_ID),   -- one attempt per exam
    CONSTRAINT CK_Student_Exam_Score CHECK (Score >= 0),
    CONSTRAINT FK_StudentExam_Student FOREIGN KEY (Student_ID) REFERENCES dbo.Student (Student_ID),
    CONSTRAINT FK_StudentExam_Exam    FOREIGN KEY (Exam_ID)    REFERENCES dbo.Exam (Exam_ID)
);
GO

CREATE TABLE dbo.Student_Answer (
    Student_ID         INT NOT NULL,
    Exam_ID            INT NOT NULL,
    Question_ID        INT NOT NULL,
    Selected_Choice_ID INT NULL,                  -- NULL = question left unanswered
    CONSTRAINT PK_Student_Answer PRIMARY KEY (Student_ID, Exam_ID, Question_ID),
    -- the student really took this exam
    CONSTRAINT FK_StudentAnswer_StudentExam FOREIGN KEY (Student_ID, Exam_ID)
        REFERENCES dbo.Student_Exam (Student_ID, Exam_ID),
    -- the question really belongs to this exam
    CONSTRAINT FK_StudentAnswer_ExamQuestion FOREIGN KEY (Exam_ID, Question_ID)
        REFERENCES dbo.Exam_Question (Exam_ID, Question_ID),
    -- the selected choice must belong to the same question
    CONSTRAINT FK_StudentAnswer_Choice FOREIGN KEY (Selected_Choice_ID, Question_ID)
        REFERENCES dbo.Choice (Choice_ID, Question_ID)
);
GO


/* =====================================================================
   SAMPLE DATA  (4 records per table; Question_Type has its 2 fixed rows,
   Choice / Exam_Question / Student_Answer have more rows so the data
   stays consistent)
   ===================================================================== */

-- ITI
SET IDENTITY_INSERT dbo.ITI ON;
INSERT INTO dbo.ITI (ITI_ID, ITI_Name) VALUES
    (1, N'Information Technology Institute'),
    (2, N'ITI Digital Academy'),
    (3, N'ITI Smart Campus'),
    (4, N'ITI Regional Center');
SET IDENTITY_INSERT dbo.ITI OFF;
GO

-- Branch
SET IDENTITY_INSERT dbo.Branch ON;
INSERT INTO dbo.Branch (Branch_ID, Branch_Name, Location, ITI_ID) VALUES
    (1, N'Smart Village', N'Giza', 1),
    (2, N'Alexandria',    N'Alexandria', 1),
    (3, N'Assiut',        N'Assiut',     2),
    (4, N'Mansoura',      N'Mansoura',   2);
SET IDENTITY_INSERT dbo.Branch OFF;
GO

-- Department
SET IDENTITY_INSERT dbo.Department ON;
INSERT INTO dbo.Department (Department_ID, Department_Name, Branch_ID) VALUES
    (1, N'Software Development', 1),
    (2, N'Data Science',         1),
    (3, N'Cyber Security',       2),
    (4, N'Open Source',          3);
SET IDENTITY_INSERT dbo.Department OFF;
GO

-- Instructor
SET IDENTITY_INSERT dbo.Instructor ON;
INSERT INTO dbo.Instructor (Instructor_ID, Instructor_Name, Email, Department_ID) VALUES
    (1, N'Ahmed Hassan',  N'ahmed.hassan@iti.gov.eg',  1),
    (2, N'Sara Mahmoud',  N'sara.mahmoud@iti.gov.eg',  2),
    (3, N'Khaled Ibrahim', N'khaled.ibrahim@iti.gov.eg', 3),
    (4, N'Nour Samir',    N'nour.samir@iti.gov.eg',    1);
SET IDENTITY_INSERT dbo.Instructor OFF;
GO

-- Student
SET IDENTITY_INSERT dbo.Student ON;
INSERT INTO dbo.Student (Student_ID, Student_Name, Email, Department_ID) VALUES
    (1, N'Mona Ali',     N'mona.ali@mail.com',     1),
    (2, N'Omar Khaled',  N'omar.khaled@mail.com',  1),
    (3, N'Youssef Adel', N'youssef.adel@mail.com', 2),
    (4, N'Hana Tarek',   N'hana.tarek@mail.com',   2);
SET IDENTITY_INSERT dbo.Student OFF;
GO

-- Course
SET IDENTITY_INSERT dbo.Course ON;
INSERT INTO dbo.Course (Course_ID, Course_Name, Department_ID) VALUES
    (1, N'SQL Server',       1),
    (2, N'Python for Data',  2),
    (3, N'C# Programming',   1),
    (4, N'Network Security', 3);
SET IDENTITY_INSERT dbo.Course OFF;
GO

-- Topic
SET IDENTITY_INSERT dbo.Topic ON;
INSERT INTO dbo.Topic (Topic_ID, Topic_Name, Course_ID) VALUES
    (1, N'Joins',              1),
    (2, N'Stored Procedures',  1),
    (3, N'Pandas Basics',      2),
    (4, N'OOP Concepts',       3);
SET IDENTITY_INSERT dbo.Topic OFF;
GO

-- Instructor_Course
INSERT INTO dbo.Instructor_Course (Instructor_ID, Course_ID) VALUES
    (1, 1),
    (2, 2),
    (3, 4),
    (4, 3);
GO

-- Student_Course
INSERT INTO dbo.Student_Course (Student_ID, Course_ID) VALUES
    (1, 1),
    (2, 1),
    (3, 2),
    (4, 2);
GO

-- Question_Type (fixed rows)
INSERT INTO dbo.Question_Type (Type_ID, Type_Name) VALUES
    (1, N'True/False'),
    (2, N'MCQ');
GO

-- Question  (1 = True/False, 2 = MCQ)
SET IDENTITY_INSERT dbo.Question ON;
INSERT INTO dbo.Question (Question_ID, Question_Text, Grade, Type_ID, Course_ID) VALUES
    (1, N'INNER JOIN returns only the matching rows from both tables.',        1, 1, 1),
    (2, N'Which keyword removes duplicate rows from a SELECT result?',          2, 2, 1),
    (3, N'A pandas DataFrame can hold columns of different data types.',        1, 1, 2),
    (4, N'Which Python library is mostly used for working with data frames?',   2, 2, 2);
SET IDENTITY_INSERT dbo.Question OFF;
GO

-- Choice  (Q1: True/False = 2 choices, Q2: MCQ = 4 choices)
SET IDENTITY_INSERT dbo.Choice ON;
INSERT INTO dbo.Choice (Choice_ID, Choice_Text, Question_ID) VALUES
    (1, N'True',      1),
    (2, N'False',     1),
    (3, N'DISTINCT',  2),
    (4, N'UNIQUE',    2),
    (5, N'GROUP',     2),
    (6, N'TOP',       2),
    (7, N'True',      3),
    (8, N'False',     3),
    (9, N'pandas',    4),
    (10, N'Flask',    4),
    (11, N'Django',   4),
    (12, N'Pygame',   4);
SET IDENTITY_INSERT dbo.Choice OFF;
GO

-- Model_Answer
INSERT INTO dbo.Model_Answer (Question_ID, Correct_Choice_ID) VALUES
    (1, 1),         -- Q1 -> True
    (2, 3),         -- Q2 -> DISTINCT
    (3, 7),         -- Q3 -> True
    (4, 9);         -- Q4 -> pandas
GO

-- Exam  (course 1 has 2 models; Total_Degree = 1 + 2)
SET IDENTITY_INSERT dbo.Exam ON;
INSERT INTO dbo.Exam (Exam_ID, Course_ID, Model_No, Total_Degree, Duration) VALUES
    (1, 1, 1, 3, 60),
    (2, 1, 2, 3, 60),
    (3, 2, 1, 3, 45),   -- course 2 also has 2 models
    (4, 2, 2, 3, 45);
SET IDENTITY_INSERT dbo.Exam OFF;
GO

-- Exam_Question
INSERT INTO dbo.Exam_Question (Exam_ID, Question_ID, Question_Order) VALUES
    (1, 1, 1),
    (1, 2, 2),
    (2, 2, 1),
    (2, 1, 2),
    (3, 3, 1),
    (3, 4, 2),
    (4, 4, 1),
    (4, 3, 2);
GO

-- Student_Exam
INSERT INTO dbo.Student_Exam (Student_ID, Exam_ID, Score) VALUES
    (1, 1, 3),      -- Mona took exam 1: both answers correct
    (2, 2, 0),      -- Omar took exam 2: one wrong, one unanswered
    (3, 3, 3),      -- Youssef took exam 3: both correct
    (4, 4, 2);      -- Hana took exam 4: Q4 correct (2), Q3 wrong (0)
GO

-- Student_Answer  (Student_ID, Exam_ID, Question_ID, Selected_Choice_ID; NULL = left unanswered)
INSERT INTO dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Selected_Choice_ID) VALUES
    (1, 1, 1, 1),
    (1, 1, 2, 3),
    (2, 2, 1, 2),
    (2, 2, 2, NULL),
    (3, 3, 3, 7),
    (3, 3, 4, 9),
    (4, 4, 4, 9),
    (4, 4, 3, 8);
GO


/* ---------------------------------------------------------------------
   Quick check: row count per table
   --------------------------------------------------------------------- */
SELECT 'ITI' AS TableName, COUNT(*) AS Total FROM dbo.ITI
UNION ALL SELECT 'Branch',            COUNT(*) FROM dbo.Branch
UNION ALL SELECT 'Department',        COUNT(*) FROM dbo.Department
UNION ALL SELECT 'Instructor',        COUNT(*) FROM dbo.Instructor
UNION ALL SELECT 'Student',           COUNT(*) FROM dbo.Student
UNION ALL SELECT 'Course',            COUNT(*) FROM dbo.Course
UNION ALL SELECT 'Topic',             COUNT(*) FROM dbo.Topic
UNION ALL SELECT 'Instructor_Course', COUNT(*) FROM dbo.Instructor_Course
UNION ALL SELECT 'Student_Course',    COUNT(*) FROM dbo.Student_Course
UNION ALL SELECT 'Question_Type',     COUNT(*) FROM dbo.Question_Type
UNION ALL SELECT 'Question',          COUNT(*) FROM dbo.Question
UNION ALL SELECT 'Choice',            COUNT(*) FROM dbo.Choice
UNION ALL SELECT 'Model_Answer',      COUNT(*) FROM dbo.Model_Answer
UNION ALL SELECT 'Exam',              COUNT(*) FROM dbo.Exam
UNION ALL SELECT 'Exam_Question',     COUNT(*) FROM dbo.Exam_Question
UNION ALL SELECT 'Student_Exam',      COUNT(*) FROM dbo.Student_Exam
UNION ALL SELECT 'Student_Answer',    COUNT(*) FROM dbo.Student_Answer;
GO
