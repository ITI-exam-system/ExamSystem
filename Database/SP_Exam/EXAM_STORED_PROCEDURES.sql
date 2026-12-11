--EXAM_STORED_PROCEDURES

/* ---------------------------------------------------------------------
   EXAM: GENERATE
   Rules: 3 True/False + 7 MCQ, or 4 True/False + 6 MCQ (10 questions),
   random picks, a new model number per course, and a set of questions
   that differs from every existing model of the same course.
   --------------------------------------------------------------------- */

create procedure dbo.sp_Exam_Generate @Course_ID int,@TF_Count int,@MCQ_Count int,@Duration int = 60,@New_Exam_ID int = null output
as
begin
    set nocount on;
    if not exists (select 1 from dbo.Course where Course_ID = @Course_ID)
        throw 50030, N'Course does not exist.', 1;
    if not ((@TF_Count = 3 and @MCQ_Count = 7) or (@TF_Count = 4 and @MCQ_Count = 6))
        throw 50031, N'An exam must be 3 True/False + 7 MCQ, or 4 True/False + 6 MCQ.', 1;
    if @Duration <= 0
        throw 50032, N'Duration must be greater than zero.', 1;
    -- only questions that have a model answer can enter an exam
    if (select COUNT(*)
        from dbo.Question q
        join dbo.Model_Answer ma on ma.Question_ID = q.Question_ID
        where q.Course_ID = @Course_ID and q.Type_ID = 1) < @TF_Count
        throw 50033, N'Not enough True/False questions with model answers in this course.', 1;

    if (select COUNT(*)
        from dbo.Question q
        join dbo.Model_Answer ma on ma.Question_ID = q.Question_ID
        where q.Course_ID = @Course_ID and q.Type_ID = 2) < @MCQ_Count
        throw 50034, N'Not enough MCQ questions with model answers in this course.', 1;

    declare @Picked table (Question_ID int not null primary key, Grade int not null);
    declare @Attempt      int = 0;
    declare @Is_Duplicate bit = 1;

    -- pick randomly, and retry while the set matches an existing model of this course
    while @Is_Duplicate = 1 and @Attempt < 50
    begin
        set @Attempt += 1;
        delete from @Picked;
        insert into @Picked (Question_ID, Grade)
        select top (@TF_Count) q.Question_ID, q.Grade
        from dbo.Question q
        join dbo.Model_Answer ma on ma.Question_ID = q.Question_ID
        where q.Course_ID = @Course_ID and q.Type_ID = 1
        order by NEWID();

        insert into @Picked (Question_ID, Grade)
        select top (@MCQ_Count) q.Question_ID, q.Grade
        from dbo.Question q
        join dbo.Model_Answer ma on ma.Question_ID = q.Question_ID
        where q.Course_ID = @Course_ID and q.Type_ID = 2
        order by NEWID();

        set @Is_Duplicate = case when exists
        (
            select 1
            from dbo.Exam e
            where e.Course_ID = @Course_ID
              and (select COUNT(*) from dbo.Exam_Question x where x.Exam_ID = e.Exam_ID) = 10
              and (select COUNT(*) from dbo.Exam_Question x
                   where x.Exam_ID = e.Exam_ID
                     and x.Question_ID in (select Question_ID from @Picked)) = 10
        ) then 1 else 0 end;
    end;

    if @Is_Duplicate = 1
        throw 50035, N'Could not build a new unique question set; add more questions to the bank.', 1;

    begin try
        begin transaction;
        insert into dbo.Exam (Course_ID, Model_No, Total_Degree, Duration)
        values (@Course_ID,
                (select ISNULL(MAX(Model_No), 0) + 1 from dbo.Exam where Course_ID = @Course_ID),
                (select SUM(Grade) from @Picked),
                @Duration);

        set @New_Exam_ID = SCOPE_IDENTITY();

        insert into dbo.Exam_Question (Exam_ID, Question_ID, Question_Order)
        select @New_Exam_ID, Question_ID, ROW_NUMBER() over (order by NEWID())
        from @Picked;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch

    select e.Exam_ID, e.Course_ID, e.Model_No, e.Total_Degree, e.Duration
    from dbo.Exam e
    where e.Exam_ID = @New_Exam_ID;
end;
go

/* ---------------------------------------------------------------------
   EXAM: SUBMIT ANSWERS
   Student enters name, exam number and answers (table type dbo.Answer_List).
   Questions left out of the table are stored as unanswered (NULL).
   --------------------------------------------------------------------- */


-- table type used to send a student's answers to sp_Exam_SubmitAnswers
create type dbo.Answer_List as table
(
    Question_ID        int not null primary key,
    Selected_Choice_ID int null
);
go

