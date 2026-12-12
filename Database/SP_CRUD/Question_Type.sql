-------------- INSERT SP --------------
CREATE PROCEDURE dbo.sp_Question_Type_Insert
    @Type_ID INT,
    @Type_Name NVARCHAR(30)
AS
BEGIN
    IF @Type_ID IS NULL OR @Type_ID NOT IN (1, 2)
    BEGIN
        THROW 50301, 'Invalid Question Type. Only MCQ and T/F are allowed.', 1;
    END;

    IF (@Type_ID = 1 AND @Type_Name <> N'True/False')
        OR (@Type_ID = 2 AND @Type_Name <> N'MCQ')
    BEGIN
        THROW 50304, 'Question Type ID does not match its name.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Question_Type WHERE Type_ID = @Type_ID)
    BEGIN
        THROW 50302, 'Question Type ID already exists.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Question_Type WHERE Type_Name = @Type_Name)
    BEGIN
        THROW 50303, 'Question Type Name already exists.', 1;
    END;

    INSERT INTO dbo.Question_Type (Type_ID, Type_Name)
    VALUES (@Type_ID, @Type_Name);

    SELECT Type_ID, Type_Name
    FROM dbo.Question_Type
    WHERE Type_ID = @Type_ID;
END;
GO

-------------- SELECT SP --------------
CREATE PROCEDURE dbo.sp_Question_Type_Select
    @Type_ID INT = NULL
AS
BEGIN
    SELECT Type_ID, Type_Name
    FROM dbo.Question_Type
    WHERE (@Type_ID IS NULL OR Type_ID = @Type_ID)
    ORDER BY Type_ID;
END;
GO

-------------- UPDATE SP --------------
CREATE PROCEDURE dbo.sp_Question_Type_Update
    @Type_ID INT,
    @Type_Name NVARCHAR(30)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Question_Type WHERE Type_ID = @Type_ID)
    BEGIN
        THROW 50304, 'Question Type does not exist.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Question_Type
        WHERE Type_Name = @Type_Name
          AND Type_ID <> @Type_ID
    )
    BEGIN
        THROW 50305, 'Question Type Name already exists.', 1;
    END;

    IF @Type_ID IN (1, 2)
    BEGIN
        THROW 50306, 'Cannot update fixed Question Types.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo.Question_Type
        WHERE Type_Name = @Type_Name
          AND Type_ID <> @Type_ID
    )
    BEGIN
        THROW 50307, 'Question Type Name already exists.', 1;
    END;

    UPDATE dbo.Question_Type
    SET Type_Name = @Type_Name
    WHERE Type_ID = @Type_ID;

    SELECT Type_ID, Type_Name
    FROM dbo.Question_Type
    WHERE Type_ID = @Type_ID;
END;
GO

-------------- DELETE SP --------------
CREATE PROCEDURE dbo.sp_Question_Type_Delete
    @Type_ID INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Question_Type WHERE Type_ID = @Type_ID)
    BEGIN
        THROW 50306, 'Question Type does not exist.', 1;
    END;

    IF @Type_ID IN (1, 2)
    BEGIN
        THROW 50350, 'Fixed Question Types (1 = True/False, 2 = MCQ) cannot be deleted.', 1;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Question WHERE Type_ID = @Type_ID)
    BEGIN
        THROW 50307, 'Cannot delete Question Type because it is used by Questions.', 1;
    END;

    DELETE FROM dbo.Question_Type
    WHERE Type_ID = @Type_ID;

    SELECT 1 AS RowsAffected;
END;
GO
