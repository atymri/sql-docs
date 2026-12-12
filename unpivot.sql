-- what if we want to unpivot a table?
-- assume that we have a table with this structure:
use TSQLV4;

drop table if exists dbo.EmpCustOrders;
create table dbo.EmpCustOrders
(
	empid int not null
		constraint PK_EmpCustOrders primary key,
	A varchar(5) not null,
	B varchar(5) not null,
	C varchar(5) not null,
	D varchar(5) not null
);

insert into dbo.EmpCustOrders
	output inserted.empid, inserted.A, inserted.B, inserted.C, inserted.D
	select empid, A, B, C, D
	from (select qty, custid, empid 
	from dbo.Orders) as d
	pivot(sum(qty) for custid in (A, B, C, D)) as R

select * from dbo.EmpCustOrders;

-- now we want to unpivot this table.
-- we have three ways to do that
-- cross join
-- cross apply
-- unpivot keyword

-- cross join
select *
from dbo.EmpCustOrders
cross join(values('A'), ('B'), ('C'), ('D')) as C(custid);

-- this is a much better approach!
select empid, custid, qty
from dbo.EmpCustOrders
	cross apply(values('A', A), ('B', B), ('C', C), ('D', D)) as C(custid, qty)
where qty is not null;

-- and now the final approach, and the best one so far.
select custid, empid, qty
from dbo.EmpCustOrders
	unpivot(qty for custid in(A, B, C, D)) as r
-- you can see that the output of the unpivot is the same as cross apply.
