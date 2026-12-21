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

--test
exec sp_student_select @std_id=10;


--student insert stored procedure
go
create or alter procedure sp_student_insert 
@std_name nvarchar(100),@std_email nvarchar(150),@dept_id int
as
begin 
insert into Student(Student_Name,Email,Department_ID)
values
(@std_name,@std_email,@dept_id)
end;
go



--student update stored procedure

create or alter procedure sp_student_update
@std_id int,@std_name nvarchar(100),@std_email nvarchar(150),@dept_id int
as 
begin 
update Student
set
Student_Name=@std_name,
Email=@std_email,
Department_ID=@dept_id
where Student_ID=@std_id

if @@rowcount=0
throw 50001, 'student not found.update failed.',1;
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