using ExamSystem.BLL.Dtos;

namespace ExamSystem.BLL;

public interface IAccountService
{
    /// <summary>
    /// Finds the instructor or student that owns this email. Returns null when the email is not registered.
    /// </summary>
    /// <exception cref="Exceptions.ExamValidationException">The email is empty or not a valid address.</exception>
    Task<AccountDto?> FindByEmailAsync(string email);
}
