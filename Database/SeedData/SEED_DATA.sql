--SEED DATA
--Clear all the tables and reset the identities
delete from dbo.Student_Answer;
delete from dbo.Student_Exam;
delete from dbo.Exam_Question;
delete from dbo.Exam;
delete from dbo.Model_Answer;
delete from dbo.Choice;
delete from dbo.Question;
delete from dbo.Question_Type;
delete from dbo.Student_Course;
delete from dbo.Instructor_Course;
delete from dbo.Topic;
delete from dbo.Course;
delete from dbo.Student;
delete from dbo.Instructor;
delete from dbo.Department;
delete from dbo.Branch;
delete from dbo.ITI;

dbcc checkident ('dbo.ITI', reseed, 0);
dbcc checkident ('dbo.Branch', reseed, 0);
dbcc checkident ('dbo.Department', reseed, 0);
dbcc checkident ('dbo.Instructor', reseed, 0);
dbcc checkident ('dbo.Student', reseed, 0);
dbcc checkident ('dbo.Course', reseed, 0);
dbcc checkident ('dbo.Topic', reseed, 0);
dbcc checkident ('dbo.Choice', reseed, 0);
dbcc checkident ('dbo.Exam', reseed, 0);
go

-------------------------------------------------------------
insert into dbo.ITI (ITI_Name) values
    (N'Information Technology Institute'),
    (N'ITI Digital Academy'),
    (N'ITI Smart Campus'),
    (N'ITI Regional Center'),
    (N'ITI Cairo Center'),
    (N'ITI Delta Center'),
    (N'ITI Canal Center'),
    (N'ITI Upper Egypt Center'),
    (N'ITI Nile Delta Hub'),
    (N'ITI Mansoura Hub');

insert into dbo.Branch (Branch_Name, Location, ITI_ID) values
    (N'Smart Village', N'Giza', 1),
    (N'Alexandria', N'Alexandria', 2),
    (N'Assiut', N'Assiut', 3),
    (N'Mansoura', N'Mansoura', 4),
    (N'Nasr City', N'Cairo', 5),
    (N'Tanta', N'Tanta', 6),
    (N'Zagazig', N'Zagazig', 7),
    (N'Minya', N'Minya', 8),
    (N'Sohag', N'Sohag', 9),
    (N'Port Said', N'Port Said', 10);

insert into dbo.Department (Department_Name, Branch_ID) values
    (N'Software Development', 1),
    (N'Data Science', 2),
    (N'Cyber Security', 3),
    (N'Open Source', 4),
    (N'Cloud Computing', 5),
    (N'.NET Enterprise Development', 6),
    (N'Embedded Systems', 7),
    (N'Mobile Development', 8),
    (N'Network Engineering', 9),
    (N'DevOps Engineering', 10);

insert into dbo.Instructor (Instructor_Name, Email, Department_ID) values
    (N'Ahmed Hassan', N'ahmed.hassan@iti.gov.eg', 1),
    (N'Sara Mahmoud', N'sara.mahmoud@iti.gov.eg', 2),
    (N'Khaled Ibrahim', N'khaled.ibrahim@iti.gov.eg', 3),
    (N'Nour Samir', N'nour.samir@iti.gov.eg', 4),
    (N'Mohamed Fawzy', N'mohamed.fawzy@iti.gov.eg', 5),
    (N'Dina Adel', N'dina.adel@iti.gov.eg', 6),
    (N'Hossam Mostafa', N'hossam.mostafa@iti.gov.eg', 7),
    (N'Yasmin Ezzat', N'yasmin.ezzat@iti.gov.eg', 8),
    (N'Amr Saeed', N'amr.saeed@iti.gov.eg', 9),
    (N'Heba Kamal', N'heba.kamal@iti.gov.eg', 10);

insert into dbo.Student (Student_Name, Email, Department_ID) values
    (N'Mona Ali', N'mona.ali@mail.com', 1),
    (N'Omar Khaled', N'omar.khaled@mail.com', 1),
    (N'Youssef Adel', N'youssef.adel@mail.com', 2),
    (N'Hana Tarek', N'hana.tarek@mail.com', 2),
    (N'Karim Nabil', N'karim.nabil@mail.com', 3),
    (N'Nour El Din', N'nour.eldin@mail.com', 3),
    (N'Laila Mostafa', N'laila.mostafa@mail.com', 4),
    (N'Tamer Fathy', N'tamer.fathy@mail.com', 4),
    (N'Rana Sherif', N'rana.sherif@mail.com', 1),
    (N'Mariam Gamal', N'mariam.gamal@mail.com', 6);

