namespace ExamSystem.DAL.Models;

internal sealed class ExamData
{
    public int ExamId { get; init; }
    public int CourseId { get; init; }
    public string CourseName { get; init; } = string.Empty;
    public int TotalDegree { get; init; }
    public int Duration { get; init; }
    public List<QuestionData> Questions { get; } = new();
}

internal sealed class QuestionData
{
    public int QuestionId { get; init; }
    public int Order { get; init; }
    public string Text { get; init; } = string.Empty;
    public int Grade { get; init; }
    public string TypeName { get; init; } = string.Empty;
    public List<ChoiceData> Choices { get; } = new();
}

internal sealed record ChoiceData(int ChoiceId, int QuestionId, string Text);

internal sealed record AnswerData(int QuestionId, int? SelectedChoiceId);

internal sealed record SubmissionData(string StudentName, int ExamId, int AnsweredCount);

internal sealed class ExamResultData
{
    public string StudentName { get; init; } = string.Empty;
    public int ExamId { get; init; }
    public int Score { get; init; }
    public int TotalDegree { get; init; }
    public decimal Percentage { get; init; }
    public List<AnswerReviewData> Reviews { get; } = new();
}

internal sealed record AnswerReviewData(
    int QuestionId,
    string QuestionText,
    string? SelectedAnswer,
    string? CorrectAnswer,
    bool IsCorrect);

internal sealed record AccountData(string Role, int UserId, string Name, string Email);

internal sealed record InstructorCourseData(
    int CourseId,
    string CourseName,
    string DepartmentName,
    int StudentCount,
    int ExamCount);

internal sealed record StudentExamData(
    int ExamId,
    int CourseId,
    string CourseName,
    int ModelNo,
    int TotalDegree,
    int Duration,
    bool Taken,
    int? Score);
