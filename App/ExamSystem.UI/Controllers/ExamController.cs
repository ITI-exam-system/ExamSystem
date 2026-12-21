using ExamSystem.BLL;
using ExamSystem.BLL.Dtos;
using ExamSystem.BLL.Exceptions;
using ExamSystem.UI.Mapping;
using ExamSystem.UI.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ExamSystem.UI.Controllers;

/// <summary>Student area: dashboard, taking an exam and the result. The student is the signed-in user.</summary>
[Authorize(Roles = AppRoles.Student)]
public sealed class ExamController : AppController
{
    private readonly IExamService _service;

    public ExamController(IExamService service, ILogger<ExamController> logger) : base(logger)
    {
        _service = service;
    }

    [HttpGet]
    public async Task<IActionResult> Index()
    {
        try
        {
            var exams = await _service.GetStudentExamsAsync(User.GetUserId());
            return View(ExamMapper.ToDashboard(User.GetUserName(), exams));
        }
        catch (ExamServiceException ex)
        {
            return View(new StudentDashboardViewModel
            {
                StudentName = User.GetUserName(),
                Error = MessageFor(ex)
            });
        }
    }

    [HttpGet]
    public async Task<IActionResult> Take(int examId)
    {
        try
        {
            var studentId = User.GetUserId();

            var exam = await _service.GetExamQuestionsAsync(examId);

            var courses = await _service.GetStudentCoursesAsync(studentId);
            if (!courses.Any(c => c.CourseId == exam.CourseId))
            {
                TempData["Error"] = "This exam is not available for you.";
                return RedirectToAction(nameof(Index));
            }

            var taken = (await _service.GetStudentExamsAsync(studentId)).Any(e => e.ExamId == examId);
            if (taken)
            {
                TempData["Info"] = "You have already submitted this exam. Here is your result.";
                return RedirectToAction(nameof(Result), new { examId });
            }

            return View(ExamMapper.ToTakeViewModel(exam, studentId, User.GetUserName()));
        }
        catch (ExamServiceException ex)
        {
            TempData["Error"] = MessageFor(ex);
            return RedirectToAction(nameof(Index));
        }
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Submit(SubmitExamViewModel model)
    {
        var answers = model.Answers
            .Select(a => new AnswerInputDto(a.QuestionId, a.SelectedChoiceId))
            .ToList();

        try
        {
            await _service.SubmitAnswersAsync(User.GetUserName(), model.ExamId, answers);
            return RedirectToAction(nameof(Result), new { examId = model.ExamId });
        }
        catch (ExamAlreadySubmittedException)
        {
            TempData["Info"] = "You have already submitted this exam. Here is your result.";
            return RedirectToAction(nameof(Result), new { examId = model.ExamId });
        }
        catch (ExamServiceException ex)
        {
            TempData["Error"] = MessageFor(ex);
            return RedirectToAction(nameof(Index));
        }
    }

    [HttpGet]
    public async Task<IActionResult> Result(int examId)
    {
        try
        {
            var result = await _service.CorrectExamAsync(User.GetUserName(), examId);
            var model = ExamMapper.ToResultViewModel(result);

            var exams = await _service.GetStudentExamsAsync(User.GetUserId());
            model.ModelNo = exams.FirstOrDefault(e => e.ExamId == examId)?.ModelNo;

            return View(model);
        }
        catch (ExamServiceException ex)
        {
            return View(new ResultViewModel
            {
                StudentName = User.GetUserName(),
                ExamId = examId,
                Error = MessageFor(ex)
            });
        }
    }
}
