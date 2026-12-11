--CHOICE CRUD

--Choice Select Stored Procedure
create procedure dbo.sp_Choice_Select @Choice_ID int = null,@Question_ID int = null
as
begin
    set nocount on;
    select c.Choice_ID,c.Choice_Text,c.Question_ID,
    case when ma.Question_ID is null then 0
    else 1 
    end as Is_Correct
    from dbo.Choice c
    left join dbo.Model_Answer ma
        on ma.Question_ID = c.Question_ID
       and ma.Correct_Choice_ID = c.Choice_ID
    where (@Choice_ID is null or c.Choice_ID = @Choice_ID)
      and (@Question_ID is null or c.Question_ID = @Question_ID)
    order by c.Question_ID, c.Choice_ID;
end
go

--Choice Insert Stored Procedure
create procedure dbo.sp_Choice_Insert @Choice_Text nvarchar(300),@Question_ID int,@New_Choice_ID int = null output
as
begin
    set nocount on;
    declare @Type_ID int;
    select @Type_ID = Type_ID from dbo.Question where Question_ID = @Question_ID;
    if @Type_ID is null
        throw 50010, N'Question does not exist.', 1;
    if @Type_ID = 1 and (select COUNT(*) from dbo.Choice where Question_ID = @Question_ID) >= 2
        throw 50011, N'A True/False question can have only two choices.', 1;
    if exists (select 1 from dbo.Choice where Question_ID = @Question_ID and Choice_Text = @Choice_Text)
        throw 50012, N'This choice already exists for the question.', 1;

    insert into dbo.Choice (Choice_Text, Question_ID)
    values (@Choice_Text, @Question_ID);

    set @New_Choice_ID = SCOPE_IDENTITY();
end
go

--Choice Update Stored Procedure
create procedure dbo.sp_Choice_Update @Choice_ID int,@Choice_Text nvarchar(300)
as
begin
    set nocount on;
    declare @Question_ID int;
    select @Question_ID = Question_ID from dbo.Choice where Choice_ID = @Choice_ID;
    if @Question_ID is null
        throw 50013, N'Choice does not exist.', 1;
    if exists (select 1 from dbo.Choice where Question_ID = @Question_ID
      and Choice_Text = @Choice_Text and Choice_ID <> @Choice_ID)
        throw 50012, N'This choice already exists for the question.', 1;

    update dbo.Choice
    set Choice_Text = @Choice_Text
    where Choice_ID = @Choice_ID;
end
go

--Choice Delete Stored Procedure

create or alter procedure dbo.sp_Choice_Delete @Choice_ID int
as
begin
    set nocount on;
    declare @Question_ID int;
    select @Question_ID = Question_ID from dbo.Choice where Choice_ID = @Choice_ID;
    if @Question_ID is null
        throw 50013, N'Choice does not exist.', 1;
    if exists (select 1 from dbo.Exam_Question where Question_ID = @Question_ID)
        throw 50016, N'The question is used in an exam; its choices cannot be deleted.', 1;
    if exists (select 1 from dbo.Model_Answer where Correct_Choice_ID = @Choice_ID)
        throw 50014, N'This choice is the model answer; change the model answer first.', 1;
    if exists (select 1 from dbo.Student_Answer where Selected_Choice_ID = @Choice_ID)
        throw 50015, N'This choice was selected in a submitted answer and cannot be deleted.', 1;

    delete from dbo.Choice where Choice_ID = @Choice_ID;
end
go