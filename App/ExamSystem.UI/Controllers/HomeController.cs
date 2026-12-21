using System.Diagnostics;
using ExamSystem.UI.Models;
using Microsoft.AspNetCore.Mvc;

namespace ExamSystem.UI.Controllers;

public sealed class HomeController : Controller
{
    public IActionResult Index()
    {
        if (User.IsInRole(AppRoles.Instructor))
        {
            return RedirectToAction("Generate", "Admin");
        }

        if (User.IsInRole(AppRoles.Student))
        {
            return RedirectToAction("Index", "Exam");
        }

        return RedirectToAction("Login", "Account");
    }

    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public IActionResult Error() =>
        View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
}
