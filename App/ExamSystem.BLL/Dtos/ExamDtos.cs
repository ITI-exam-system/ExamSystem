namespace ExamSystem.BLL.Dtos;

public sealed record ChoiceDto(int ChoiceId, string Text);

public sealed record QuestionDto(
    int QuestionId,
    int Order,
    string Text,
    int Grade,
    string TypeName,
    IReadOnlyList<ChoiceDto> Choices);

public sealed record ExamDto(
    int ExamId,
    int CourseId,
    string CourseName,
    int TotalDegree,
    int DurationMinutes,
    IReadOnlyList<QuestionDto> Questions);

public sealed record AnswerInputDto(int QuestionId, int? SelectedChoiceId);

public sealed record SubmissionResultDto(string StudentName, int ExamId, int AnsweredCount);

public sealed record ReviewItemDto(
    int QuestionId,
    string QuestionText,
    string? SelectedAnswer,
    string? CorrectAnswer,
    bool IsCorrect);

public sealed record ExamResultDto(
    string StudentName,
    int ExamId,
    int Score,
    int TotalDegree,
    decimal Percentage,
    IReadOnlyList<ReviewItemDto> Reviews);
