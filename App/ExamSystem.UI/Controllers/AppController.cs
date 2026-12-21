using ExamSystem.BLL.Exceptions;
using ExamSystem.UI.Mapping;
using Microsoft.AspNetCore.Mvc;

namespace ExamSystem.UI.Controllers;

public abstract class AppController : Controller
{
    private readonly ILogger _logger;

    protected AppController(ILogger logger)
    {
        _logger = logger;
    }

    protected string MessageFor(ExamServiceException ex)
    {
        if (UserMessages.IsUnexpected(ex))
        {
            _logger.LogError(ex, "Unexpected database error.");
        }

        return UserMessages.For(ex);
    }

    protected void LogUnexpected(Exception ex) => _logger.LogError(ex, "Unexpected error.");
}
