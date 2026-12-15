--topic crud
-- topic select stored procedure
create procedure sp_topic_select @topic_id int
as
begin 
select t.topic_id,t.topic_name,t.course_id,c.Course_Name
from topic t
 inner join course c
        on t.Course_ID = c.Course_ID
    where t.Topic_ID = @topic_id
end;


-- topic select stored procedure(all topics)
create procedure sp_getalltopics
as
begin 
select t.topic_id,t.topic_name,t.course_id,c.Course_Name
from topic t
 inner join course c
        on t.Course_ID = c.Course_ID
  
end;

--topic insert stored procedure
create procedure sp_topic_insert 
@topic_id int,@topic_name varchar(50),@course_id int
as
begin 
insert into Topic(Topic_ID,Topic_Name,Course_ID)
values
(@topic_id,@topic_name,@course_id)
end;


--topic update stored procedure

create procedure sp_topic_update
@topic_id int,@topic_name varchar(50),@course_id int
as 
begin 
update Topic
set
Topic_Name=@topic_name,
Course_ID=@course_id
where Topic_ID=@topic_id
end;


--topic delete stored procedure

create procedure sp_topic_delete @topic_id int
as 
begin
delete from Topic
where Topic_ID=@topic_id
end;

