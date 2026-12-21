using ExamSystem.BLL.Dtos;

namespace ExamSystem.BLL;

public interface IExamService
{
    /// <summary>Loads an exam with its questions and choices.</summary>
    /// <exception cref="Exceptions.ExamNotFoundException"/>
    Task<ExamDto> GetExamQuestionsAsync(int examId);

    /// <summary>Stores the answers of a student. Unanswered questions have a null SelectedChoiceId.</summary>
    Task<SubmissionResultDto> SubmitAnswersAsync(string studentName, int examId, IEnumerable<AnswerInputDto> answers);

    /// <summary>Corrects a submitted exam and returns the score with a per-question review.</summary>
    Task<ExamResultDto> CorrectExamAsync(string studentName, int examId);

    /// <summary>
    /// Generates a new random exam for a course taught by this instructor and returns it.
    /// </summary>
    /// <exception cref="Exceptions.CourseNotAssignedException">The instructor does not teach this course.</exception>
    Task<ExamDto> GenerateExamAsync(int instructorId, int courseId, int trueFalseCount, int mcqCount, int durationMinutes);

    /// <summary>The courses an instructor teaches (the ones he can generate exams for).</summary>
    Task<IReadOnlyList<InstructorCourseDto>> GetInstructorCoursesAsync(int instructorId);

    /// <summary>The exams of the courses a student is enrolled in, with taken / not taken and the score.</summary>
    Task<IReadOnlyList<StudentExamDto>> GetStudentExamsAsync(int studentId);

    Task<IReadOnlyList<StudentCourseDto>> GetStudentCoursesAsync(int studentId);

}
