CREATE OR ALTER PROCEDURE dbo.sp_Instructor_GetCourses
    @Instructor_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        C.Course_ID,
        C.Course_Name,
        D.Department_Name,
        (SELECT COUNT(*) FROM dbo.Student_Course SC
         WHERE SC.Course_ID = C.Course_ID) AS Student_Count,
        (SELECT COUNT(*) FROM dbo.Exam E
         WHERE E.Course_ID = C.Course_ID) AS Exam_Count
    FROM dbo.Instructor_Course IC
    INNER JOIN dbo.Course C ON C.Course_ID = IC.Course_ID
    INNER JOIN dbo.Department D ON D.Department_ID = C.Department_ID
    WHERE IC.Instructor_ID = @Instructor_ID
    ORDER BY C.Course_Name;
END;
GO