insert into dbo.Course (Course_Name, Department_ID) values
    (N'Data Structures and Algorithms', 1),
    (N'Database Systems with SQL Server and EF Core', 6),
    (N'Problem Solving with C#', 1),
    (N'Computer Networks for Backend', 9);

insert into dbo.Topic (Topic_Name, Course_ID) values
    (N'Arrays and Lists', 1),
    (N'Trees and Graphs', 1),
    (N'Joins and Indexes', 2),
    (N'Normalization', 2),
    (N'Transactions and Isolation Levels', 2),
    (N'LINQ', 3),
    (N'Strings and Memory', 3),
    (N'HTTP Protocol', 4),
    (N'TCP and UDP', 4),
    (N'Middleware and HTTPS', 4);

insert into dbo.Instructor_Course (Instructor_ID, Course_ID) values
    (1, 1), (2, 1), (3, 2), (4, 2), (5, 3),
    (6, 3), (7, 4), (8, 4), (9, 1), (10, 2);

insert into dbo.Student_Course (Student_ID, Course_ID) values
    (1, 1), (2, 1), (3, 2), (4, 2), (5, 3),
    (6, 3), (7, 4), (8, 4), (9, 1), (10, 2);
go

/* ---------------------------------------------------------------------
   2.3 Question bank: 50 questions, .NET backend enterprise topics
       Course 1 DS: 5 TF + 8 MCQ      Course 2 DB: 5 TF + 8 MCQ
       Course 3 PS: 4 TF + 8 MCQ      Course 4 Net: 4 TF + 8 MCQ
       Grade: True/False = 1, MCQ = 2
   --------------------------------------------------------------------- */
insert into dbo.Question_Type (Type_ID, Type_Name) values
    (1, N'True/False'),
    (2, N'MCQ');

set identity_insert dbo.Question on;

insert into dbo.Question (Question_ID, Question_Text, Grade, Type_ID, Course_ID) values
    (1, N'A binary search requires the input array to be sorted.', 1, 1, 1),
    (2, N'A stack follows the first in first out principle.', 1, 1, 1),
    (3, N'Each node in a singly linked list holds a reference to the next node.', 1, 1, 1),
    (4, N'Inserting at the front of an array based list takes constant time on average.', 1, 1, 1),
    (5, N'Many collisions can degrade hash table lookups to linear time in the worst case.', 1, 1, 1),
    (6, N'Which data structure is best suited for implementing breadth first search?', 2, 2, 1),
    (7, N'What is the average time complexity of searching in a balanced binary search tree?', 2, 2, 1),
    (8, N'Which sorting algorithm guarantees O(n log n) time in the worst case?', 2, 2, 1),
    (9, N'Which generic collection in .NET provides last in first out behavior?', 2, 2, 1),
    (10, N'Which .NET collection offers average constant time key lookup?', 2, 2, 1),
    (11, N'Which binary tree traversal returns the keys of a binary search tree in ascending order?', 2, 2, 1),
    (12, N'What structure does List<T> use internally to store its elements?', 2, 2, 1),
    (13, N'Which algorithm finds shortest paths from one source in a weighted graph with non-negative edges?', 2, 2, 1),
    (14, N'A clustered index determines the physical order of rows in a table.', 1, 1, 2),
    (15, N'A foreign key can reference any column in another table even if it is not unique.', 1, 1, 2),
    (16, N'The EF Core DbContext tracks changes to the entities it loads.', 1, 1, 2),
    (17, N'A LEFT JOIN returns only rows that have matches in both tables.', 1, 1, 2),
    (18, N'Using NOLOCK hints in SQL Server guarantees consistent reads.', 1, 1, 2),
    (19, N'Which keyword removes duplicate rows from a select result?', 2, 2, 2),
    (20, N'Which EF Core method marks a new entity to be inserted on SaveChanges?', 2, 2, 2),
    (21, N'Which normal form removes transitive dependencies?', 2, 2, 2),
    (22, N'Which SQL Server isolation level prevents dirty reads but allows non repeatable reads?', 2, 2, 2),
    (23, N'Which SQL Server object returns a value that can be used inside a query expression?', 2, 2, 2),
    (24, N'Which EF Core method loads related entities as part of the main query?', 2, 2, 2),
    (25, N'What does the N prefix before a string literal denote in T-SQL?', 2, 2, 2),
    (26, N'Which statement removes all rows from a table, keeps its structure, and is minimally logged?', 2, 2, 2),
    (27, N'A string in C# is a reference type that is immutable.', 1, 1, 3),
    (28, N'A value type variable can be assigned null without declaring it as nullable.', 1, 1, 3),
    (29, N'LINQ query expressions run as soon as they are declared.', 1, 1, 3),
    (30, N'Marking a method as async alone makes it run on a background thread.', 1, 1, 3),
    (31, N'Which keyword lets a method produce a lazy sequence one value at a time?', 2, 2, 3),
    (32, N'What does a using statement guarantee for an IDisposable object?', 2, 2, 3),
    (33, N'Which LINQ method returns the first matching element or a default value when none match?', 2, 2, 3),
    (34, N'Which keyword lets a method accept a variable number of arguments?', 2, 2, 3),
    (35, N'Which approach is most efficient for building a string from many pieces in a loop?', 2, 2, 3),
    (36, N'Which exception is thrown when accessing an array index outside its bounds?', 2, 2, 3),
    (37, N'Which interface must a type implement to be used directly in a foreach loop?', 2, 2, 3),
    (38, N'What is the default access modifier for a top level class in C#?', 2, 2, 3),
    (39, N'HTTP is a stateless protocol.', 1, 1, 4),
    (40, N'TCP guarantees ordered and reliable delivery of data.', 1, 1, 4),
    (41, N'UDP establishes a connection using a three way handshake.', 1, 1, 4),
    (42, N'HTTPS uses TLS to encrypt traffic between client and server.', 1, 1, 4),
    (43, N'Which HTTP status code indicates that a resource was created successfully?', 2, 2, 4),
    (44, N'Which HTTP method is generally used to retrieve a resource without side effects?', 2, 2, 4),
    (45, N'Which OSI layer is responsible for routing packets between networks?', 2, 2, 4),
    (46, N'Which port is the default for HTTPS?', 2, 2, 4),
    (47, N'What is the primary role of DNS?', 2, 2, 4),
    (48, N'Which ASP.NET Core middleware redirects HTTP requests to HTTPS?', 2, 2, 4),
    (49, N'Which status code means the client is not authenticated?', 2, 2, 4),
    (50, N'Which request header commonly carries a bearer token to a backend API?', 2, 2, 4);

