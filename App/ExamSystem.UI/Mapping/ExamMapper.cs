using System.Globalization;
using ExamSystem.BLL.Dtos;
using ExamSystem.UI.Models;

namespace ExamSystem.UI.Mapping;

/// <summary>Hand-written mapping from BLL DTOs to presentation ViewModels.</summary>
public static class ExamMapper
{
    public static TakeExamViewModel ToTakeViewModel(ExamDto exam, int studentId, string studentName) => new()
    {
        StudentId = studentId,
        StudentName = studentName,
        ExamId = exam.ExamId,
        CourseName = exam.CourseName,
        TotalDegree = exam.TotalDegree,
        DurationMinutes = exam.DurationMinutes,
        Questions = exam.Questions.Select(q => new TakeQuestionViewModel
        {
            QuestionId = q.QuestionId,
            Order = q.Order,
            Text = q.Text,
            Grade = q.Grade,
            TypeName = q.TypeName,
            Choices = q.Choices.Select(c => new TakeChoiceViewModel
            {
                ChoiceId = c.ChoiceId,
                Text = c.Text
            }).ToList()
        }).ToList()
    };

    public static StudentDashboardViewModel ToDashboard(string studentName, IEnumerable<StudentExamDto> exams)
    {
        var model = new StudentDashboardViewModel { StudentName = studentName };

        foreach (var exam in exams)
        {
            if (!exam.Taken)
            {
                model.Available.Add(new AvailableExamViewModel
                {
                    ExamId = exam.ExamId,
                    CourseName = exam.CourseName,
                    ModelNo = exam.ModelNo,
                    TotalDegree = exam.TotalDegree,
                    DurationMinutes = exam.DurationMinutes
                });
                continue;
            }

            model.Results.Add(new ExamResultRowViewModel
            {
                ExamId = exam.ExamId,
                CourseName = exam.CourseName,
                ModelNo = exam.ModelNo,
                ScoreText = exam.Score.HasValue ? $"{exam.Score} / {exam.TotalDegree}" : "Submitted",
                PercentageText = exam.Score.HasValue && exam.TotalDegree > 0
                    ? Percent(exam.Score.Value, exam.TotalDegree)
                    : null
            });
        }

        return model;
    }

    public static ResultViewModel ToResultViewModel(ExamResultDto result)
    {
        var rows = new List<ReviewRowViewModel>();
        var number = 1;

        foreach (var review in result.Reviews)
        {
            rows.Add(new ReviewRowViewModel
            {
                Number = number++,
                QuestionText = review.QuestionText,
                SelectedAnswer = review.SelectedAnswer,
                CorrectAnswer = review.CorrectAnswer,
                IsCorrect = review.IsCorrect
            });
        }

        return new ResultViewModel
        {
            StudentName = result.StudentName,
            ExamId = result.ExamId,
            Score = result.Score,
            TotalDegree = result.TotalDegree,
            PercentageText = result.Percentage.ToString("0.0", CultureInfo.InvariantCulture),
            CorrectCount = rows.Count(r => r.IsCorrect),
            NotAnsweredCount = rows.Count(r => r.SelectedAnswer is null),
            WrongCount = rows.Count(r => !r.IsCorrect && r.SelectedAnswer is not null),
            Reviews = rows
        };
    }

    public static List<CourseCardViewModel> ToCourseCards(IEnumerable<InstructorCourseDto> courses) =>
        courses.Select(c => new CourseCardViewModel
        {
            CourseId = c.CourseId,
            CourseName = c.CourseName,
            DepartmentName = c.DepartmentName,
            StudentCount = c.StudentCount,
            ExamCount = c.ExamCount
        }).ToList();

    public static GeneratedExamViewModel ToGeneratedViewModel(ExamDto exam) => new()
    {
        ExamId = exam.ExamId,
        CourseId = exam.CourseId,
        CourseName = exam.CourseName,
        QuestionCount = exam.Questions.Count,
        TotalDegree = exam.TotalDegree,
        DurationMinutes = exam.DurationMinutes
    };

    private static string Percent(int score, int total) =>
        (score * 100.0 / total).ToString("0.0", CultureInfo.InvariantCulture);
}
