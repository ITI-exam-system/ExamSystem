-- instructor course crud
--ic select stored procedure
create or alter procedure sp_AllInstructorCourses
as 
begin
select
IC.Instructor_Id,
        I.Instructor_Name,
        IC.Course_Id,
        C.Course_Name
		from Instructor_Course ic
		inner join Instructor i
		on ic.Instructor_ID=i.Instructor_ID
		inner join Course c
		on ic.Course_ID=c.Course_ID
		end;
go
--ic insert stored procedure
create or alter procedure sp_InstructorCourse_insert 
@instructor_id int,@course_id int
as
begin 
insert into Instructor_Course(Instructor_ID,Course_ID)
values
(@instructor_id,@course_id) 
end;
go
--ic update stored procedure
create or alter procedure sp_InstructorCourse_update
@old_instructor_id int ,@new_instructor_id int, @old_course_id int,@new_course_id int
as 
begin 
update Instructor_Course
set
Instructor_ID=@new_instructor_id,
Course_ID=@new_course_id
where Instructor_ID=@old_instructor_id and Course_ID=@old_course_id
if @@rowcount=0
throw 50009,'instructor course record not found.update failed.',1;
end;
go
--ic delete stored procedure
create or alter procedure sp_InstructorCourse_delete
@instructor_id int,@course_id int
as 
begin
delete from Instructor_Course
where Instructor_ID=@instructor_id and Course_ID=@course_id
if @@rowcount=0
throw 500010,'instructor course record not found.delete failed.',1;
end;
go
