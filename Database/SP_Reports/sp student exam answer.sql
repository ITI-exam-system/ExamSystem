-- sp student exam answer 

create or alter procedure GetStudentExamAnswers
    @Exam_ID int,
    @Student_ID int
      as
     begin
if not exists (
        select 1
        from dbo.Student_Exam
        where Exam_ID = @Exam_ID
          and Student_ID = @Student_ID
    )
    begin
        raiserror('This student has not taken the specified exam.', 16, 1);
        return;
    end;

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
      from dbo.student_exam se
  inner join dbo.student s
        on se.student_ID =s.student_ID

    inner join dbo.Exam_Question EQ
        on SE.Exam_ID = EQ.Exam_ID

   inner join dbo.Question Q
        on EQ.Question_ID = Q.Question_ID

   

      left join dbo.Student_Answer SA
        on  SA.Student_ID  = SE.Student_ID
        and SA.Exam_ID     = SE.Exam_ID
        and SA.Question_ID = Q.Question_ID

    left join dbo.Choice StudentChoice
        on SA.Selected_Choice_ID = StudentChoice.Choice_ID
       and StudentChoice.Question_ID = Q.Question_ID


    left join dbo.Model_Answer MA
        on MA.Question_ID = Q.Question_ID

    left join dbo.Choice ModelChoice
        on MA.Correct_Choice_ID = ModelChoice.Choice_ID
        and ModelChoice.Question_ID = Q.Question_ID

    where SE.Exam_ID = @Exam_ID
    and se.student_id=@student_id

    order by EQ.Question_Order;
end
go  

--test
exec GetStudentExamAnswers @exam_id=5,@Student_ID=4;



