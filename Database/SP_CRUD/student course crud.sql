-- student course crud
--sc select stored procedure
create or alter procedure sp_AllStudentCourses
as 
begin
select
sc.student_id,
        s.student_Name,
        sc.Course_Id,
        C.Course_Name
		from Student_Course sc
		inner join Student s
		on sc.Student_ID=s.Student_ID
		inner join Course c
		on sc.Course_ID=c.Course_ID
		end;
go
--sc insert stored procedure
create or alter procedure sp_StudentCourse_insert 
@student_id int,@course_id int
as
begin 
insert into Student_Course(Student_ID,Course_ID)
values
(@student_id,@course_id) 
end;
go
--sc update stored procedure
create or alter procedure sp_StudentCourse_update
@old_student_id int ,@new_student_id int, @old_course_id int,@new_course_id int
as 
begin 
update Student_Course
set
Student_ID=@new_student_id,
Course_ID=@new_course_id
where Student_ID=@old_student_id and Course_ID=@old_course_id
if @@rowcount=0
throw 500011,'student course record not found.update failed.',1;
end;
go

--sc delete stored procedure
create or alter procedure sp_StudentCourse_delete
@student_id int,@course_id int
as 
begin
delete from Student_Course
where Student_ID=@student_id and Course_ID=@course_id
if @@rowcount=0
throw 500012,'student course record not found.delete failed.',1;
end;
go