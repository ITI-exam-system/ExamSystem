# Online Examination System

![.NET 8](https://img.shields.io/badge/.NET-8.0-27665B?style=flat-square)
![ASP.NET Core MVC](https://img.shields.io/badge/ASP.NET%20Core-MVC-123B36?style=flat-square)
![SQL Server](https://img.shields.io/badge/SQL%20Server-2025-3E8E7E?style=flat-square)
![Architecture](https://img.shields.io/badge/Architecture-3--Tier-27665B?style=flat-square)

An end-to-end **Online Examination System** built with **SQL Server 2025** and **ASP.NET Core 8.0 MVC**. The platform streamlines course exam management for ITI by automating unique exam generation, providing a timed online testing experience, performing instant auto-correction against model answers, and generating analytical PDF reports.

---

## Table of Contents

- [Features](#features)
- [System at a Glance](#system-at-a-glance)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [User Workflows](#user-workflows)
- [Reports](#reports)
- [Tech Stack](#tech-stack)
- [Team](#team)

---

## Features

### Instructor
- **Email-based sign-in** with automatic role detection (`Instructor` / `Student`) via cookie authentication.
- View assigned courses with department name, enrolled student count, and existing exam count.
- **Generate balanced, unique exam models** (`3 True/False + 7 MCQ` or `4 True/False + 6 MCQ`) with a custom duration.
- Prevent duplicate question sets across existing models of the same course inside a SQL Server transaction.

### Student
- Select an enrolled course and enter the provided **Exam ID** to begin.
- **Live countdown timer** persisted in `localStorage` so page refreshes do not reset the clock.
- Interactive **progress bar**, **question navigator chips**, and an **unanswered-questions confirmation modal** before submitting.
- **Instant auto-grading** with score, percentage, Correct / Wrong / Not answered breakdown, and a full **Answer Review** table.
- Access previous exam results anytime from the **My exams** dashboard.

### Database & Reporting
- All data access runs strictly through **SQL Server stored procedures**.
- Bulk answer submission using a table-valued parameter (`dbo.Answer_List`).
- 6 analytical report stored procedures with exported PDF reports and a 14-page **Database Dictionary PDF**.

---

## System at a Glance

| Object | Count | Notes |
| --- | --- | --- |
| **Tables** | 17 | 54 columns total (`Arabic_CI_AI` collation) |
| **Primary Keys** | 17 | 5 composite primary keys |
| **Foreign Keys** | 23 | 4 composite foreign keys |
| **Unique Constraints** | 6 | 3 single-column, 3 composite |
| **Check Constraints** | 6 | Value rules across 5 tables |
| **Stored Procedures** | 81 | 68 CRUD &middot; 4 Exam Lifecycle &middot; 6 Reports &middot; 3 UI Integration |
| **Views** | 1 | `vw_Student_Grade` |
| **Table Types** | 1 | `dbo.Answer_List` |
| **PDF Reports** | 6 | Saved in `Docs/Reports_PDF/` |

### Database Subject Areas

| Area | Tables |
| --- | --- |
| **Organization & People** | `ITI`, `Branch`, `Department`, `Instructor`, `Student` |
| **Courses & Enrollment** | `Course`, `Topic`, `Instructor_Course`, `Student_Course` |
| **Question Bank** | `Question_Type`, `Question`, `Choice`, `Model_Answer` |
| **Exams & Results** | `Exam`, `Exam_Question`, `Student_Exam`, `Student_Answer` |

---

## Architecture

The web application follows a clean **3-tier architecture** where all database interactions are encapsulated in stored procedures:

```mermaid
flowchart TD
    UI["ExamSystem.UI (ASP.NET Core 8.0 MVC)<br/>Controllers · Razor Views · Cookie Auth · exam-timer.js"]
    BLL["ExamSystem.BLL (Business Logic)<br/>AccountService · ExamService · DTOs · Exceptions"]
    DAL["ExamSystem.DAL (Data Access)<br/>ADO.NET (Microsoft.Data.SqlClient) · Repositories · TVP"]
    DB[("SQL Server 2025<br/>ExaminationSystem · 17 Tables · 81 Stored Procedures")]

    UI -->|"DTOs & Service Interfaces"| BLL
    BLL -->|"Repository Interfaces"| DAL
    DAL -->|"Stored Procedures & dbo.Answer_List"| DB
```

- **`ExamSystem.UI`** — MVC controllers (`Account`, `Admin`, `Exam`, `Home`), Razor views, view models, mappers, cookie-based authentication/authorization, custom teal CSS theme, and client-side exam timer (`wwwroot/js/exam-timer.js`).
- **`ExamSystem.BLL`** — `AccountService`, `ExamService`, DTOs, domain exceptions, and dependency injection setup (`DependencyInjection.cs`).
- **`ExamSystem.DAL`** — `DbConnectionFactory`, `AccountRepository`, `ExamRepository`, and `DataAccessException` using `Microsoft.Data.SqlClient` (stored procedures only).

---

## Project Structure

```text
ExamSystem/
├── App/
│   ├── ExamSystem.sln               # Main solution (DAL, BLL, UI)
│   ├── ExamSystem.DAL/              # Data Access Layer (ADO.NET repositories)
│   ├── ExamSystem.BLL/              # Business Logic Layer (services, DTOs, DI)
│   └── ExamSystem.UI/               # ASP.NET Core 8.0 MVC web application
│       ├── Controllers/
│       ├── Mapping/
│       ├── Models/
│       ├── Views/
│       ├── wwwroot/css/site.css     # Custom teal theme
│       ├── wwwroot/js/exam-timer.js # Countdown timer & navigator logic
│       └── appsettings.json         # Database connection string ("ExamDb")
├── Database/
│   ├── Backup/
│   │   └── ExaminationSystem.bak    # Full SQL Server database backup
│   ├── SeedData/
│   │   └── SEED_DATA.sql            # Sample academic & question bank data
│   ├── SP_CRUD/                     # 68 CRUD SPs + 3 UI integration SPs
│   ├── SP_Exam/
│   │   └── EXAM_STORED_PROCEDURES.sql # Generate, GetQuestions, SubmitAnswers, Correct
│   ├── SP_Reports/                  # 6 analytical report stored procedures
│   └── Types_Views/
│       └── View_Student_Grade.sql   # vw_Student_Grade view
└── Docs/
    ├── Contract/
    │   └── ExamSystem_Names.txt     # Shared naming contract & ownership (M1–M4)
    ├── DB_Dictionary/
    │   └── ExaminationSystem_DB_Dictionary.pdf
    ├── DDL/
    │   └── ExaminationSystem_DDL.sql
    ├── ERD/
    │   └── Examination_System_ERD.drawio
    ├── Mapping/
    │   └── Examination_System_Mapping.drawio
    ├── Presentation/
    │   ├── ExamSystem_Presentation.html
    │   └── ExamSystem_Presentation.pptx
    └── Reports_PDF/                 # 6 exported analytical PDF reports
```

---

## Getting Started

### Prerequisites
- [.NET 8.0 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- **SQL Server 2025** (or compatible SQL Server instance) & **SSMS**
- Visual Studio 2022 (optional — you can also run via the `dotnet` CLI)

### 1. Set Up the Database

**Option A — Restore the Backup (Recommended)**
1. Open SQL Server Management Studio (SSMS).
2. Restore `Database/Backup/ExaminationSystem.bak` as a database named `ExaminationSystem`.

**Option B — Run SQL Scripts Manually**
1. Execute `Docs/DDL/ExaminationSystem_DDL.sql` to create the database and all 17 tables.
2. Run `Database/SeedData/SEED_DATA.sql` to populate sample data.
3. Run all scripts inside:
   - `Database/Types_Views/`
   - `Database/SP_CRUD/`
   - `Database/SP_Exam/`
   - `Database/SP_Reports/`

### 2. Configure the Connection String

Update `App/ExamSystem.UI/appsettings.json` if your SQL Server instance name or authentication method differs from the default:

```json
{
  "ConnectionStrings": {
    "ExamDb": "Server=.;Database=ExaminationSystem;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

### 3. Run the Web Application

**Using the .NET CLI:**
```bash
dotnet run --project App/ExamSystem.UI
```

**Using Visual Studio:**
Open `App/ExamSystem.sln`, set `ExamSystem.UI` as the startup project, and run with the `http` profile.

The app starts at: **`http://localhost:5250`**

> **Tip:** Sign in using any `Email` registered in the `dbo.Instructor` or `dbo.Student` table — the application detects the user role automatically via `dbo.sp_Account_GetByEmail`.

---

## User Workflows

### Instructor Flow
1. Sign in with an instructor email address.
2. Choose one of the assigned courses on **Generate exam**.
3. Pick the question mix (`3 True/False + 7 MCQ` or `4 True/False + 6 MCQ`) and duration in minutes.
4. Click **Generate exam** to create a unique exam model and receive its **Exam number**.

### Student Flow
1. Sign in with a student email address.
2. On **My exams**, select an enrolled course and enter the assigned **Exam ID**.
3. Answer questions with the live countdown timer, progress tracker, and question navigator chips.
4. Click **Submit exam** (if questions are unanswered, a confirmation modal lets you go back or submit anyway).
5. Review your score, percentage, breakdown, and answer-by-answer **Answer review** immediately.

---

## Reports

| Stored Procedure | Description | PDF Export |
| --- | --- | --- |
| `sp_Report_StudentsByDept` | Student details filtered by department | `student dept report.pdf` |
| `sp_Report_StudentGrades` | A student's grade (%) across courses | `studentgrade report.pdf` |
| `sp_Report_InstructorCourses` | Courses taught by an instructor + student count | `instructor course report.pdf` |
| `sp_Report_CourseTopics` | Topics belonging to a course | `course report.pdf` |
| `sp_Report_ExamQuestions` | Questions (and choices) inside an exam model | `exam_questions_report.pdf` |
| `sp_Report_StudentExamAnswers` | Student answers compared with model answers | `student_answers_report.pdf` |

---

## Tech Stack

- **Database:** SQL Server 2025, T-SQL, SSMS, `Arabic_CI_AI` collation
- **Data Access:** ADO.NET, `Microsoft.Data.SqlClient` 5.2.2
- **Backend:** .NET 8.0, ASP.NET Core MVC, C# (Nullable enabled), Cookie Authentication & Role Claims, `Microsoft.Extensions.DependencyInjection.Abstractions` 8.0.2
- **Frontend:** Razor Views (`.cshtml`), HTML5, CSS3 (custom teal theme), Vanilla JavaScript (`localStorage` timer)
- **Design, Docs & Reports:** draw.io (ERD & Mapping), SSRS (Reporting Services), ReportLab / pypdf, Git & GitHub, Visual Studio

---

## Team

| Member | Module | Core Responsibilities |
| --- | --- | --- |
| **Mahmoud Khaled** | `M1` | ERD, Schema Mapping, DDL, DB Backup, Organization CRUD SPs (`ITI`, `Branch`, `Department`, `Instructor`), `vw_Student_Grade`, Database Dictionary PDF |
| **Salwa Abdelfattah** | `M2` | Question Bank CRUD SPs (`Question`, `Choice`, `Model_Answer`), Exam Lifecycle SPs, `dbo.Answer_List` TVP, `SEED_DATA.sql` |
| **Basmala Nabil** | `M3` | Academic CRUD SPs (`Student`, `Course`, `Topic`, `Instructor_Course`, `Student_Course`), 6 Report SPs & PDF exports |
| **Wafaa Mohamed** | `M4` | Naming Contract, Exam Schema CRUD SPs, UI Integration SPs, 3-Tier ASP.NET Core Web App (`DAL` / `BLL` / `UI`), Auth & UI Theme |
