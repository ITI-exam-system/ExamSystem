using System.Net.Mail;
using ExamSystem.BLL.Dtos;
using ExamSystem.BLL.Exceptions;
using ExamSystem.DAL;

namespace ExamSystem.BLL;

internal sealed class AccountService : IAccountService
{
    private const int MaxEmailLength = 150;

    private readonly IAccountRepository _repository;

    public AccountService(IAccountRepository repository)
    {
        _repository = repository;
    }

    public async Task<AccountDto?> FindByEmailAsync(string email)
    {
        var normalized = Normalize(email);

        try
        {
            var account = await _repository.GetByEmailAsync(normalized);
            if (account is null)
            {
                return null;
            }

            var role = account.Role switch
            {
                "Instructor" => UserRole.Instructor,
                "Student" => UserRole.Student,
                _ => throw new ExamServiceException("A database error occurred.")
            };

            return new AccountDto(role, account.UserId, account.Name, account.Email);
        }
        catch (DataAccessException ex)
        {
            throw new ExamServiceException("A database error occurred.", ex);
        }
    }

    private static string Normalize(string? email)
    {
        var value = email?.Trim();

        if (string.IsNullOrEmpty(value)
            || value.Length > MaxEmailLength
            || !MailAddress.TryCreate(value, out var address)
            || !string.Equals(address.Address, value, StringComparison.Ordinal))
        {
            throw new ExamValidationException("Please enter a valid email address.");
        }

        return value;
    }
}
