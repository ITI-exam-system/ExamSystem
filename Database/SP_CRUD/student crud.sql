-- student CRUD

-- student select stored procedure

create or alter procedure sp_student_select @std_id int
as
begin
select s.Student_ID,s.Student_Name,s.Email,s.Department_ID,d.Department_Name
from Student s
 inner join Department D
        on S.Department_ID = D.Department_ID
    where S.Student_ID = @std_id
end;
go

-- student select stored procedure (all student)
create or alter procedure sp_getallstudents
as
begin
select s.Student_ID,s.Student_Name,s.Email,s.Department_ID,d.Department_Name
from Student s
 inner join Department D
        on S.Department_ID = D.Department_ID
end;
go

--student insert stored procedure
go
create or alter procedure sp_student_insert
@std_name nvarchar(100), @std_email nvarchar(150), @dept_id int
as
begin
    set nocount on;
    set @std_name  = ltrim(rtrim(@std_name));
    set @std_email = ltrim(rtrim(@std_email));

    if @std_name is null or @std_name = N''
    begin throw 50100, N'Student name is required.', 1; end;

    if @std_email is null or @std_email not like N'%_@_%._%'
    begin throw 50100, N'A valid email is required.', 1; end;

    if not exists (select 1 from dbo.Department where Department_ID = @dept_id)
    begin throw 50103, N'Department does not exist.', 1; end;

    if exists (select 1 from dbo.Student where Email = @std_email)
       or exists (select 1 from dbo.Instructor where Email = @std_email)
    begin throw 50101, N'This email is already used.', 1; end;

    if exists (select 1 from dbo.Student where Student_Name = @std_name)
    begin throw 50102, N'A student with this name already exists.', 1; end;

    insert into dbo.Student (Student_Name, Email, Department_ID)
    values (@std_name, @std_email, @dept_id);

    select cast(scope_identity() as int) as new_student_id;
end;
go



--student update stored procedure

create or alter procedure sp_student_update
@std_id int, @std_name nvarchar(100), @std_email nvarchar(150), @dept_id int
as
begin
    set nocount on;
    set @std_name  = ltrim(rtrim(@std_name));
    set @std_email = ltrim(rtrim(@std_email));

    if @std_name is null or @std_name = N''
    begin throw 50100, N'Student name is required.', 1; end;

    if @std_email is null or @std_email not like N'%_@_%._%'
    begin throw 50100, N'A valid email is required.', 1; end;

    if not exists (select 1 from dbo.Department where Department_ID = @dept_id)
    begin throw 50103, N'Department does not exist.', 1; end;

    if exists (select 1 from dbo.Student where Email = @std_email and Student_ID <> @std_id)
       or exists (select 1 from dbo.Instructor where Email = @std_email)
    begin throw 50101, N'This email is already used.', 1; end;

    if exists (select 1 from dbo.Student where Student_Name = @std_name and Student_ID <> @std_id)
    begin throw 50102, N'A student with this name already exists.', 1; end;

    update dbo.Student
    set Student_Name = @std_name, Email = @std_email, Department_ID = @dept_id
    where Student_ID = @std_id;

    if @@rowcount = 0
    begin throw 50001, N'student not found.update failed.', 1; end;
end;
go

--student delete stored procedure

create or alter procedure sp_student_delete @std_id int
as
begin
set nocount on;
begin try
delete from student
where Student_ID=@std_id
if @@rowcount=0
throw 50002, 'student not found.delete failed.',1;
end try
begin catch
if error_number()=547
throw 50003, 'cannot delete this student because related records exist.',1;
throw;
end catch
end;
go
