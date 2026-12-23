using System.ComponentModel.DataAnnotations;
using ExamSystem.BLL.Dtos;

namespace ExamSystem.UI.Models;

// ---------------- Sign in ----------------
public sealed class LoginViewModel
{
    [Required(ErrorMessage = "Please enter your email.")]
    [EmailAddress(ErrorMessage = "Please enter a valid email address.")]
    [StringLength(150, ErrorMessage = "The email must not exceed 150 characters.")]
    [Display(Name = "Email")]
    public string? Email { get; set; }
}

// ---------------- Student: dashboard ----------------
public sealed class StudentDashboardViewModel
{
    public string StudentName { get; set; } = string.Empty;
    public List<AvailableExamViewModel> Available { get; set; } = new();
    public List<ExamResultRowViewModel> Results { get; set; } = new();
    public string? Error { get; set; }
    public List<StudentCourseDto> Courses { get; set; } = new();
}

public sealed class AvailableExamViewModel
{
    public int ExamId { get; set; }
    public string CourseName { get; set; } = string.Empty;
    public int ModelNo { get; set; }
    public int TotalDegree { get; set; }
    public int DurationMinutes { get; set; }
}

public sealed class ExamResultRowViewModel
{
    public int ExamId { get; set; }
    public string CourseName { get; set; } = string.Empty;
    public int ModelNo { get; set; }
    public string ScoreText { get; set; } = string.Empty;
    public string? PercentageText { get; set; }
}

// ---------------- Student: taking an exam ----------------
public sealed class TakeExamViewModel
{
    public int StudentId { get; set; }
    public string StudentName { get; set; } = string.Empty;
    public int ExamId { get; set; }
    public string CourseName { get; set; } = string.Empty;
    public int TotalDegree { get; set; }
    public int DurationMinutes { get; set; }
    public List<TakeQuestionViewModel> Questions { get; set; } = new();
}

public sealed class TakeQuestionViewModel
{
    public int QuestionId { get; set; }
    public int Order { get; set; }
    public string Text { get; set; } = string.Empty;
    public int Grade { get; set; }
    public string TypeName { get; set; } = string.Empty;
    public List<TakeChoiceViewModel> Choices { get; set; } = new();
}

public sealed class TakeChoiceViewModel
{
    public int ChoiceId { get; set; }
    public string Text { get; set; } = string.Empty;
}

public sealed class SubmitExamViewModel
{
    public int ExamId { get; set; }
    public List<AnswerPostModel> Answers { get; set; } = new();
}

public sealed class AnswerPostModel
{
    public int QuestionId { get; set; }
    public int? SelectedChoiceId { get; set; }
}

// ---------------- Student: result ----------------
public sealed class ResultViewModel
{
    public string StudentName { get; set; } = string.Empty;
    public int ExamId { get; set; }
    public int? ModelNo { get; set; }
    public int Score { get; set; }
    public int TotalDegree { get; set; }
    public string PercentageText { get; set; } = "0.0";
    public int CorrectCount { get; set; }
    public int WrongCount { get; set; }
    public int NotAnsweredCount { get; set; }
    public List<ReviewRowViewModel> Reviews { get; set; } = new();
    public string? Error { get; set; }
}

public sealed class ReviewRowViewModel
{
    public int Number { get; set; }
    public string QuestionText { get; set; } = string.Empty;
    public string? SelectedAnswer { get; set; }
    public string? CorrectAnswer { get; set; }
    public bool IsCorrect { get; set; }
}

// ---------------- Instructor ----------------
public sealed class GenerateExamViewModel
{
    [Required(ErrorMessage = "Please choose a course.")]
    [Range(1, int.MaxValue, ErrorMessage = "Please choose a course.")]
    public int? CourseId { get; set; }

    [Required(ErrorMessage = "Please choose the exam composition.")]
    [RegularExpression("^(3-7|4-6)$", ErrorMessage = "Choose one of the allowed compositions.")]
    [Display(Name = "Composition")]
    public string? Composition { get; set; } = "3-7";

    [Required(ErrorMessage = "Please enter the duration.")]
    [Range(1, 600, ErrorMessage = "The duration must be between 1 and 600 minutes.")]
    [Display(Name = "Duration (minutes)")]
    public int? DurationMinutes { get; set; } = 60;
    public List<CourseCardViewModel> Courses { get; set; } = new();
}

public sealed class CourseCardViewModel
{
    public int CourseId { get; set; }
    public string CourseName { get; set; } = string.Empty;
    public string DepartmentName { get; set; } = string.Empty;
    public int StudentCount { get; set; }
    public int ExamCount { get; set; }
}

public sealed class GeneratedExamViewModel
{
    public int ExamId { get; set; }
    public int CourseId { get; set; }
    public string CourseName { get; set; } = string.Empty;
    public int QuestionCount { get; set; }
    public int TotalDegree { get; set; }
    public int DurationMinutes { get; set; }
}

public sealed class ErrorViewModel
{
    public string? RequestId { get; set; }
    public bool ShowRequestId => !string.IsNullOrEmpty(RequestId);
}
