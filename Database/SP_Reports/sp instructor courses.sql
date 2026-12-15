-- sp instructor courses

 create procedure GetInstructorCourses
    @InstructorID int
as
begin
select
        I.Instructor_Name as Instructor_Name,
        C.Course_Name,
       count(distinct SC.Student_ID) as Number_Of_Students

    from Instructor I

    inner join Instructor_Course IC
       on I.Instructor_ID = IC.Instructor_ID

   inner join Course C
       on IC.Course_ID = C.Course_ID

    left join Student_Course SC
        on C.Course_ID = SC.Course_ID

    where I.Instructor_ID = @InstructorID

    group by
        I.Instructor_ID,
        I.Instructor_Name,
        C.Course_ID,
        C.Course_Name;
end

exec GetInstructorCourses @instructorid=4;