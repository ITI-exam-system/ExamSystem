USE ExaminationSystem;
GO

/* =====================================================================
   vw_Student_Grade  -- derived attribute "Grade / Percentage"
   One row per exam taken by a student (no averaging).

   Rule:
   - Percentage = Score / Total_Degree * 100
   - Exam taken but not corrected yet (Score IS NULL) -> Percentage = NULL
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_Student_Grade
AS
SELECT
    se.Student_ID,
    s.Student_Name,
    e.Course_ID,
    c.Course_Name,
    se.Exam_ID,
    e.Model_No,
    se.Score,
    e.Total_Degree,
    CAST(se.Score * 100.0 / e.Total_Degree AS DECIMAL(5,2)) AS Percentage
FROM dbo.Student_Exam se
JOIN dbo.Student s ON s.Student_ID = se.Student_ID
JOIN dbo.Exam    e ON e.Exam_ID    = se.Exam_ID
JOIN dbo.Course  c ON c.Course_ID  = e.Course_ID;
GO

/* Quick test
SELECT * FROM dbo.vw_Student_Grade ORDER BY Student_ID, Exam_ID;
*/
