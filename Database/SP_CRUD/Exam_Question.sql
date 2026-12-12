-------------- INSERT SP --------------
CREATE PROCEDURE dbo.sp_Exam_Question_Insert
    @Exam_ID INT,
    @Question_ID INT,
    @Question_Order INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50317, 'Exam does not exist.', 1;
    END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Question WHERE Question_ID = @Question_ID)
    BEGIN
        THROW 50318, 'Question does not exist.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50345, 'Cannot add questions to an exam that students have already taken.', 1;
    END;

    IF @Question_Order NOT BETWEEN 1 AND 10
    BEGIN
        THROW 50319, 'Question Order must be between 1 and 10.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50320, 'Question already exists in this Exam.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_Order = @Question_Order
    )
    BEGIN
        THROW 50321, 'This Question Order is already used in this Exam.', 1;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Exam E
        INNER JOIN dbo.Question Q
            ON E.Course_ID = Q.Course_ID
        WHERE E.Exam_ID = @Exam_ID
          AND Q.Question_ID = @Question_ID
    )
    BEGIN
        THROW 50322, 'Question must belong to the same Course as the Exam.', 1;
    END;

    IF NOT EXISTS (
       SELECT 1
       FROM dbo.Model_Answer
       WHERE Question_ID = @Question_ID
    )
       THROW 50349, 'Question must have a model answer before being added to an exam.', 1;

    INSERT INTO dbo.Exam_Question (Exam_ID, Question_ID, Question_Order)
    VALUES (@Exam_ID, @Question_ID, @Question_Order);

    SELECT Exam_ID, Question_ID, Question_Order
    FROM dbo.Exam_Question
    WHERE Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;
END;
GO

-------------- SELECT SP --------------
CREATE PROCEDURE dbo.sp_Exam_Question_Select
    @Exam_ID     INT = NULL,
    @Question_ID INT = NULL
AS
BEGIN
    SELECT
        EQ.Exam_ID,
        EQ.Question_ID,
        Q.Question_Text,
        EQ.Question_Order,
        Q.Grade
    FROM dbo.Exam_Question EQ
    INNER JOIN dbo.Question Q
        ON EQ.Question_ID = Q.Question_ID
    WHERE (@Exam_ID IS NULL OR EQ.Exam_ID = @Exam_ID)
      AND (@Question_ID IS NULL OR EQ.Question_ID = @Question_ID)
    ORDER BY EQ.Exam_ID, EQ.Question_Order;
END;
GO

-------------- UPDATE SP --------------
CREATE PROCEDURE dbo.sp_Exam_Question_Update
    @Exam_ID INT,
    @Question_ID INT,
    @Question_Order INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50323, 'Exam Question does not exist.', 1;
    END;

    IF @Question_Order NOT BETWEEN 1 AND 10
    BEGIN
        THROW 50324, 'Question Order must be between 1 and 10.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_Order = @Question_Order
          AND Question_ID <> @Question_ID
    )
    BEGIN
        THROW 50325, 'This Question Order is already used.', 1;
    END;

    IF EXISTS (
       SELECT 1
       FROM dbo.Student_Exam
       WHERE Exam_ID = @Exam_ID
    )
       THROW 50326, 'Cannot modify exam questions after students have started the exam.', 1;

    UPDATE dbo.Exam_Question
    SET Question_Order = @Question_Order
    WHERE Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;

    SELECT Exam_ID, Question_ID, Question_Order
    FROM dbo.Exam_Question
    WHERE Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;
END;
GO

-------------- DELETE SP --------------
CREATE PROCEDURE dbo.sp_Exam_Question_Delete
    @Exam_ID INT,
    @Question_ID INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50327, 'Exam Question does not exist.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Answer
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
          AND Selected_Choice_ID IS NOT NULL
    )
    BEGIN
        THROW 50328, 'Cannot delete this question because students have answered it.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Student_Exam WHERE Exam_ID = @Exam_ID)
    BEGIN
        THROW 50346, 'Cannot remove questions from an exam that students have already taken.', 1;
    END;

    DELETE FROM dbo.Exam_Question
    WHERE Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;

    SELECT 1 AS RowsAffected;
END;
GO
