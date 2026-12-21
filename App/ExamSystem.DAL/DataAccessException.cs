namespace ExamSystem.DAL;

/// <summary>
/// Thrown by the repository when SQL Server raises an error. Carries only the SQL error
/// number so the BLL can translate it without referencing SqlClient.
/// </summary>
internal sealed class DataAccessException : Exception
{
    public int ErrorNumber { get; }

    public DataAccessException(int errorNumber, Exception innerException)
        : base("A database error occurred.", innerException)
    {
        ErrorNumber = errorNumber;
    }
}
