--course crud
-- course select stored procedure
create procedure sp_course_select @course_id int
as
begin 
select c.course_id,c.course_name,c.Department_ID,d.Department_Name
from Course c
 inner join Department D
        on c.Department_ID = D.Department_ID
    where c.Course_ID = @course_id
end;
go
--course select stored procedure (all courses)
create procedure sp_getallcourses
as 
begin
select c.course_id,c.course_name,c.Department_ID,d.Department_Name
from Course c
 inner join Department D
        on c.Department_ID = D.Department_ID
end;
go
--course insert stored procedure

create or alter procedure sp_course_insert 
@course_name nvarchar(100),@dept_id int
as
begin 
insert into course(Course_Name,Department_ID)
values
(@course_name,@dept_id)
select cast(scope_identity() as int) as new_course_id;
end;
go
--course update stored procedure
create or alter procedure sp_course_update
@course_id int,@course_name nvarchar(100),@dept_id int
as 
begin 
update Course
set
Course_Name=@course_name,
Department_ID=@dept_id
where Course_ID=@course_id

if @@rowcount=0
throw 50004,'course not found.update failed.',1;
end;
go

--course delete stored procedure
create or alter procedure sp_course_delete @course_id int
as 
begin try 
delete from Course
where Course_ID=@course_id
if @@rowcount=0
throw 50005,'course not found.delete failed.',1;
end try
begin catch 
if error_number()=547
throw 50006, 'cannot delete this course because related records exist.',1;
throw;
end catch
go
