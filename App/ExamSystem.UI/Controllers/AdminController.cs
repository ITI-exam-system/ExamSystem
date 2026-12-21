using ExamSystem.BLL;
using ExamSystem.BLL.Exceptions;
using ExamSystem.UI.Mapping;
using ExamSystem.UI.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ExamSystem.UI.Controllers;

/// <summary>Instructor area: generate an exam for one of the courses the instructor teaches.</summary>
[Authorize(Roles = AppRoles.Instructor)]
public sealed class AdminController : AppController
{
    private readonly IExamService _service;

    public AdminController(IExamService service, ILogger<AdminController> logger) : base(logger)
    {
        _service = service;
    }

    [HttpGet]
    public async Task<IActionResult> Generate()
    {
        var model = new GenerateExamViewModel();
        await LoadCoursesAsync(model);
        return View(model);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Generate(GenerateExamViewModel model)
    {
        if (!ModelState.IsValid)
        {
            await LoadCoursesAsync(model);
            return View(model);
        }

        var parts = model.Composition!.Split('-');
        var trueFalse = int.Parse(parts[0]);
        var mcq = int.Parse(parts[1]);

        try
        {
            var exam = await _service.GenerateExamAsync(
                User.GetUserId(),
                model.CourseId!.Value,
                trueFalse,
                mcq,
                model.DurationMinutes!.Value);

            return View("Generated", ExamMapper.ToGeneratedViewModel(exam));
        }
        catch (ExamServiceException ex)
        {
            ModelState.AddModelError(string.Empty, MessageFor(ex));
            await LoadCoursesAsync(model);
            return View(model);
        }
    }

    private async Task LoadCoursesAsync(GenerateExamViewModel model)
    {
        try
        {
            var courses = await _service.GetInstructorCoursesAsync(User.GetUserId());
            model.Courses = ExamMapper.ToCourseCards(courses);
        }
        catch (ExamServiceException ex)
        {
            ModelState.AddModelError(string.Empty, MessageFor(ex));
        }
    }
}
