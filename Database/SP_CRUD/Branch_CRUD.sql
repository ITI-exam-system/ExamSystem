USE ExaminationSystem;
GO

/* =====================================================================
   CRUD Stored Procedures for table dbo.Branch
   Columns: Branch_ID (PK, IDENTITY), Branch_Name, Location, ITI_ID (FK -> ITI)
   ===================================================================== */

-- SELECT: all rows (@Branch_ID NULL), one row, and/or filtered by ITI
CREATE OR ALTER PROCEDURE dbo.sp_Branch_Select
    @Branch_ID INT = NULL,
    @ITI_ID    INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Branch_ID, Branch_Name, Location, ITI_ID
    FROM dbo.Branch
    WHERE (@Branch_ID IS NULL OR Branch_ID = @Branch_ID)
      AND (@ITI_ID    IS NULL OR ITI_ID    = @ITI_ID)
    ORDER BY Branch_ID;
END;
GO

-- INSERT: returns the new Branch_ID
CREATE OR ALTER PROCEDURE dbo.sp_Branch_Insert
    @Branch_Name NVARCHAR(100),
    @Location    NVARCHAR(150),
    @ITI_ID      INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Branch_Name IS NULL OR LTRIM(RTRIM(@Branch_Name)) = N''
    BEGIN RAISERROR(N'Branch_Name is required.', 16, 1); RETURN; END;

    IF @Location IS NULL OR LTRIM(RTRIM(@Location)) = N''
    BEGIN RAISERROR(N'Location is required.', 16, 1); RETURN; END;

    IF NOT EXISTS (SELECT 1 FROM dbo.ITI WHERE ITI_ID = @ITI_ID)
    BEGIN RAISERROR(N'ITI_ID %d does not exist.', 16, 1, @ITI_ID); RETURN; END;

    INSERT INTO dbo.Branch (Branch_Name, Location, ITI_ID)
    VALUES (LTRIM(RTRIM(@Branch_Name)), LTRIM(RTRIM(@Location)), @ITI_ID);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_Branch_ID;
END;
GO

-- UPDATE
CREATE OR ALTER PROCEDURE dbo.sp_Branch_Update
    @Branch_ID   INT,
    @Branch_Name NVARCHAR(100),
    @Location    NVARCHAR(150),
    @ITI_ID      INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE Branch_ID = @Branch_ID)
    BEGIN RAISERROR(N'Branch_ID %d does not exist.', 16, 1, @Branch_ID); RETURN; END;

    IF @Branch_Name IS NULL OR LTRIM(RTRIM(@Branch_Name)) = N''
    BEGIN RAISERROR(N'Branch_Name is required.', 16, 1); RETURN; END;

    IF @Location IS NULL OR LTRIM(RTRIM(@Location)) = N''
    BEGIN RAISERROR(N'Location is required.', 16, 1); RETURN; END;

    IF NOT EXISTS (SELECT 1 FROM dbo.ITI WHERE ITI_ID = @ITI_ID)
    BEGIN RAISERROR(N'ITI_ID %d does not exist.', 16, 1, @ITI_ID); RETURN; END;

    UPDATE dbo.Branch
    SET Branch_Name = LTRIM(RTRIM(@Branch_Name)),
        Location    = LTRIM(RTRIM(@Location)),
        ITI_ID      = @ITI_ID
    WHERE Branch_ID = @Branch_ID;

    -- return the updated row (same columns as sp_Branch_Select)
    SELECT Branch_ID, Branch_Name, Location, ITI_ID
    FROM dbo.Branch
    WHERE Branch_ID = @Branch_ID;
END;
GO

-- DELETE: blocked if the branch still has departments
CREATE OR ALTER PROCEDURE dbo.sp_Branch_Delete
    @Branch_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE Branch_ID = @Branch_ID)
    BEGIN RAISERROR(N'Branch_ID %d does not exist.', 16, 1, @Branch_ID); RETURN; END;

    IF EXISTS (SELECT 1 FROM dbo.Department WHERE Branch_ID = @Branch_ID)
    BEGIN RAISERROR(N'Cannot delete this Branch: it still has departments.', 16, 1); RETURN; END;

    DELETE FROM dbo.Branch WHERE Branch_ID = @Branch_ID;

    -- number of deleted rows (1 on success)
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO
