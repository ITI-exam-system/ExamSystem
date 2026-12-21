namespace ExamSystem.BLL.Exceptions;

/// <summary>
/// Base class of every error the BLL raises. Messages are fixed and safe to show to users:
/// they never contain SQL text. The original database error (if any) is kept as InnerException.
/// </summary>
public class ExamServiceException : Exception
{
    public ExamServiceException(string message, Exception? innerException = null)
        : base(message, innerException)
    {
    }
}

/// <summary>Invalid input detected by the service before the database is called.</summary>
public sealed class ExamValidationException : ExamServiceException
{
    public ExamValidationException(string message) : base(message) { }
}

public sealed class ExamNotFoundException : ExamServiceException
{
    public int ExamId { get; }

    public ExamNotFoundException(int examId) : base($"Exam {examId} was not found.")
    {
        ExamId = examId;
    }
}

public sealed class StudentNotFoundException : ExamServiceException
{
    public StudentNotFoundException() : base("The student name does not match exactly one student.") { }
}

public sealed class StudentNotEnrolledException : ExamServiceException
{
    public StudentNotEnrolledException() : base("The student is not enrolled in the course of this exam.") { }
}

public sealed class ExamAlreadySubmittedException : ExamServiceException
{
    public ExamAlreadySubmittedException() : base("This exam was already submitted by this student.") { }
}

public sealed class InvalidAnswerException : ExamServiceException
{
    public InvalidAnswerException() : base("One or more answers do not belong to this exam.") { }
}

public sealed class SubmissionNotFoundException : ExamServiceException
{
    public SubmissionNotFoundException() : base("No submission was found for this student and exam.") { }
}

public sealed class ExamNotCorrectableException : ExamServiceException
{
    public ExamNotCorrectableException() : base("This exam cannot be corrected because some questions have no model answer.") { }
}

public sealed class CourseNotFoundException : ExamServiceException
{
    public CourseNotFoundException() : base("The course was not found.") { }
}

public sealed class InvalidExamCompositionException : ExamServiceException
{
    public InvalidExamCompositionException() : base("The requested exam composition or duration is not valid.") { }
}

public sealed class NotEnoughQuestionsException : ExamServiceException
{
    public NotEnoughQuestionsException() : base("The question bank of this course does not have enough questions for a new exam.") { }
}

public sealed class CourseNotAssignedException : ExamServiceException
{
    public CourseNotAssignedException() : base("You can only generate exams for the courses you teach.") { }
}
