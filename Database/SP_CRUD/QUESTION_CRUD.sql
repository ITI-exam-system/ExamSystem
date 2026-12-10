--QUESTION CRUD

--Question Select Stored Procedure
create procedure dbo.sp_Question_Select @Question_ID int = null,@Course_ID int = null
as
begin
    set nocount on;
    select q.Question_ID,q.Question_Text,q.Grade,qt.Type_Name,q.Course_ID,c.Course_Name
    from dbo.Question q
    join dbo.Question_Type qt on qt.Type_ID = q.Type_ID
    join dbo.Course c on c.Course_ID = q.Course_ID
    where (@Question_ID is null or q.Question_ID = @Question_ID)
      and (@Course_ID is null or q.Course_ID = @Course_ID)
    order by q.Question_ID;
end
go
--Question Insert Stored Procedure
create procedure dbo.sp_Question_Insert @Question_Text nvarchar(500),@Grade int,@Type_ID int,@Course_ID int,
@New_Question_ID int = null output
as
begin
    set nocount on;
    if @Grade <= 0
        throw 50001, N'Grade must be greater than zero.', 1;
    if not exists (select 1 from dbo.Question_Type where Type_ID = @Type_ID)
        throw 50002, N'Question type does not exist.', 1;
    if not exists (select 1 from dbo.Course where Course_ID = @Course_ID)
        throw 50003, N'Course does not exist.', 1;

    insert into dbo.Question (Question_Text, Grade, Type_ID, Course_ID)
    values (@Question_Text, @Grade, @Type_ID, @Course_ID);
    set @New_Question_ID = SCOPE_IDENTITY();
end;
go

--Question Update Stored Procedure
create procedure dbo.sp_Question_Update @Question_ID int,@Question_Text nvarchar(500),@Grade int,@Type_ID int,@Course_ID int
as
begin
    set nocount on;
    if not exists (select 1 from dbo.Question where Question_ID = @Question_ID)
        throw 50004, N'Question does not exist.', 1;
    if @Grade <= 0
        throw 50001, N'Grade must be greater than zero.', 1;
    if not exists (select 1 from dbo.Question_Type where Type_ID = @Type_ID)
        throw 50002, N'Question type does not exist.', 1;
    if not exists (select 1 from dbo.Course where Course_ID = @Course_ID)
        throw 50003, N'Course does not exist.', 1;
    if @Type_ID = 1 and (select COUNT(*) from dbo.Choice where Question_ID = @Question_ID) > 2
        throw 50006, N'A True/False question can have at most two choices.', 1;
    if exists (select 1 from dbo.Exam_Question where Question_ID = @Question_ID)
       and exists (select 1 from dbo.Question where Question_ID = @Question_ID
        and (Grade <> @Grade or Type_ID <> @Type_ID or Course_ID <> @Course_ID))
        throw 50005, N'Grade, type and course cannot change once the question is used in an exam.', 1;

    update dbo.Question
    set Question_Text = @Question_Text,Grade = @Grade,
        Type_ID = @Type_ID,Course_ID = @Course_ID
    where Question_ID = @Question_ID;
end
go

--Question Delete Stored Procedure
create procedure dbo.sp_Question_Delete @Question_ID int
as
begin
    set nocount on; 
    if not exists (select 1 from dbo.Question where Question_ID = @Question_ID)
        throw 50004, N'Question does not exist.', 1;
    if exists (select 1 from dbo.Exam_Question where Question_ID = @Question_ID)
        throw 50007, N'Question is used in an exam and cannot be deleted.', 1;

    begin try
        begin transaction;
        delete from dbo.Model_Answer where Question_ID = @Question_ID;
        delete from dbo.Choice where Question_ID = @Question_ID;
        delete from dbo.Question where Question_ID = @Question_ID;
        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch
end
go