set identity_insert dbo.Question off;
go

/* ---------------------------------------------------------------------
   2.4 Choices and model answers
       Each row: question, choice text, 1 = correct / 0 = wrong.
       Model_Answer is filled from the row flagged 1.
   --------------------------------------------------------------------- */
declare @Choice_Seed table
(
    Question_ID int          not null,
    Choice_Text nvarchar(300) not null,
    Is_Correct  bit          not null
);

insert into @Choice_Seed (Question_ID, Choice_Text, Is_Correct) values
    (1, N'True', 1), (1, N'False', 0),
    (2, N'True', 0), (2, N'False', 1),
    (3, N'True', 1), (3, N'False', 0),
    (4, N'True', 0), (4, N'False', 1),
    (5, N'True', 1), (5, N'False', 0),
    (6, N'Stack', 0), (6, N'Queue', 1), (6, N'Heap', 0), (6, N'Binary tree', 0),
    (7, N'O(1)', 0), (7, N'O(log n)', 1), (7, N'O(n)', 0), (7, N'O(n log n)', 0),
    (8, N'Quick Sort', 0), (8, N'Merge Sort', 1), (8, N'Insertion Sort', 0), (8, N'Bubble Sort', 0),
    (9, N'Queue<T>', 0), (9, N'Stack<T>', 1), (9, N'HashSet<T>', 0), (9, N'SortedList<TKey,TValue>', 0),
    (10, N'List<T>', 0), (10, N'Dictionary<TKey,TValue>', 1), (10, N'SortedDictionary<TKey,TValue>', 0), (10, N'Queue<T>', 0),
    (11, N'Preorder', 0), (11, N'Postorder', 0), (11, N'Inorder', 1), (11, N'Level order', 0),
    (12, N'Linked list nodes', 0), (12, N'Contiguous array', 1), (12, N'Hash buckets', 0), (12, N'Binary tree', 0),
    (13, N'Dijkstra', 1), (13, N'Kruskal', 0), (13, N'Topological sort', 0), (13, N'Depth first search', 0),
    (14, N'True', 1), (14, N'False', 0),
    (15, N'True', 0), (15, N'False', 1),
    (16, N'True', 1), (16, N'False', 0),
    (17, N'True', 0), (17, N'False', 1),
    (18, N'True', 0), (18, N'False', 1),
    (19, N'UNIQUE', 0), (19, N'DISTINCT', 1), (19, N'GROUP', 0), (19, N'TOP', 0),
    (20, N'Add', 1), (20, N'Attach', 0), (20, N'Load', 0), (20, N'Include', 0),
    (21, N'1NF', 0), (21, N'2NF', 0), (21, N'3NF', 1), (21, N'BCNF', 0),
    (22, N'Read Uncommitted', 0), (22, N'Read Committed', 1), (22, N'Repeatable Read', 0), (22, N'Serializable', 0),
    (23, N'Stored procedure', 0), (23, N'User defined function', 1), (23, N'Trigger', 0), (23, N'View', 0),
    (24, N'Include', 1), (24, N'Attach', 0), (24, N'Entry', 0), (24, N'Detach', 0),
    (25, N'Numeric literal', 0), (25, N'Unicode string literal', 1), (25, N'Nullable column', 0), (25, N'Named parameter', 0),
    (26, N'DELETE', 0), (26, N'TRUNCATE TABLE', 1), (26, N'DROP TABLE', 0), (26, N'REMOVE', 0),
    (27, N'True', 1), (27, N'False', 0),
    (28, N'True', 0), (28, N'False', 1),
    (29, N'True', 0), (29, N'False', 1),
    (30, N'True', 0), (30, N'False', 1),
    (31, N'yield return', 1), (31, N'emit', 0), (31, N'defer', 0), (31, N'stream', 0),
    (32, N'Thread safety', 0), (32, N'Automatic Dispose call', 1), (32, N'Immediate garbage collection', 0), (32, N'Asynchronous execution', 0),
    (33, N'First', 0), (33, N'FirstOrDefault', 1), (33, N'Single', 0), (33, N'Where', 0),
    (34, N'params', 1), (34, N'ref', 0), (34, N'out', 0), (34, N'dynamic', 0),
    (35, N'Repeated plus operator concatenation', 0), (35, N'StringBuilder', 1), (35, N'string.Format on each piece', 0), (35, N'Regex replace', 0),
    (36, N'NullReferenceException', 0), (36, N'IndexOutOfRangeException', 1), (36, N'ArgumentNullException', 0), (36, N'InvalidCastException', 0),
    (37, N'IEnumerable', 1), (37, N'IDisposable', 0), (37, N'ICloneable', 0), (37, N'IComparable', 0),
    (38, N'public', 0), (38, N'private', 0), (38, N'internal', 1), (38, N'protected', 0),
    (39, N'True', 1), (39, N'False', 0),
    (40, N'True', 1), (40, N'False', 0),
    (41, N'True', 0), (41, N'False', 1),
    (42, N'True', 1), (42, N'False', 0),
    (43, N'200 OK', 0), (43, N'201 Created', 1), (43, N'204 No Content', 0), (43, N'301 Moved Permanently', 0),
    (44, N'GET', 1), (44, N'POST', 0), (44, N'PUT', 0), (44, N'DELETE', 0),
    (45, N'Transport', 0), (45, N'Network', 1), (45, N'Session', 0), (45, N'Data Link', 0),
    (46, N'80', 0), (46, N'443', 1), (46, N'21', 0), (46, N'25', 0),
    (47, N'Encrypting traffic', 0), (47, N'Resolving domain names to IP addresses', 1), (47, N'Assigning IP addresses', 0), (47, N'Routing packets', 0),
    (48, N'UseHttpsRedirection', 1), (48, N'UseStaticFiles', 0), (48, N'UseRouting', 0), (48, N'UseCors', 0),
    (49, N'401 Unauthorized', 1), (49, N'403 Forbidden', 0), (49, N'404 Not Found', 0), (49, N'500 Internal Server Error', 0),
    (50, N'Content-Type', 0), (50, N'Authorization', 1), (50, N'Accept-Language', 0), (50, N'Cache-Control', 0);

