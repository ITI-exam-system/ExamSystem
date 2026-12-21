using System.Data;
using ExamSystem.DAL.Models;
using Microsoft.Data.SqlClient;

namespace ExamSystem.DAL;

internal sealed class AccountRepository : IAccountRepository
{
    private readonly IDbConnectionFactory _connectionFactory;

    public AccountRepository(IDbConnectionFactory connectionFactory)
    {
        _connectionFactory = connectionFactory;
    }

    public async Task<AccountData?> GetByEmailAsync(string email)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Account_GetByEmail";
            command.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;

            await using var reader = await command.ExecuteReaderAsync();

            if (!await reader.ReadAsync())
            {
                return null;
            }

            return new AccountData(
                reader.GetString(reader.GetOrdinal("Account_Role")),
                reader.GetInt32(reader.GetOrdinal("User_ID")),
                reader.GetString(reader.GetOrdinal("User_Name")),
                reader.GetString(reader.GetOrdinal("Email")));
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }
}
