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
@student_id int, @course_id int
as
begin
    set nocount on;

    if not exists (select 1 from dbo.Student where Student_ID = @student_id)
    begin throw 50105, N'Student does not exist.', 1; end;

    if not exists (select 1 from dbo.Course where Course_ID = @course_id)
    begin throw 50104, N'Course does not exist.', 1; end;

    if exists (select 1 from dbo.Student_Course where Student_ID = @student_id and Course_ID = @course_id)
    begin throw 50107, N'The student is already enrolled in this course.', 1; end;

    insert into dbo.Student_Course (Student_ID, Course_ID) values (@student_id, @course_id);
end;
go


--sc update stored procedure
create or alter procedure sp_StudentCourse_update
@old_student_id int, @new_student_id int, @old_course_id int, @new_course_id int
as
begin
    set nocount on;

    if not exists (select 1 from dbo.Student where Student_ID = @new_student_id)
    begin throw 50105, N'Student does not exist.', 1; end;

    if not exists (select 1 from dbo.Course where Course_ID = @new_course_id)
    begin throw 50104, N'Course does not exist.', 1; end;

    if not (@old_student_id = @new_student_id and @old_course_id = @new_course_id)
       and exists (select 1 from dbo.Student_Course where Student_ID = @new_student_id and Course_ID = @new_course_id)
    begin throw 50107, N'The student is already enrolled in this course.', 1; end;

    if exists (select 1 from dbo.Student_Exam se
               join dbo.Exam e on e.Exam_ID = se.Exam_ID
               where se.Student_ID = @old_student_id and e.Course_ID = @old_course_id)
    begin throw 50108, N'Cannot change this enrollment: the student already took an exam of this course.', 1; end;

    update dbo.Student_Course
    set Student_ID = @new_student_id, Course_ID = @new_course_id
    where Student_ID = @old_student_id and Course_ID = @old_course_id;

    if @@rowcount = 0
    begin throw 50011, N'student course record not found.update failed.', 1; end;
end;
go

--sc delete stored procedure
create or alter procedure sp_StudentCourse_delete
@student_id int, @course_id int
as
begin
    set nocount on;

    if exists (select 1 from dbo.Student_Exam se
               join dbo.Exam e on e.Exam_ID = se.Exam_ID
               where se.Student_ID = @student_id and e.Course_ID = @course_id)
    begin throw 50108, N'Cannot remove this enrollment: the student already took an exam of this course.', 1; end;

    delete from dbo.Student_Course
    where Student_ID = @student_id and Course_ID = @course_id;

    if @@rowcount = 0
    begin throw 50012, N'student course record not found.delete failed.', 1; end;
end;
go
