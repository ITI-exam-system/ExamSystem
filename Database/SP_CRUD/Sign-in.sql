CREATE OR ALTER PROCEDURE dbo.sp_Account_GetByEmail
    @Email NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1) Account_Role, User_ID, User_Name, Email
    FROM (
        SELECT N'Instructor' AS Account_Role, Instructor_ID AS User_ID, Instructor_Name AS User_Name, Email, 1 AS Priority
        FROM dbo.Instructor
        WHERE Email = @Email
        UNION ALL
        SELECT N'Student', Student_ID, Student_Name, Email, 2
        FROM dbo.Student
        WHERE Email = @Email
    ) AS accounts
    ORDER BY Priority;
END;
GO