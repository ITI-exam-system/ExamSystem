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

--course select stored procedure (all courses)
create procedure sp_getallcourses
as 
begin
select c.course_id,c.course_name,c.Department_ID,d.Department_Name
from Course c
 inner join Department D
        on c.Department_ID = D.Department_ID
end;

--course insert stored procedure

create procedure sp_course_insert 
@course_id int,@course_name varchar(50),@dept_id int
as
begin 
insert into course(Course_ID,Course_Name,Department_ID)
values
(@course_id,@course_name,@dept_id)
end;

--course update stored procedure
create procedure sp_course_update
@course_id int,@course_name varchar(50),@dept_id int
as 
begin 
update Course
set
Course_Name=@course_name,
Department_ID=@dept_id
where Course_ID=@course_id
end;

--course delete stored procedure
create procedure sp_course_delete @course_id int
as 
begin
delete from Course
where Course_ID=@course_id
end;
