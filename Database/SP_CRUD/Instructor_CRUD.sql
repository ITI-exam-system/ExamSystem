USE ExaminationSystem;
GO

/* =====================================================================
   CRUD Stored Procedures for table dbo.Instructor
   Columns: Instructor_ID (PK, IDENTITY), Instructor_Name, Email (UNIQUE),
            Department_ID (FK -> Department)
   ===================================================================== */

-- SELECT: all rows, one row, and/or filtered by Department
CREATE OR ALTER PROCEDURE dbo.sp_Instructor_Select
    @Instructor_ID INT = NULL,
    @Department_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Instructor_ID, Instructor_Name, Email, Department_ID
    FROM dbo.Instructor
    WHERE (@Instructor_ID IS NULL OR Instructor_ID = @Instructor_ID)
      AND (@Department_ID IS NULL OR Department_ID = @Department_ID)
    ORDER BY Instructor_ID;
END;
GO

-- INSERT: returns the new Instructor_ID
CREATE OR ALTER PROCEDURE dbo.sp_Instructor_Insert
    @Instructor_Name NVARCHAR(100),
    @Email           NVARCHAR(150),
    @Department_ID   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Instructor_Name IS NULL OR LTRIM(RTRIM(@Instructor_Name)) = N''
    BEGIN RAISERROR(N'Instructor_Name is required.', 16, 1); RETURN; END;

    IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = N'' OR @Email NOT LIKE N'%_@_%._%'
    BEGIN RAISERROR(N'A valid Email is required.', 16, 1); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.Instructor WHERE Email = LTRIM(RTRIM(@Email)))
    BEGIN RAISERROR(N'This Email is already used by another instructor.', 16, 1); RETURN; END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Department WHERE Department_ID = @Department_ID)
    BEGIN RAISERROR(N'Department_ID %d does not exist.', 16, 1, @Department_ID); RETURN; END;

    INSERT INTO dbo.Instructor (Instructor_Name, Email, Department_ID)
    VALUES (LTRIM(RTRIM(@Instructor_Name)), LTRIM(RTRIM(@Email)), @Department_ID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Instructor_ID;
END;
GO

-- UPDATE
CREATE OR ALTER PROCEDURE dbo.sp_Instructor_Update
    @Instructor_ID   INT,
    @Instructor_Name NVARCHAR(100),
    @Email           NVARCHAR(150),
    @Department_ID   INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Instructor WHERE Instructor_ID = @Instructor_ID)
    BEGIN RAISERROR(N'Instructor_ID %d does not exist.', 16, 1, @Instructor_ID); RETURN; END;

    IF @Instructor_Name IS NULL OR LTRIM(RTRIM(@Instructor_Name)) = N''
    BEGIN RAISERROR(N'Instructor_Name is required.', 16, 1); RETURN; END;

    IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = N'' OR @Email NOT LIKE N'%_@_%._%'
    BEGIN RAISERROR(N'A valid Email is required.', 16, 1); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.Instructor
               WHERE Email = LTRIM(RTRIM(@Email)) AND Instructor_ID <> @Instructor_ID)
    BEGIN RAISERROR(N'This Email is already used by another instructor.', 16, 1); RETURN; END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Department WHERE Department_ID = @Department_ID)
    BEGIN RAISERROR(N'Department_ID %d does not exist.', 16, 1, @Department_ID); RETURN; END;

    UPDATE dbo.Instructor
    SET Instructor_Name = LTRIM(RTRIM(@Instructor_Name)),
        Email           = LTRIM(RTRIM(@Email)),
        Department_ID   = @Department_ID
    WHERE Instructor_ID = @Instructor_ID;

    -- return the updated row (same columns as sp_Instructor_Select)
    SELECT Instructor_ID, Instructor_Name, Email, Department_ID
    FROM dbo.Instructor
    WHERE Instructor_ID = @Instructor_ID;
END;
GO

-- DELETE: blocked if the instructor is still assigned to courses
CREATE OR ALTER PROCEDURE dbo.sp_Instructor_Delete
    @Instructor_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Instructor WHERE Instructor_ID = @Instructor_ID)
    BEGIN RAISERROR(N'Instructor_ID %d does not exist.', 16, 1, @Instructor_ID); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.Instructor_Course WHERE Instructor_ID = @Instructor_ID)
    BEGIN RAISERROR(N'Cannot delete this Instructor: still assigned to courses. Remove the assignments first.', 16, 1); RETURN; END;

    DELETE FROM dbo.Instructor WHERE Instructor_ID = @Instructor_ID;

    -- number of deleted rows (1 on success)
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
