USE ExaminationSystem;
GO

/* =====================================================================
   CRUD Stored Procedures for table dbo.Department
   Columns: Department_ID (PK, IDENTITY), Department_Name, Branch_ID (FK -> Branch)
   ===================================================================== */

-- SELECT: all rows, one row, and/or filtered by Branch
CREATE OR ALTER PROCEDURE dbo.sp_Department_Select
    @Department_ID INT = NULL,
    @Branch_ID     INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Department_ID, Department_Name, Branch_ID
    FROM dbo.Department
    WHERE (@Department_ID IS NULL OR Department_ID = @Department_ID)
      AND (@Branch_ID     IS NULL OR Branch_ID     = @Branch_ID)
    ORDER BY Department_ID;
END;
GO

-- INSERT: returns the new Department_ID
CREATE OR ALTER PROCEDURE dbo.sp_Department_Insert
    @Department_Name NVARCHAR(100),
    @Branch_ID       INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Department_Name IS NULL OR LTRIM(RTRIM(@Department_Name)) = N''
    BEGIN RAISERROR(N'Department_Name is required.', 16, 1); RETURN; END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE Branch_ID = @Branch_ID)
    BEGIN RAISERROR(N'Branch_ID %d does not exist.', 16, 1, @Branch_ID); RETURN; END;

    INSERT INTO dbo.Department (Department_Name, Branch_ID)
    VALUES (LTRIM(RTRIM(@Department_Name)), @Branch_ID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Department_ID;
END;
GO

-- UPDATE
CREATE OR ALTER PROCEDURE dbo.sp_Department_Update
    @Department_ID   INT,
    @Department_Name NVARCHAR(100),
    @Branch_ID       INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Department WHERE Department_ID = @Department_ID)
    BEGIN RAISERROR(N'Department_ID %d does not exist.', 16, 1, @Department_ID); RETURN; END;

    IF @Department_Name IS NULL OR LTRIM(RTRIM(@Department_Name)) = N''
    BEGIN RAISERROR(N'Department_Name is required.', 16, 1); RETURN; END;

    IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE Branch_ID = @Branch_ID)
    BEGIN RAISERROR(N'Branch_ID %d does not exist.', 16, 1, @Branch_ID); RETURN; END;

    UPDATE dbo.Department
    SET Department_Name = LTRIM(RTRIM(@Department_Name)),
        Branch_ID       = @Branch_ID
    WHERE Department_ID = @Department_ID;

    -- return the updated row (same columns as sp_Department_Select)
    SELECT Department_ID, Department_Name, Branch_ID
    FROM dbo.Department
    WHERE Department_ID = @Department_ID;
END;
GO

-- DELETE: blocked if the department still has students, instructors or courses
CREATE OR ALTER PROCEDURE dbo.sp_Department_Delete
    @Department_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Department WHERE Department_ID = @Department_ID)
    BEGIN RAISERROR(N'Department_ID %d does not exist.', 16, 1, @Department_ID); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.Student    WHERE Department_ID = @Department_ID)
    OR EXISTS (SELECT 1 FROM dbo.Instructor WHERE Department_ID = @Department_ID)
    OR EXISTS (SELECT 1 FROM dbo.Course     WHERE Department_ID = @Department_ID)
    BEGIN RAISERROR(N'Cannot delete this Department: it still has students, instructors or courses.', 16, 1); RETURN; END;

    DELETE FROM dbo.Department WHERE Department_ID = @Department_ID;

    -- number of deleted rows (1 on success)
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
