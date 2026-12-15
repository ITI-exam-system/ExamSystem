-- sp course topic

create procedure GetCourseTopics
    @CourseID int
as
begin 
select
        C.Course_ID,
        C.Course_Name,
        T.Topic_ID,
        T.Topic_Name
   from Course C
    inner join Topic T
        on C.Course_ID = T.Course_ID
    where C.Course_ID = @CourseID;
end
 

 