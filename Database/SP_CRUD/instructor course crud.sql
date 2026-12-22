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
@instructor_id int, @course_id int
as
begin
    set nocount on;

    if not exists (select 1 from dbo.Instructor where Instructor_ID = @instructor_id)
    begin throw 50106, N'Instructor does not exist.', 1; end;

    if not exists (select 1 from dbo.Course where Course_ID = @course_id)
    begin throw 50104, N'Course does not exist.', 1; end;

    if exists (select 1 from dbo.Instructor_Course where Instructor_ID = @instructor_id and Course_ID = @course_id)
    begin throw 50107, N'The instructor already teaches this course.', 1; end;

    insert into dbo.Instructor_Course (Instructor_ID, Course_ID) values (@instructor_id, @course_id);
end;
go


--ic update stored procedure
create or alter procedure sp_InstructorCourse_update
@old_instructor_id int, @new_instructor_id int, @old_course_id int, @new_course_id int
as
begin
    set nocount on;

    if not exists (select 1 from dbo.Instructor where Instructor_ID = @new_instructor_id)
    begin throw 50106, N'Instructor does not exist.', 1; end;

    if not exists (select 1 from dbo.Course where Course_ID = @new_course_id)
    begin throw 50104, N'Course does not exist.', 1; end;

    if not (@old_instructor_id = @new_instructor_id and @old_course_id = @new_course_id)
       and exists (select 1 from dbo.Instructor_Course where Instructor_ID = @new_instructor_id and Course_ID = @new_course_id)
    begin throw 50107, N'The instructor already teaches this course.', 1; end;

    update dbo.Instructor_Course
    set Instructor_ID = @new_instructor_id, Course_ID = @new_course_id
    where Instructor_ID = @old_instructor_id and Course_ID = @old_course_id;

    if @@rowcount = 0
    begin throw 50009, N'instructor course record not found.update failed.', 1; end;
end;
go


--ic delete stored procedure
create or alter procedure sp_InstructorCourse_delete
 @instructor_id int, @course_id int
as
begin
    set nocount on;

    delete from dbo.Instructor_Course
    where Instructor_ID = @instructor_id and Course_ID = @course_id;

    if @@rowcount = 0
    begin throw 50010, N'instructor course record not found.delete failed.', 1; end;
end;
go
