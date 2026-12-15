-- student CRUD

-- student select stored procedure
create procedure sp_student_select @std_id int
as
begin 
select s.Student_ID,s.Student_Name,s.Email,s.Department_ID,d.Department_Name
from Student s
 inner join Department D
        on S.Department_ID = D.Department_ID
    where S.Student_ID = @std_id
end;

-- student select stored procedure (all student)
create procedure sp_getallstudents
as
begin 
select s.Student_ID,s.Student_Name,s.Email,s.Department_ID,d.Department_Name
from Student s
 inner join Department D
        on S.Department_ID = D.Department_ID
end;



exec sp_student_select @std_id=10;


--student insert stored procedure

create procedure sp_student_insert 
@std_id int,@std_name varchar(50),@std_email varchar(30),@dept_id int
as
begin 
insert into Student(Student_ID,Student_Name,Email,Department_ID)
values
(@std_id,@std_name,@std_email,@dept_id)
end;


--student update stored procedure

create procedure sp_student_update
@std_id int,@std_name varchar(50),@std_email varchar(30),@dept_id int
as 
begin 
update Student
set
Student_Name=@std_name,
Email=@std_email,
Department_ID=@dept_id
where Student_ID=@std_id
end;

--student delete stored procedure
create procedure sp_student_delete @std_id int
as 
begin
delete from student
where Student_ID=@std_id
end;






