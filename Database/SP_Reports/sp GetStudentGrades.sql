create procedure GetStudentGrades
    @student_id int 
as
begin 
select
        S.Student_ID,
        C.Course_Name,

        sum(SE.Score) AS Student_Total_Score,
        sum(E.Total_Degree) AS Course_Total_Degree,

       cast(
            sum(SE.Score) * 100.0 /
           nullif(SUM(E.Total_Degree), 0)
           as decimal(5,2)
        ) as percentage

   from student S

   inner join Student_Course SC
        on S.Student_ID = SC.Student_ID

   inner join Course C
       on SC.Course_ID = C.Course_ID

    left join Exam E
        on C.Course_ID = E.Course_ID

    left join Student_Exam SE
        on E.Exam_ID = SE.Exam_ID
        and S.Student_ID = SE.Student_ID

    where S.Student_ID =@student_id

    group by
        S.Student_ID,
        C.Course_ID,
        C.Course_Name;
end
 
 exec GetStudentGrades @student_id=3;
