--sp student by dept
create or alter procedure sp_studentbydept @dept_id int
as
begin 
select s.student_id,
       s.student_name,
        s.email,
        s.department_id,
        d.department_name

from Student s
inner join department d
on s.department_id=d.department_id
    where s.Department_ID = @dept_id
end;
go


--test
exec sp_studentbydept @dept_id=1;
