CREATE OR ALTER PROCEDURE dbo.sp_Student_GetExams
    @Student_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT E.Exam_ID, E.Course_ID, C.Course_Name, E.Model_No,
           E.Total_Degree, E.Duration,
           CAST(1 AS BIT) AS Taken,
           SE.Score
    FROM dbo.Student_Exam SE
    INNER JOIN dbo.Exam   E ON E.Exam_ID   = SE.Exam_ID
    INNER JOIN dbo.Course C ON C.Course_ID = E.Course_ID
    WHERE SE.Student_ID = @Student_ID
    ORDER BY C.Course_Name, E.Model_No;
END;
GO
