--sp exam questions
 create or alter procedure GetExamQuestions
    @ExamID int
as
begin
select
        E.Exam_ID,
        Q.Question_ID,
        Q.Question_Text,
        Q.grade,
        QT.Type_Name,
        EQ.Question_order,
        QC.Choice_ID,
        QC.Choice_Text

   from Exam E

    inner join Exam_Question EQ
        on E.Exam_ID = EQ.Exam_ID

   inner join Question Q
        on EQ.Question_ID = Q.Question_ID

     inner join Question_type QT
        on Q.type_ID = QT.type_ID

   left join Choice QC
        on Q.Question_ID = QC.Question_ID

   where E.Exam_ID = @ExamID

    order by EQ.Question_order, QC.Choice_ID;
end
go