create procedure dbo.sp_Exam_SubmitAnswers @Student_Name nvarchar(100),@Exam_ID int,@Answers dbo.Answer_List readonly
as
begin
    set nocount on;
    declare @Student_ID int;
    declare @Course_ID  int;

    if (select COUNT(*) from dbo.Student where Student_Name = @Student_Name) <> 1
        throw 50040, N'Student name must match exactly one student.', 1;

    select @Student_ID = Student_ID from dbo.Student where Student_Name = @Student_Name;
    select @Course_ID = Course_ID from dbo.Exam where Exam_ID = @Exam_ID;
    if @Course_ID is null
        throw 50041, N'Exam does not exist.', 1;
    if not exists (select 1 from dbo.Student_Course where Student_ID = @Student_ID and Course_ID = @Course_ID)
        throw 50042, N'Student is not enrolled in this exam course.', 1;
    if exists (select 1 from dbo.Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID)
        throw 50043, N'This exam was already submitted.', 1;
    if exists (select 1 from @Answers a
               where not exists (select 1 from dbo.Exam_Question eq
                                 where eq.Exam_ID = @Exam_ID and eq.Question_ID = a.Question_ID))
        throw 50044, N'An answer refers to a question that is not in this exam.', 1;
    if exists (select 1 from @Answers a
               where a.Selected_Choice_ID is not null
                 and not exists (select 1 from dbo.Choice c
                                 where c.Choice_ID = a.Selected_Choice_ID and c.Question_ID = a.Question_ID))
        throw 50045, N'A selected choice does not belong to its question.', 1;

    begin try
        begin transaction;
        insert into dbo.Student_Exam (Student_ID, Exam_ID)
        values (@Student_ID, @Exam_ID);

        insert into dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Selected_Choice_ID)
        select @Student_ID, @Exam_ID, eq.Question_ID, a.Selected_Choice_ID
        from dbo.Exam_Question eq
        left join @Answers a on a.Question_ID = eq.Question_ID
        where eq.Exam_ID = @Exam_ID;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch

    select @Student_Name as Student_Name,@Exam_ID as Exam_ID,
    (select COUNT(*) from @Answers where Selected_Choice_ID is not null) as Answered_Count;
end;
go

/* ---------------------------------------------------------------------
   EXAM: CORRECT
   Compares answers with model answers, stores the score, and returns
   the score, total degree, percentage and a question-by-question review.
   --------------------------------------------------------------------- */
create or alter procedure dbo.sp_Exam_Correct @Student_Name nvarchar(100),@Exam_ID int
as
begin
    set nocount on;
    declare @Student_ID int;
    declare @Score      int;
    declare @Total      int;
    declare @Percentage decimal(5,2);

    if (select COUNT(*) from dbo.Student where Student_Name = @Student_Name) <> 1
        throw 50050, N'Student name must match exactly one student.', 1;

    select @Student_ID = Student_ID from dbo.Student where Student_Name = @Student_Name;

    if not exists (select 1 from dbo.Student_Exam where Student_ID = @Student_ID and Exam_ID = @Exam_ID)
        throw 50051, N'No submission found for this student and exam.', 1;

    -- every question in the exam must have a model answer before correcting
    if exists (select 1
               from dbo.Exam_Question eq
               where eq.Exam_ID = @Exam_ID
                 and not exists (select 1 from dbo.Model_Answer ma
                                 where ma.Question_ID = eq.Question_ID))
        throw 50052, N'Correction stopped: some questions in this exam have no model answer.', 1;

    select @Total = Total_Degree from dbo.Exam where Exam_ID = @Exam_ID;

    select @Score = SUM(case when sa.Selected_Choice_ID = ma.Correct_Choice_ID then q.Grade else 0 end)
    from dbo.Student_Answer sa
    join dbo.Model_Answer ma on ma.Question_ID = sa.Question_ID
    join dbo.Question q on q.Question_ID = sa.Question_ID
    where sa.Student_ID = @Student_ID and sa.Exam_ID = @Exam_ID;

    set @Score = ISNULL(@Score, 0);
    set @Percentage = CAST(@Score * 100.0 / @Total as decimal(5,2));

    update dbo.Student_Exam
    set Score = @Score
    where Student_ID = @Student_ID and Exam_ID = @Exam_ID;

    select @Student_Name as Student_Name,
           @Exam_ID as Exam_ID,
           @Score as Score,
           @Total as Total_Degree,
           @Percentage as Percentage;

    select q.Question_ID, q.Question_Text,
           sc.Choice_Text as Selected_Answer,
           mc.Choice_Text as Correct_Answer,
           case when sa.Selected_Choice_ID = ma.Correct_Choice_ID then 1 else 0 end as Is_Correct
    from dbo.Student_Answer sa
    join dbo.Exam_Question eq on eq.Exam_ID = sa.Exam_ID and eq.Question_ID = sa.Question_ID
    join dbo.Question q on q.Question_ID = sa.Question_ID
    join dbo.Model_Answer ma on ma.Question_ID = sa.Question_ID
    join dbo.Choice mc on mc.Choice_ID = ma.Correct_Choice_ID
    left join dbo.Choice sc on sc.Choice_ID = sa.Selected_Choice_ID
    where sa.Student_ID = @Student_ID and sa.Exam_ID = @Exam_ID
    order by eq.Question_Order;
end;
go

-- =====================================================================
-- 1) NEW: sp_Exam_GetQuestions
--    returns the exam questions and choices for the student GUI
--    no Is_Correct, no Model_Answer join, no correct-answer info
-- =====================================================================
create or alter procedure dbo.sp_Exam_GetQuestions @Exam_ID int
as
begin
    set nocount on;
    if not exists (select 1 from dbo.Exam where Exam_ID = @Exam_ID)
        throw 50060, N'Exam does not exist.', 1;

    -- result set 1: exam header
    select e.Exam_ID,e.Course_ID,c.Course_Name,e.Total_Degree,e.Duration
    from dbo.Exam e
    join dbo.Course c on c.Course_ID = e.Course_ID
    where e.Exam_ID = @Exam_ID;

    -- result set 2: questions in exam order
    select eq.Question_Order,q.Question_ID,q.Question_Text,q.Grade, qt.Type_Name
    from dbo.Exam_Question eq
    join dbo.Question q on q.Question_ID = eq.Question_ID
    join dbo.Question_Type qt on qt.Type_ID = q.Type_ID
    where eq.Exam_ID = @Exam_ID
    order by eq.Question_Order;

    -- result set 3: choices of those questions (no correctness info)
    select c.Question_ID,c.Choice_ID,c.Choice_Text
    from dbo.Choice c
    where c.Question_ID in (select Question_ID from dbo.Exam_Question where Exam_ID = @Exam_ID)
    order by c.Question_ID, c.Choice_ID;
end
go