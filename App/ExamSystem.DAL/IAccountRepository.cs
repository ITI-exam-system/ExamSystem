using ExamSystem.DAL.Models;

namespace ExamSystem.DAL;

internal interface IAccountRepository
{
    /// <summary>Returns the instructor or student that owns this email, or null.</summary>
    Task<AccountData?> GetByEmailAsync(string email);
}