insert into dbo.Choice (Choice_Text, Question_ID)
select Choice_Text, Question_ID
from @Choice_Seed
order by Question_ID;

insert into dbo.Model_Answer (Question_ID, Correct_Choice_ID)
select s.Question_ID, c.Choice_ID
from @Choice_Seed s
join dbo.Choice c on c.Question_ID = s.Question_ID and c.Choice_Text = s.Choice_Text
where s.Is_Correct = 1;
go

/* ---------------------------------------------------------------------
   2.5 Exams (10 rows) generated through the procedure
       DS: 3 models   DB: 3 models   PS: 2 models   Network: 2 models
   --------------------------------------------------------------------- */
go
exec dbo.sp_Exam_Generate @Course_ID = 1, @TF_Count = 3, @MCQ_Count = 7, @Duration = 60;
exec dbo.sp_Exam_Generate @Course_ID = 1, @TF_Count = 4, @MCQ_Count = 6, @Duration = 60;
exec dbo.sp_Exam_Generate @Course_ID = 1, @TF_Count = 3, @MCQ_Count = 7, @Duration = 60;
exec dbo.sp_Exam_Generate @Course_ID = 2, @TF_Count = 4, @MCQ_Count = 6, @Duration = 45;
exec dbo.sp_Exam_Generate @Course_ID = 2, @TF_Count = 3, @MCQ_Count = 7, @Duration = 45;
exec dbo.sp_Exam_Generate @Course_ID = 2, @TF_Count = 4, @MCQ_Count = 6, @Duration = 45;
exec dbo.sp_Exam_Generate @Course_ID = 3, @TF_Count = 3, @MCQ_Count = 7, @Duration = 60;
exec dbo.sp_Exam_Generate @Course_ID = 3, @TF_Count = 4, @MCQ_Count = 6, @Duration = 60;
exec dbo.sp_Exam_Generate @Course_ID = 4, @TF_Count = 3, @MCQ_Count = 7, @Duration = 60;
exec dbo.sp_Exam_Generate @Course_ID = 4, @TF_Count = 4, @MCQ_Count = 6, @Duration = 60;
go

