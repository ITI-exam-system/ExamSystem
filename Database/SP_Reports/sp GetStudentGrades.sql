create or alter procedure GetStudentGrades
    @Student_ID int
as
begin
select
        S.Student_ID,
        S.Student_Name,
        C.Course_ID,
        C.Course_Name,

        sum(SE.Score) as Total_Score,
        sum(E.Total_Degree) as Total_Degree,

        cast(
            sum(SE.Score) * 100.0 /
           nullif(sum(E.Total_Degree), 0)
            as decimal(5,2)
        ) as percentage

    from dbo.Student S

    inner join dbo.Student_Course SC
        on S.Student_ID = SC.Student_ID

    inner join dbo.Course C
        on SC.Course_ID = C.Course_ID

    inner join dbo.Exam E
        on C.Course_ID = E.Course_ID

   inner join dbo.Student_Exam SE
        on E.Exam_ID = SE.Exam_ID
        and SE.Student_ID = S.Student_ID

    where S.Student_ID = @Student_ID
     and SE.Score is not null

    group by
        S.Student_ID,
        S.Student_Name,
        C.Course_ID,
        C.Course_Name;
end;
go

--test
exec GetStudentGrades @student_id=4;
