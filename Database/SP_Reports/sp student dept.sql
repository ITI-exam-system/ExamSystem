--sp student by dept
create procedure sp_studentbydept @dept_id int
as
begin 
select *
from Student 
    where Department_ID = @dept_id
end;

exec sp_studentbydept @dept_id=1;
