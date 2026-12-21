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

go
-- topic select stored procedure(all topics)
create procedure sp_getalltopics
as
begin 
select t.topic_id,t.topic_name,t.course_id,c.Course_Name
from topic t
 inner join course c
        on t.Course_ID = c.Course_ID
  
end;
go
--topic insert stored procedure
create or alter procedure sp_topic_insert 
@topic_name nvarchar(100),@course_id int
as
begin 
insert into Topic(Topic_Name,Course_ID)
values
(@topic_name,@course_id)
select cast(scope_identity()as int) as new_topic_id;
end;
go


--topic update stored procedure

create or alter procedure sp_topic_update
@topic_id int,@topic_name nvarchar(100),@course_id int
as 
begin 
update Topic
set
Topic_Name=@topic_name,
Course_ID=@course_id
where Topic_ID=@topic_id
if @@rowcount=0
throw 50007,'topic not found.update failed.',1;

end;
go


--topic delete stored procedure

create or alter procedure sp_topic_delete @topic_id int
as 
begin
delete from Topic
where Topic_ID=@topic_id
if @@rowcount=0
throw 50008,'topic not found.delete failed.',1;

end;
go

