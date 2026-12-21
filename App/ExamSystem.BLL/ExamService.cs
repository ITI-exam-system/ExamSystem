using ExamSystem.BLL.Dtos;
using ExamSystem.BLL.Exceptions;
using ExamSystem.DAL;
using ExamSystem.DAL.Models;

namespace ExamSystem.BLL;

internal sealed class ExamService : IExamService
{
    private const int MaxStudentNameLength = 100;

    private readonly IExamRepository _repository;

    public ExamService(IExamRepository repository)
    {
        _repository = repository;
    }

    public async Task<ExamDto> GetExamQuestionsAsync(int examId)
    {
        ValidateExamId(examId);

        try
        {
            var exam = await _repository.GetExamQuestionsAsync(examId);
            if (exam is null)
            {
                throw new ExamNotFoundException(examId);
            }

            return Map(exam);
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, examId);
        }
    }

    public async Task<SubmissionResultDto> SubmitAnswersAsync(
        string studentName,
        int examId,
        IEnumerable<AnswerInputDto> answers)
    {
        var name = NormalizeStudentName(studentName);
        ValidateExamId(examId);

        if (answers is null)
        {
            throw new ExamValidationException("Answers are required.");
        }

        var answerList = new List<AnswerData>();
        var seenQuestions = new HashSet<int>();

        foreach (var answer in answers)
        {
            if (!seenQuestions.Add(answer.QuestionId))
            {
                throw new ExamValidationException("The same question was answered more than once.");
            }

            answerList.Add(new AnswerData(answer.QuestionId, answer.SelectedChoiceId));
        }

        try
        {
            var result = await _repository.SubmitAnswersAsync(name, examId, answerList);
            return new SubmissionResultDto(result.StudentName, result.ExamId, result.AnsweredCount);
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, examId);
        }
    }

    public async Task<ExamResultDto> CorrectExamAsync(string studentName, int examId)
    {
        var name = NormalizeStudentName(studentName);
        ValidateExamId(examId);

        try
        {
            var result = await _repository.CorrectExamAsync(name, examId);
            if (result is null)
            {
                throw new SubmissionNotFoundException();
            }

            var reviews = result.Reviews
                .Select(r => new ReviewItemDto(r.QuestionId, r.QuestionText, r.SelectedAnswer, r.CorrectAnswer, r.IsCorrect))
                .ToList();

            return new ExamResultDto(
                result.StudentName,
                result.ExamId,
                result.Score,
                result.TotalDegree,
                result.Percentage,
                reviews);
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, examId);
        }
    }

    public async Task<ExamDto> GenerateExamAsync(
        int instructorId,
        int courseId,
        int trueFalseCount,
        int mcqCount,
        int durationMinutes)
    {
        if (instructorId <= 0)
        {
            throw new ExamValidationException("Instructor number must be greater than zero.");
        }

        if (courseId <= 0)
        {
            throw new ExamValidationException("Course number must be greater than zero.");
        }

        int newExamId;
        try
        {
            // An instructor may only generate exams for the courses he teaches.
            var courses = await _repository.GetInstructorCoursesAsync(instructorId);
            if (!courses.Any(c => c.CourseId == courseId))
            {
                throw new CourseNotAssignedException();
            }

            newExamId = await _repository.GenerateExamAsync(courseId, trueFalseCount, mcqCount, durationMinutes);
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, 0);
        }

        return await GetExamQuestionsAsync(newExamId);
    }

    public async Task<IReadOnlyList<InstructorCourseDto>> GetInstructorCoursesAsync(int instructorId)
    {
        if (instructorId <= 0)
        {
            throw new ExamValidationException("Instructor number must be greater than zero.");
        }

        try
        {
            var courses = await _repository.GetInstructorCoursesAsync(instructorId);
            return courses
                .Select(c => new InstructorCourseDto(c.CourseId, c.CourseName, c.DepartmentName, c.StudentCount, c.ExamCount))
                .ToList();
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, 0);
        }
    }

    public async Task<IReadOnlyList<StudentExamDto>> GetStudentExamsAsync(int studentId)
    {
        if (studentId <= 0)
        {
            throw new ExamValidationException("Student number must be greater than zero.");
        }

        try
        {
            var exams = await _repository.GetStudentExamsAsync(studentId);
            return exams
                .Select(e => new StudentExamDto(
                    e.ExamId, e.CourseId, e.CourseName, e.ModelNo, e.TotalDegree, e.Duration, e.Taken, e.Score))
                .ToList();
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, 0);
        }
    }

    public async Task<IReadOnlyList<StudentCourseDto>> GetStudentCoursesAsync(int studentId)
    {
        if (studentId <= 0)
        {
            throw new ExamValidationException("Student number must be greater than zero.");
        }

        try
        {
            var courses = await _repository.GetStudentCoursesAsync(studentId);
            return courses
                .Select(c => new StudentCourseDto(c.CourseId, c.CourseName))
                .ToList();
        }
        catch (DataAccessException ex)
        {
            throw Translate(ex, 0);
        }
    }

    private static ExamServiceException Translate(DataAccessException ex, int examId) => ex.ErrorNumber switch
    {
        50030 => new CourseNotFoundException(),
        50031 or 50032 => new InvalidExamCompositionException(),
        50033 or 50034 or 50035 => new NotEnoughQuestionsException(),
        50040 or 50050 => new StudentNotFoundException(),
        50041 or 50060 => new ExamNotFoundException(examId),
        50042 => new StudentNotEnrolledException(),
        50043 => new ExamAlreadySubmittedException(),
        50044 or 50045 => new InvalidAnswerException(),
        50051 => new SubmissionNotFoundException(),
        50052 => new ExamNotCorrectableException(),
        _ => new ExamServiceException("A database error occurred.", ex)
    };

    private static string NormalizeStudentName(string? studentName)
    {
        var name = studentName?.Trim();

        if (string.IsNullOrEmpty(name))
        {
            throw new ExamValidationException("Student name is required.");
        }

        if (name.Length > MaxStudentNameLength)
        {
            throw new ExamValidationException($"Student name must not exceed {MaxStudentNameLength} characters.");
        }

        return name;
    }

    private static void ValidateExamId(int examId)
    {
        if (examId <= 0)
        {
            throw new ExamValidationException("Exam number must be greater than zero.");
        }
    }

    private static ExamDto Map(ExamData exam)
    {
        var questions = exam.Questions
            .OrderBy(q => q.Order)
            .Select(q => new QuestionDto(
                q.QuestionId,
                q.Order,
                q.Text,
                q.Grade,
                q.TypeName,
                q.Choices.Select(c => new ChoiceDto(c.ChoiceId, c.Text)).ToList()))
            .ToList();

        return new ExamDto(exam.ExamId, exam.CourseId, exam.CourseName, exam.TotalDegree, exam.Duration, questions);
    }
}
