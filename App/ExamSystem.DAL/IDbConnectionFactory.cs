using Microsoft.Data.SqlClient;

namespace ExamSystem.DAL;

internal interface IDbConnectionFactory
{
    SqlConnection CreateConnection();
}