/* ---------------------------------------------------------------------
   2.6 Student attempts (10 rows), answers, and correction
       Answers pattern: odd positions correct, even positions wrong,
       position 10 left unanswered. Scores are set by sp_Exam_Correct.
   --------------------------------------------------------------------- */
insert into dbo.Student_Exam (Student_ID, Exam_ID) values
    (1, 1), (2, 2), (9, 3), (3, 4), (4, 5),
    (10, 6), (5, 7), (6, 8), (7, 9), (8, 10);

insert into dbo.Student_Answer (Student_ID, Exam_ID, Question_ID, Selected_Choice_ID)
select se.Student_ID,
       se.Exam_ID,
       eq.Question_ID,
       case
           when eq.Question_Order = 10 then null
           when eq.Question_Order % 2 = 1 then ma.Correct_Choice_ID
           else (select top (1) c.Choice_ID
                 from dbo.Choice c
                 where c.Question_ID = eq.Question_ID
                   and c.Choice_ID <> ma.Correct_Choice_ID
                 order by c.Choice_ID)
       end
from dbo.Student_Exam se
join dbo.Exam_Question eq on eq.Exam_ID = se.Exam_ID
join dbo.Model_Answer ma on ma.Question_ID = eq.Question_ID;
go

exec dbo.sp_Exam_Correct @Student_Name = N'Mona Ali', @Exam_ID = 1;
exec dbo.sp_Exam_Correct @Student_Name = N'Omar Khaled', @Exam_ID = 2;
exec dbo.sp_Exam_Correct @Student_Name = N'Rana Sherif', @Exam_ID = 3;
exec dbo.sp_Exam_Correct @Student_Name = N'Youssef Adel', @Exam_ID = 4;
exec dbo.sp_Exam_Correct @Student_Name = N'Hana Tarek', @Exam_ID = 5;
exec dbo.sp_Exam_Correct @Student_Name = N'Mariam Gamal', @Exam_ID = 6;
exec dbo.sp_Exam_Correct @Student_Name = N'Karim Nabil', @Exam_ID = 7;
exec dbo.sp_Exam_Correct @Student_Name = N'Nour El Din', @Exam_ID = 8;
exec dbo.sp_Exam_Correct @Student_Name = N'Laila Mostafa', @Exam_ID = 9;
exec dbo.sp_Exam_Correct @Student_Name = N'Tamer Fathy', @Exam_ID = 10;
go

select 'ITI' as table_name, COUNT(*) as total from dbo.ITI
union all select 'Branch', COUNT(*) from dbo.Branch
union all select 'Department', COUNT(*) from dbo.Department
union all select 'Instructor', COUNT(*) from dbo.Instructor
union all select 'Student', COUNT(*) from dbo.Student
union all select 'Course', COUNT(*) from dbo.Course
union all select 'Topic', COUNT(*) from dbo.Topic
union all select 'Instructor_Course', COUNT(*) from dbo.Instructor_Course
union all select 'Student_Course', COUNT(*) from dbo.Student_Course
union all select 'Question_Type', COUNT(*) from dbo.Question_Type
union all select 'Question', COUNT(*) from dbo.Question
union all select 'Choice', COUNT(*) from dbo.Choice
union all select 'Model_Answer', COUNT(*) from dbo.Model_Answer
union all select 'Exam', COUNT(*) from dbo.Exam
union all select 'Exam_Question', COUNT(*) from dbo.Exam_Question
union all select 'Student_Exam', COUNT(*) from dbo.Student_Exam
union all select 'Student_Answer', COUNT(*) from dbo.Student_Answer;
go