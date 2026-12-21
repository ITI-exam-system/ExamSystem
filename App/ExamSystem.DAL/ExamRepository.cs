using System.Data;
using ExamSystem.DAL.Models;
using Microsoft.Data.SqlClient;

namespace ExamSystem.DAL;

internal sealed class ExamRepository : IExamRepository
{
    private readonly IDbConnectionFactory _connectionFactory;

    public ExamRepository(IDbConnectionFactory connectionFactory)
    {
        _connectionFactory = connectionFactory;
    }

    public async Task<ExamData?> GetExamQuestionsAsync(int examId)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Exam_GetQuestions";
            command.Parameters.Add("@Exam_ID", SqlDbType.Int).Value = examId;

            await using var reader = await command.ExecuteReaderAsync();

            if (!await reader.ReadAsync())
            {
                return null;
            }

            var exam = new ExamData
            {
                ExamId = GetInt(reader, "Exam_ID"),
                CourseId = GetInt(reader, "Course_ID"),
                CourseName = GetString(reader, "Course_Name") ?? string.Empty,
                TotalDegree = GetInt(reader, "Total_Degree"),
                Duration = GetInt(reader, "Duration")
            };

            var questionsById = new Dictionary<int, QuestionData>();

            if (await reader.NextResultAsync())
            {
                while (await reader.ReadAsync())
                {
                    var question = new QuestionData
                    {
                        QuestionId = GetInt(reader, "Question_ID"),
                        Order = GetInt(reader, "Question_Order"),
                        Text = GetString(reader, "Question_Text") ?? string.Empty,
                        Grade = GetInt(reader, "Grade"),
                        TypeName = GetString(reader, "Type_Name") ?? string.Empty
                    };

                    questionsById[question.QuestionId] = question;
                    exam.Questions.Add(question);
                }
            }

            if (await reader.NextResultAsync())
            {
                while (await reader.ReadAsync())
                {
                    var choice = new ChoiceData(
                        GetInt(reader, "Choice_ID"),
                        GetInt(reader, "Question_ID"),
                        GetString(reader, "Choice_Text") ?? string.Empty);

                    if (questionsById.TryGetValue(choice.QuestionId, out var owner))
                    {
                        owner.Choices.Add(choice);
                    }
                }
            }

