-- sp student exam answer 

create procedure GetStudentExamAnswers
    @Exam_ID int,
    @Student_ID int
      as
     begin
     select
        S.Student_ID,
        S.Student_Name,
        Q.Question_ID,
        Q.Question_Text,

        StudentChoice.Choice_Text as Student_Answer,

        ModelChoice.Choice_Text as Model_Answer,

        case
            when SA.Selected_Choice_ID is null then 'Not Answered'
            when SA.Selected_Choice_ID = MA.Correct_Choice_ID then 'Correct'
            ELSE 'Wrong'
           end as Answer_Status

    from dbo.Exam_Question EQ

   inner join dbo.Question Q
        on EQ.Question_ID = Q.Question_ID

   inner join dbo.Student S
        on S.Student_ID = @Student_ID

    left join  dbo.Student_Answer SA
       on SA.Question_ID = Q.Question_ID
        and SA.Exam_ID = EQ.Exam_ID
        and SA.Student_ID = @Student_ID

    left join dbo.Choice StudentChoice
        on SA.Selected_Choice_ID = StudentChoice.Choice_ID

    left join dbo.Model_Answer MA
        on Q.Question_ID = MA.Question_ID

    left join dbo.Choice ModelChoice
        on MA.Correct_Choice_ID = ModelChoice.Choice_ID

    where EQ.Exam_ID = @Exam_ID

    order by EQ.Question_Order;
end

exec GetStudentExamAnswers @exam_id=5,@Student_ID=4;



