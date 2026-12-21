using ExamSystem.DAL.Models;

namespace ExamSystem.DAL;

internal interface IExamRepository
{
    Task<ExamData?> GetExamQuestionsAsync(int examId);

    Task<SubmissionData> SubmitAnswersAsync(string studentName, int examId, IReadOnlyCollection<AnswerData> answers);

    Task<ExamResultData?> CorrectExamAsync(string studentName, int examId);

    Task<int> GenerateExamAsync(int courseId, int trueFalseCount, int mcqCount, int durationMinutes);

    Task<IReadOnlyList<InstructorCourseData>> GetInstructorCoursesAsync(int instructorId);

    Task<IReadOnlyList<StudentExamData>> GetStudentExamsAsync(int studentId);

    Task<IReadOnlyList<StudentCourseData>> GetStudentCoursesAsync(int studentId);

}
