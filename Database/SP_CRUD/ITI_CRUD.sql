USE ExaminationSystem;
GO

/* =====================================================================
   CRUD Stored Procedures for table dbo.ITI
   Columns: ITI_ID (PK, IDENTITY), ITI_Name (NVARCHAR(100), NOT NULL)
   ===================================================================== */

-- ---------------------------------------------------------------------
-- SELECT: all rows (when @ITI_ID is NULL) or one row by ID
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ITI_Select
    @ITI_ID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ITI_ID, ITI_Name
    FROM dbo.ITI
    WHERE @ITI_ID IS NULL OR ITI_ID = @ITI_ID
    ORDER BY ITI_ID;
END;
GO

-- ---------------------------------------------------------------------
-- INSERT: adds an ITI and returns the new ITI_ID
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ITI_Insert
    @ITI_Name NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF @ITI_Name IS NULL OR LTRIM(RTRIM(@ITI_Name)) = N''
    BEGIN
        RAISERROR(N'ITI_Name is required.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.ITI (ITI_Name)
    VALUES (LTRIM(RTRIM(@ITI_Name)));

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS New_ITI_ID;
END;
GO

-- ---------------------------------------------------------------------
-- UPDATE: changes the name of an existing ITI
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ITI_Update
    @ITI_ID   INT,
    @ITI_Name NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.ITI WHERE ITI_ID = @ITI_ID)
    BEGIN
        RAISERROR(N'ITI_ID %d does not exist.', 16, 1, @ITI_ID);
        RETURN;
    END;

    IF @ITI_Name IS NULL OR LTRIM(RTRIM(@ITI_Name)) = N''
    BEGIN
        RAISERROR(N'ITI_Name is required.', 16, 1);
        RETURN;
    END;

    UPDATE dbo.ITI
    SET ITI_Name = LTRIM(RTRIM(@ITI_Name))
    WHERE ITI_ID = @ITI_ID;

    -- return the updated row (same columns as sp_ITI_Select)
    SELECT ITI_ID, ITI_Name
    FROM dbo.ITI
    WHERE ITI_ID = @ITI_ID;
END;
GO

-- ---------------------------------------------------------------------
-- DELETE: removes an ITI (blocked if it still has branches)
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ITI_Delete
    @ITI_ID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.ITI WHERE ITI_ID = @ITI_ID)
    BEGIN
        RAISERROR(N'ITI_ID %d does not exist.', 16, 1, @ITI_ID);
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.Branch WHERE ITI_ID = @ITI_ID)
    BEGIN
        RAISERROR(N'Cannot delete this ITI: it still has branches. Delete or move them first.', 16, 1);
        RETURN;
    END;

    DELETE FROM dbo.ITI
    WHERE ITI_ID = @ITI_ID;

    -- number of deleted rows (1 on success)
    SELECT @@ROWCOUNT AS Rows_Affected;
END;
GO

/* ---------------- Quick test ----------------
EXEC dbo.sp_ITI_Insert @ITI_Name = N'ITI Test';
EXEC dbo.sp_ITI_Select;
EXEC dbo.sp_ITI_Select @ITI_ID = 1;
EXEC dbo.sp_ITI_Update @ITI_ID = 1, @ITI_Name = N'ITI Smart Village';
EXEC dbo.sp_ITI_Delete @ITI_ID = 5;
---------------------------------------------- */