            return exam;
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    public async Task<SubmissionData> SubmitAnswersAsync(
        string studentName,
        int examId,
        IReadOnlyCollection<AnswerData> answers)
    {
        var table = new DataTable();
        table.Columns.Add("Question_ID", typeof(int));
        table.Columns.Add("Selected_Choice_ID", typeof(int));

        foreach (var answer in answers)
        {
            var row = table.NewRow();
            row["Question_ID"] = answer.QuestionId;
            row["Selected_Choice_ID"] = answer.SelectedChoiceId.HasValue
                ? (object)answer.SelectedChoiceId.Value
                : DBNull.Value;
            table.Rows.Add(row);
        }

        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Exam_SubmitAnswers";
            command.Parameters.Add("@Student_Name", SqlDbType.NVarChar, 100).Value = studentName;
            command.Parameters.Add("@Exam_ID", SqlDbType.Int).Value = examId;

            var answersParameter = command.Parameters.Add("@Answers", SqlDbType.Structured);
            answersParameter.TypeName = "dbo.Answer_List";
            answersParameter.Value = table;

            await using var reader = await command.ExecuteReaderAsync();

            if (await reader.ReadAsync())
            {
                return new SubmissionData(
                    GetString(reader, "Student_Name") ?? studentName,
                    GetInt(reader, "Exam_ID"),
                    GetInt(reader, "Answered_Count"));
            }

            return new SubmissionData(studentName, examId, 0);
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    public async Task<ExamResultData?> CorrectExamAsync(string studentName, int examId)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Exam_Correct";
            command.Parameters.Add("@Student_Name", SqlDbType.NVarChar, 100).Value = studentName;
            command.Parameters.Add("@Exam_ID", SqlDbType.Int).Value = examId;

            await using var reader = await command.ExecuteReaderAsync();

            if (!await reader.ReadAsync())
            {
                return null;
            }

            var result = new ExamResultData
            {
                StudentName = GetString(reader, "Student_Name") ?? studentName,
                ExamId = GetInt(reader, "Exam_ID"),
                Score = GetInt(reader, "Score"),
                TotalDegree = GetInt(reader, "Total_Degree"),
                Percentage = reader.GetDecimal(reader.GetOrdinal("Percentage"))
            };

            if (await reader.NextResultAsync())
            {
                while (await reader.ReadAsync())
                {
                    result.Reviews.Add(new AnswerReviewData(
                        GetInt(reader, "Question_ID"),
                        GetString(reader, "Question_Text") ?? string.Empty,
                        GetString(reader, "Selected_Answer"),
                        GetString(reader, "Correct_Answer"),
                        // Works whether the procedure returns int (CASE ... 1/0) or bit.
                        Convert.ToInt32(reader["Is_Correct"]) == 1));
                }
            }

            return result;
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    public async Task<int> GenerateExamAsync(int courseId, int trueFalseCount, int mcqCount, int durationMinutes)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Exam_Generate";
            command.Parameters.Add("@Course_ID", SqlDbType.Int).Value = courseId;
            command.Parameters.Add("@TF_Count", SqlDbType.Int).Value = trueFalseCount;
            command.Parameters.Add("@MCQ_Count", SqlDbType.Int).Value = mcqCount;
            command.Parameters.Add("@Duration", SqlDbType.Int).Value = durationMinutes;

            var newExamId = command.Parameters.Add("@New_Exam_ID", SqlDbType.Int);
            newExamId.Direction = ParameterDirection.Output;

            await command.ExecuteNonQueryAsync();

            if (newExamId.Value is int id)
            {
                return id;
            }

            throw new InvalidOperationException("sp_Exam_Generate did not return a new exam id.");
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    public async Task<IReadOnlyList<InstructorCourseData>> GetInstructorCoursesAsync(int instructorId)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Instructor_GetCourses";
            command.Parameters.Add("@Instructor_ID", SqlDbType.Int).Value = instructorId;

            await using var reader = await command.ExecuteReaderAsync();

            var courses = new List<InstructorCourseData>();
            while (await reader.ReadAsync())
            {
                courses.Add(new InstructorCourseData(
                    GetInt(reader, "Course_ID"),
                    GetString(reader, "Course_Name") ?? string.Empty,
                    GetString(reader, "Department_Name") ?? string.Empty,
                    GetInt(reader, "Student_Count"),
                    GetInt(reader, "Exam_Count")));
            }

            return courses;
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    public async Task<IReadOnlyList<StudentExamData>> GetStudentExamsAsync(int studentId)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Student_GetExams";
            command.Parameters.Add("@Student_ID", SqlDbType.Int).Value = studentId;

            await using var reader = await command.ExecuteReaderAsync();

            var exams = new List<StudentExamData>();
            while (await reader.ReadAsync())
            {
                var scoreOrdinal = reader.GetOrdinal("Score");

                exams.Add(new StudentExamData(
                    GetInt(reader, "Exam_ID"),
                    GetInt(reader, "Course_ID"),
                    GetString(reader, "Course_Name") ?? string.Empty,
                    GetInt(reader, "Model_No"),
                    GetInt(reader, "Total_Degree"),
                    GetInt(reader, "Duration"),
                    Convert.ToInt32(reader["Taken"]) == 1,
                    reader.IsDBNull(scoreOrdinal) ? null : reader.GetInt32(scoreOrdinal)));
            }

            return exams;
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    public async Task<IReadOnlyList<StudentCourseData>> GetStudentCoursesAsync(int studentId)
    {
        try
        {
            await using var connection = _connectionFactory.CreateConnection();
            await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandType = CommandType.StoredProcedure;
            command.CommandText = "dbo.sp_Student_GetCourses";
            command.Parameters.Add("@Student_ID", SqlDbType.Int).Value = studentId;

            await using var reader = await command.ExecuteReaderAsync();

            var courses = new List<StudentCourseData>();
            while (await reader.ReadAsync())
            {
                courses.Add(new StudentCourseData(
                    GetInt(reader, "Course_ID"),
                    GetString(reader, "Course_Name") ?? string.Empty));
            }

            return courses;
        }
        catch (SqlException ex)
        {
            throw new DataAccessException(ex.Number, ex);
        }
    }

    private static int GetInt(SqlDataReader reader, string column) =>
        reader.GetInt32(reader.GetOrdinal(column));

    private static string? GetString(SqlDataReader reader, string column)
    {
        var ordinal = reader.GetOrdinal(column);
        return reader.IsDBNull(ordinal) ? null : reader.GetString(ordinal);
    }
}
