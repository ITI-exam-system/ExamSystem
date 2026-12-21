using System.Security.Claims;
using ExamSystem.BLL;
using ExamSystem.BLL.Dtos;
using ExamSystem.BLL.Exceptions;
using ExamSystem.UI.Mapping;
using ExamSystem.UI.Models;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace ExamSystem.UI.Controllers;

/// <summary>
/// Sign in by email. The database tells whether the email belongs to a student or an instructor.
/// </summary>
public sealed class AccountController : AppController
{
    private readonly IAccountService _accounts;

    public AccountController(IAccountService accounts, ILogger<AccountController> logger) : base(logger)
    {
        _accounts = accounts;
    }

    [HttpGet, AllowAnonymous]
    public IActionResult Login()
    {
        if (User.Identity?.IsAuthenticated == true)
        {
            return RedirectToAction("Index", "Home");
        }

        return View(new LoginViewModel());
    }

    [HttpPost, AllowAnonymous, ValidateAntiForgeryToken]
    public async Task<IActionResult> Login(LoginViewModel model)
    {
        if (!ModelState.IsValid)
        {
            return View(model);
        }

        try
        {
            var account = await _accounts.FindByEmailAsync(model.Email!);

            if (account is null)
            {
                await Task.Delay(500);
                ModelState.AddModelError(string.Empty, "This email is not registered in the system.");
                return View(model);
            }

            var role = account.Role == UserRole.Instructor ? AppRoles.Instructor : AppRoles.Student;

            var claims = new List<Claim>
            {
                new(ClaimTypes.NameIdentifier, account.UserId.ToString()),
                new(ClaimTypes.Name, account.Name),
                new(ClaimTypes.Email, account.Email),
                new(ClaimTypes.Role, role)
            };
            var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);

            await HttpContext.SignInAsync(
                CookieAuthenticationDefaults.AuthenticationScheme,
                new ClaimsPrincipal(identity));

            return RedirectToAction("Index", "Home");
        }
        catch (ExamServiceException ex)
        {
            ModelState.AddModelError(string.Empty, MessageFor(ex));
            return View(model);
        }
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToAction("Login");
    }

    [HttpGet, AllowAnonymous]
    public IActionResult AccessDenied() => View();
}
