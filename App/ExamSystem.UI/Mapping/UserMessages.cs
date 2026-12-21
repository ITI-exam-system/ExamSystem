using ExamSystem.BLL.Exceptions;

namespace ExamSystem.UI.Mapping;

/// <summary>Friendly, fixed messages shown to users. SQL text never reaches this layer.</summary>
public static class UserMessages
{
    public const string Generic = "Something went wrong. Please try again.";

    public static string For(ExamServiceException ex) => ex switch
    {
        ExamValidationException validation => validation.Message,
        ExamNotFoundException => "Exam not found. Please check the exam number.",
        StudentNotFoundException => "Your account could not be matched to exactly one student record (another student may have the same name). Please contact the administrator.",
        StudentNotEnrolledException => "You are not enrolled in the course of this exam.",
        ExamAlreadySubmittedException => "You have already submitted this exam.",
        InvalidAnswerException => "One of the answers is not valid for this exam.",
        SubmissionNotFoundException => "No submission was found for this student and exam.",
        ExamNotCorrectableException => "This exam cannot be corrected yet because some questions have no model answer.",
        CourseNotFoundException => "Course not found. Please choose a course from the list.",
        CourseNotAssignedException => "You can only generate exams for the courses you teach.",
        InvalidExamCompositionException => "The exam composition or duration is not valid.",
        NotEnoughQuestionsException => "The question bank of this course does not have enough questions for a new exam.",
        _ => Generic
    };

    public static bool IsUnexpected(ExamServiceException ex) => ex.GetType() == typeof(ExamServiceException);
}
