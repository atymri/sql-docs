-- static pivots.

drop table if exists dbo.Orders;

create table dbo.Orders(
	orderid		int			not null,
	orderdate	date	    not null,
	empid		int		    not null,
	custid		varchar(4)  not null,
	qty			int			not null,
	constraint PK_Orders primary key(orderid)
);

insert into dbo.Orders(orderid, orderdate, empid, custid, qty)
values
	(30001, '20140802', 3, 'A', 10),
	(10001, '20141224', 2, 'A', 12),
	(10005, '20141224', 1, 'B', 20),
	(40001, '20150109', 2, 'A', 40),
	(10006, '20150118', 1, 'C', 14),
	(20001, '20150212', 2, 'B', 12),
	(40005, '20160212', 3, 'A', 10),
	(20002, '20160216', 1, 'C', 20),
	(30003, '20160418', 2, 'B', 15),
	(30004, '20140418', 3, 'C', 22),
	(30007, '20160907', 3, 'D', 30),
	(50001, '20140105', 4, 'A', 18),
	(50002, '20140112', 5, 'B', 25),
	(50003, '20140120', 6, 'C', 30),
	(50004, '20140203', 7, 'D', 12),
	(50005, '20140214', 8, 'A', 22),
	(50006, '20140226', 9, 'B', 16),
	(50007, '20140309', 10, 'C', 28),
	(50008, '20140315', 1, 'D', 35),
	(50009, '20140322', 2, 'C', 14),
	(50010, '20140404', 3, 'B', 20),
	(50011, '20140411', 4, 'D', 26),
	(50012, '20140425', 5, 'A', 11),
	(50013, '20140503', 6, 'B', 19),
	(50014, '20140517', 7, 'A', 33),
	(50015, '20140529', 8, 'C', 24),
	(50016, '20140610', 9, 'D', 17),
	(50017, '20140621', 10, 'A', 29),
	(50018, '20140705', 1, 'A', 15),
	(50019, '20140718', 2, 'D', 21),
	(50020, '20140730', 3, 'D', 13),
	(50021, '20140812', 4, 'B', 38),
	(50022, '20140824', 5, 'C', 27),
	(50023, '20140906', 6, 'A', 10),
	(50024, '20140919', 7, 'C', 23),
	(50025, '20141002', 8, 'B', 31),
	(50026, '20141015', 9, 'A', 14),
	(50027, '20141028', 10, 'D', 36),
	(50028, '20141110', 1, 'C', 19),
	(50029, '20141123', 2, 'C', 25),
	(50030, '20141205', 3, 'A', 42),
	(50031, '20150114', 4, 'C', 16),
	(50032, '20150127', 5, 'D', 20),
	(50033, '20150208', 6, 'D', 34),
	(50034, '20150220', 7, 'B', 12),
	(50035, '20150305', 8, 'A', 28),
	(50036, '20150318', 9, 'C', 22),
	(50037, '20150330', 10, 'B', 18),
	(50038, '20150412', 1, 'B', 40),
	(50039, '20150425', 2, 'A', 15),
	(50040, '20150508', 3, 'C', 26),
	(50041, '20150521', 4, 'A', 32),
	(50042, '20150603', 5, 'B', 13),
	(50043, '20150616', 6, 'C', 37),
	(50044, '20150629', 7, 'D', 21),
	(50045, '20150711', 8, 'D', 17),
	(50046, '20150724', 9, 'B', 29),
	(50047, '20150806', 10, 'C', 24),
	(50048, '20150819', 1, 'A', 11),
	(50049, '20150901', 2, 'B', 35),
	(50050, '20150914', 3, 'D', 19),
	(50051, '20151027', 4, 'D', 23),
	(50052, '20151109', 5, 'A', 30),
	(50053, '20151122', 6, 'A', 14),
	(50054, '20151205', 7, 'C', 27),
	(50055, '20151218', 8, 'C', 16),
	(50056, '20160108', 9, 'D', 33),
	(50057, '20160121', 10, 'A', 20),
	(50058, '20160203', 1, 'B', 25),
	(50059, '20160301', 2, 'D', 12),
	(50060, '20160314', 3, 'A', 38),
	(50061, '20160327', 4, 'B', 21),
	(50062, '20160409', 5, 'C', 18),
	(50063, '20160422', 6, 'B', 29),
	(50064, '20160505', 7, 'A', 15),
	(50065, '20160518', 8, 'D', 41),
	(50066, '20160531', 9, 'C', 13),
	(50067, '20160613', 10, 'B', 26),
	(50068, '20160626', 1, 'D', 22),
	(50069, '20160709', 2, 'A', 34),
	(50070, '20160722', 3, 'C', 17),
	(50071, '20160804', 4, 'C', 28),
	(50072, '20160817', 5, 'D', 10),
	(50073, '20160830', 6, 'D', 24),
	(50074, '20160912', 7, 'B', 36),
	(50075, '20160925', 8, 'A', 19);


