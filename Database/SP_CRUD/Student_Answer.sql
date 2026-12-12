-------------- INSERT SP --------------
CREATE PROCEDURE dbo.sp_Student_Answer_Insert
    @Student_ID INT,
    @Exam_ID INT,
    @Question_ID INT,
    @Selected_Choice_ID INT = NULL
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
    )
    BEGIN
        THROW 50336, 'Student is not registered in this Exam.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
          AND Score IS NOT NULL
    )
    BEGIN
        THROW 50347, 'This exam attempt was already corrected; answers cannot be added.', 1;
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50337, 'Question does not belong to this Exam.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Answer
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50338, 'Student has already answered this Question.', 1;
    END;

    IF @Selected_Choice_ID IS NOT NULL
       AND NOT EXISTS (
           SELECT 1
           FROM dbo.Choice
           WHERE Choice_ID = @Selected_Choice_ID
             AND Question_ID = @Question_ID
       )
    BEGIN
        THROW 50339, 'Selected Choice does not belong to this Question.', 1;
    END;

    INSERT INTO dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Selected_Choice_ID)
    VALUES (@Student_ID, @Exam_ID, @Question_ID, @Selected_Choice_ID);

    SELECT Student_ID, Exam_ID, Question_ID, Selected_Choice_ID
    FROM dbo.Student_Answer
    WHERE Student_ID = @Student_ID
      AND Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;
END;
GO

-------------- SELECT SP --------------
CREATE PROCEDURE dbo.sp_Student_Answer_Select
    @Student_ID  INT = NULL,
    @Exam_ID     INT = NULL,
    @Question_ID INT = NULL
AS
BEGIN
    SELECT
        SA.Student_ID,
        S.Student_Name,
        SA.Exam_ID,
        SA.Question_ID,
        Q.Question_Text,
        SA.Selected_Choice_ID,
        C.Choice_Text
    FROM dbo.Student_Answer SA
    INNER JOIN dbo.Student S
        ON SA.Student_ID = S.Student_ID
    INNER JOIN dbo.Question Q
        ON SA.Question_ID = Q.Question_ID
    LEFT JOIN dbo.Choice C
        ON SA.Selected_Choice_ID = C.Choice_ID
       AND SA.Question_ID = C.Question_ID
    WHERE (@Student_ID IS NULL OR SA.Student_ID = @Student_ID)
      AND (@Exam_ID IS NULL OR SA.Exam_ID = @Exam_ID)
      AND (@Question_ID IS NULL OR SA.Question_ID = @Question_ID)
    ORDER BY SA.Exam_ID, SA.Student_ID, SA.Question_ID;
END;
GO

-------------- UPDATE SP --------------
CREATE PROCEDURE dbo.sp_Student_Answer_Update
    @Student_ID INT,
    @Exam_ID INT,
    @Question_ID INT,
    @Selected_Choice_ID INT = NULL
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_Answer
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50340, 'Student Answer does not exist.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
          AND Score IS NOT NULL
    )
    BEGIN
        THROW 50348, 'This exam attempt was already corrected; answers cannot be changed.', 1;
    END;

    IF @Selected_Choice_ID IS NOT NULL
       AND NOT EXISTS (
           SELECT 1
           FROM dbo.Choice
           WHERE Choice_ID = @Selected_Choice_ID
             AND Question_ID = @Question_ID
       )
    BEGIN
        THROW 50341, 'Selected Choice does not belong to this Question.', 1;
    END;

    UPDATE dbo.Student_Answer
    SET Selected_Choice_ID = @Selected_Choice_ID
    WHERE Student_ID = @Student_ID
      AND Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;

    SELECT Student_ID, Exam_ID, Question_ID, Selected_Choice_ID
    FROM dbo.Student_Answer
    WHERE Student_ID = @Student_ID
      AND Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;
END;
GO

-------------- DELETE SP --------------
CREATE PROCEDURE dbo.sp_Student_Answer_Delete
    @Student_ID INT,
    @Exam_ID INT,
    @Question_ID INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.Student_Answer
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID
    )
    BEGIN
        THROW 50342, 'Student Answer does not exist.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Student_Exam
        WHERE Student_ID = @Student_ID
          AND Exam_ID = @Exam_ID
          AND Score IS NOT NULL
    )
    BEGIN
        THROW 50349, 'This exam attempt was already corrected; answers cannot be deleted.', 1;
    END;

    DELETE FROM dbo.Student_Answer
    WHERE Student_ID = @Student_ID
      AND Exam_ID = @Exam_ID
      AND Question_ID = @Question_ID;

    SELECT 1 AS RowsAffected;
END;
GO
