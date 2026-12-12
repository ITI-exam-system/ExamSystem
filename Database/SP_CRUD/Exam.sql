-------------- INSERT SP --------------
CREATE PROCEDURE dbo.sp_Exam_Insert
    @Course_ID INT,
    @Model_No INT,
    @Total_Degree INT,
    @Duration INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE Course_ID = @Course_ID)
    BEGIN
        THROW 50308, 'Course does not exist.', 1;
    END;

    IF @Model_No <= 0 OR @Total_Degree <= 0 OR @Duration <= 0
    BEGIN
        THROW 50309, 'Model No, Total Degree and Duration must be greater than zero.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Exam
        WHERE Course_ID = @Course_ID
          AND Model_No = @Model_No
    )
    BEGIN
        THROW 50310, 'This Exam Model already exists for this Course.', 1;
    END;

    INSERT INTO dbo.Exam (Course_ID, Model_No, Total_Degree, Duration)
    VALUES (@Course_ID, @Model_No, @Total_Degree, @Duration);

    SELECT Exam_ID, Course_ID, Model_No, Total_Degree, Duration
    FROM dbo.Exam
    WHERE Exam_ID = SCOPE_IDENTITY();
END;
GO

-------------- SELECT SP --------------
CREATE PROCEDURE dbo.sp_Exam_Select
    @Exam_ID   INT = NULL,
    @Course_ID INT = NULL
AS
BEGIN
    SELECT
        E.Exam_ID,
        E.Course_ID,
        C.Course_Name,
        E.Model_No,
        E.Total_Degree,
        E.Duration
    FROM dbo.Exam E
    INNER JOIN dbo.Course C
        ON E.Course_ID = C.Course_ID
    WHERE (@Exam_ID IS NULL OR E.Exam_ID = @Exam_ID)
      AND (@Course_ID IS NULL OR E.Course_ID = @Course_ID)
    ORDER BY E.Course_ID, E.Model_No;
END;
GO

-------------- UPDATE SP --------------
CREATE PROCEDURE dbo.sp_Exam_Update
    @Exam_ID INT,
    @Course_ID INT,
    @Model_No INT,
    @Total_Degree INT,
    @Duration INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50311, 'Exam does not exist.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50344, 'Cannot edit an exam that students have already taken.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Exam_Question WHERE Exam_ID = @Exam_ID)
       AND @Course_ID <> (SELECT Course_ID FROM dbo.Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50343, 'Cannot change the course of an exam that already has questions.', 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE Course_ID = @Course_ID)
    BEGIN
        THROW 50312, 'Course does not exist.', 1;
    END;

    IF @Model_No <= 0 OR @Total_Degree <= 0 OR @Duration <= 0
    BEGIN
        THROW 50313, 'Model No, Total Degree and Duration must be greater than zero.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Exam
        WHERE Course_ID = @Course_ID
          AND Model_No = @Model_No
          AND Exam_ID <> @Exam_ID
    )
    BEGIN
        THROW 50314, 'This Exam Model already exists for this Course.', 1;
    END;

    IF EXISTS (
    SELECT 1
    FROM dbo.Exam_Question EQ
    JOIN dbo.Question Q ON Q.Question_ID = EQ.Question_ID
    WHERE EQ.Exam_ID = @Exam_ID
    )
    AND @Total_Degree <> (
    SELECT SUM(Q.Grade)
    FROM dbo.Exam_Question EQ
    JOIN dbo.Question Q ON Q.Question_ID = EQ.Question_ID
    WHERE EQ.Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50347, 'Total Degree must equal the sum of question grades.', 1;
    END;

    UPDATE dbo.Exam
    SET Course_ID    = @Course_ID,
        Model_No     = @Model_No,
        Total_Degree = @Total_Degree,
        Duration     = @Duration
    WHERE Exam_ID = @Exam_ID;

    SELECT Exam_ID, Course_ID, Model_No, Total_Degree, Duration
    FROM dbo.Exam
    WHERE Exam_ID = @Exam_ID;
END;
GO

-------------- DELETE SP --------------
CREATE PROCEDURE dbo.sp_Exam_Delete
    @Exam_ID INT
AS
BEGIN
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50315, 'Exam does not exist.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50316, 'Cannot delete an exam that students have already taken.', 1;
    END;

    BEGIN TRANSACTION;
        DELETE FROM dbo.Exam_Question WHERE Exam_ID = @Exam_ID;
        DELETE FROM dbo.Exam          WHERE Exam_ID = @Exam_ID;
    COMMIT TRANSACTION;

    SELECT 1 AS RowsAffected;
END;
GO