insert into dbo.Orders
values 	(60075, '20160925', 8, 'Z', 19);


select o.*
from dbo.Orders as o;

select o.empid, o.custid, sum(o.qty) as totalqty, count(o.qty) as count
from dbo.Orders as o
group by o.empid, o.custid
order by o.empid, o.custid;

select distinct o.empid, o.custid,
	sum(o.qty) over (partition by o.empid, o.custid) as totalqty,
	count(o.qty) over (partition by o.empid, o.custid) as totalcount
from dbo.Orders as o
order by empid

drop view if exists dbo.OrdersPivot;

create view dbo.OrdersPivot
with encryption, schemabinding
as

	select o.empid, isnull(sum(case when o.custid = 'A' then qty end), 0) as a,
	isnull(sum(case when o.custid = 'B' then qty end), 0) as b,
	isnull(sum(case when o.custid = 'C' then qty end), 0) as c,
	isnull(sum(case when o.custid = 'D' then qty end), 0) as d,
	sum(o.qty) as total
	from dbo.Orders as o
	group by o.empid
go


select op.*, sum(op.total) over (order by op.total) as runningsum
from dbo.OrdersPivot as op
order by runningsum 

select sum(op.total) as totalsales
from dbo.OrdersPivot as op

-- now we are gonna use the actual TSQL pivot here.
-- in pivot, having an drived table is nessocary

use TSQLV4;
select empid, a, b, c, d
from
	(select o.empid, o.custid, o.qty
	from dbo.Orders as o) as D
pivot(sum(d.qty) for d.custid in (a, b, c, d)) as p;

-- here a,b,c,d are custids and have nothing to do with syntax
-- change them to something else and see it yourself.
-- this syntax generates something liek our view, internally.

alter view dbo.OrdersPivot with encryption, schemabinding
as
select p.empname, p.a as 'customer A', p.b as 'customer B', p.c as 'customer C', p.d as 'customer D'
from
	(select e.firstname + ' ' + e.lastname as empname, o.custid, o.qty
	from dbo.Orders as o
	inner join hr.Employees as e
		on o.empid = e.empid) as d pivot(sum(d.qty) for d.custid in (a, b, c, d)) as p

select *
from dbo.OrdersPivot

--dynamic pivot
-- for static pivot we had to know the exact value of certain field
-- e.g: we had to know each customer id to make those columns, in this case they were through A to D
-- if we lose these value, for any reason, or if new values gets inserted, we will run into huge problem
-- thats not the best solution, so this is dynamic pivot:

-- first, we gotta get all the customer values
declare @fieldStr as nvarchar(max);
select
	-- STRING_AGG concats strings with a seperator (',' in this case)
	@fieldStr = STRING_AGG('[' + Cast(O.custid as nvarchar(127)) + ']', ',') 
	within group (order by O.custid asc) -- this orders the values inside the row, change it to desc and see it for yourself.
from (select distinct custid from dbo.Orders) as O	

select @fieldStr

-- now we make the final query
declare @query as nvarchar(max) = ' select r.empname, ' + @fieldStr + '
from (
select e.firstname + ' + ' ' +' + e.lastname as empname, o.custid, o.qty
from dbo.Orders as o
	inner join hr.Employees as e
		on o.empid = e.empid ) as d pivot (sum(d.qty) for d.custid in (' + @fieldStr + ')) as r'

print @query

exec(@query)