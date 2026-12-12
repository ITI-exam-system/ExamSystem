-------------- INSERT SP --------------
CREATE PROCEDURE dbo.sp_Student_Exam_Insert
    @Student_ID INT,
    @Exam_ID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE Student_ID = @Student_ID)
    BEGIN
        THROW 50328, 'Student does not exist.', 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50329, 'Exam does not exist.', 1;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_Course SC
        JOIN dbo.Exam E ON E.Course_ID = SC.Course_ID
        WHERE SC.Student_ID = @Student_ID
        AND E.Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50352, 'Student is not enrolled in this course.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50330, 'Student has already taken this Exam.', 1;
    END;

    INSERT INTO dbo.Student_Exam (Student_ID, Exam_ID, Score)
    VALUES (@Student_ID, @Exam_ID, NULL);

    SELECT Student_ID, Exam_ID, Score
    FROM dbo.Student_Exam
    WHERE Student_ID = @Student_ID
      AND Exam_ID = @Exam_ID;
END;
GO

-------------- SELECT SP --------------
CREATE PROCEDURE dbo.sp_Student_Exam_Select
    @Student_ID INT = NULL,
    @Exam_ID    INT = NULL
AS
BEGIN
    SELECT
        SE.Student_ID,
        S.Student_Name,
        SE.Exam_ID,
        E.Course_ID,
        E.Model_No,
        SE.Score
    FROM dbo.Student_Exam SE
    INNER JOIN dbo.Student S
        ON SE.Student_ID = S.Student_ID
    INNER JOIN dbo.Exam E
        ON SE.Exam_ID = E.Exam_ID
    WHERE (@Student_ID IS NULL OR SE.Student_ID = @Student_ID)
      AND (@Exam_ID IS NULL OR SE.Exam_ID = @Exam_ID)
    ORDER BY SE.Exam_ID, SE.Student_ID;
END;
GO

-------------- UPDATE SP --------------
CREATE PROCEDURE dbo.sp_Student_Exam_Update
    @Student_ID INT,
    @Exam_ID INT,
    @Score INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50331, 'Student Exam record does not exist.', 1;
    END;

    THROW 50334, 'Score can only be updated through sp_Exam_Correct.', 1;
END;
GO

-------------- DELETE SP --------------
CREATE PROCEDURE dbo.sp_Student_Exam_Delete
    @Student_ID INT,
    @Exam_ID INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50334, 'Student Exam record does not exist.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Answer
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50335, 'Cannot delete this attempt because student answers exist.', 1;
    END;

    DELETE FROM dbo.Student_Exam
    WHERE Student_ID = @Student_ID
      AND Exam_ID = @Exam_ID;

    SELECT 1 AS RowsAffected;
END;
GO
