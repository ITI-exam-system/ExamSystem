--MODEL ANSWER CRUD

--Model Select Stored Procedure
create procedure dbo.sp_Model_Answer_Select @Question_ID int = null
as
begin
    set nocount on;
    select ma.Question_ID,q.Question_Text,ma.Correct_Choice_ID,
    c.Choice_Text as Correct_Choice_Text
    from dbo.Model_Answer ma
    join dbo.Question q on q.Question_ID = ma.Question_ID
    join dbo.Choice c on c.Choice_ID = ma.Correct_Choice_ID
    where (@Question_ID is null or ma.Question_ID = @Question_ID)
    order by ma.Question_ID;
end
go

--Model Insert Stored Procedure
create procedure dbo.sp_Model_Answer_Insert @Question_ID int,@Correct_Choice_ID int
as
begin
    set nocount on;
    if not exists (select 1 from dbo.Question where Question_ID = @Question_ID)
        throw 50004, N'Question does not exist.', 1;
    if exists (select 1 from dbo.Model_Answer where Question_ID = @Question_ID)
        throw 50021, N'This question already has a model answer; use update instead.', 1;
    if not exists (select 1 from dbo.Choice where Choice_ID = @Correct_Choice_ID and Question_ID = @Question_ID)
        throw 50022, N'The correct choice does not belong to this question.', 1;

    insert into dbo.Model_Answer (Question_ID, Correct_Choice_ID)
    values (@Question_ID, @Correct_Choice_ID);
end
go

--Model Update Stored Procedure
create or alter procedure dbo.sp_Model_Answer_Update @Question_ID int,@Correct_Choice_ID int
as
begin
    set nocount on;
    if not exists (select 1 from dbo.Model_Answer where Question_ID = @Question_ID)
        throw 50023, N'This question has no model answer yet; use insert.', 1;
    if exists (select 1 from dbo.Student_Answer where Question_ID = @Question_ID)
        throw 50025, N'This question has student answers; its model answer cannot be changed.', 1;
    if not exists (select 1 from dbo.Choice where Choice_ID = @Correct_Choice_ID and Question_ID = @Question_ID)
        throw 50022, N'The correct choice does not belong to this question.', 1;

    update dbo.Model_Answer
    set Correct_Choice_ID = @Correct_Choice_ID
    where Question_ID = @Question_ID;
end;
go

--Model Delete Stored Procedure
create procedure dbo.sp_Model_Answer_Delete @Question_ID int
as
begin
    set nocount on;
    if not exists (select 1 from dbo.Model_Answer where Question_ID = @Question_ID)
        throw 50023, N'This question has no model answer.', 1;
    if exists (select 1 from dbo.Exam_Question where Question_ID = @Question_ID)
        throw 50024, N'Question is used in an exam; its model answer cannot be removed.', 1;

    delete from dbo.Model_Answer where Question_ID = @Question_ID;
end
go
