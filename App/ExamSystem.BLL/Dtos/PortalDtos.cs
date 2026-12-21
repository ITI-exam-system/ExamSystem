namespace ExamSystem.BLL.Dtos;

public enum UserRole
{
    Student,
    Instructor
}

public sealed record AccountDto(UserRole Role, int UserId, string Name, string Email);

public sealed record InstructorCourseDto(
    int CourseId,
    string CourseName,
    string DepartmentName,
    int StudentCount,
    int ExamCount);

public sealed record StudentExamDto(
    int ExamId,
    int CourseId,
    string CourseName,
    int ModelNo,
    int TotalDegree,
    int DurationMinutes,
    bool Taken,
    int? Score);
