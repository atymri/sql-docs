-- we are learning views today!
/*

views are just tables, you can do crud operations on them.
views have three options:

1.with encryption
2.with schemabinding
3.with check option

with encryption:
	this option encrypts the view, so nobody can access its code behind.

with schemabinding:
	when not used, if any of the tables used in view gets altered, the view gets effected.
	this option prevents changes in tables that are used in the view,
	simply you can not change the tables used by the view, when using this option.

with check option
	with this option, while inserting data checks if the data matches the view condition
	example: you have a view that shows iranian customers,
	if you insert a customer from us, it should throw an error.
*/

-- normal
drop view if exists dbo.TablesInfo
create view dbo.TablesInfo 
as
	select s.name as 'schema', t.name as 'table', count(c.column_id) as 'columns_count'
	from sys.tables as t
	inner join sys.columns as c
		on t.object_id = c.object_id
	inner join sys.schemas as s
		on t.schema_id = s.schema_id
	group by t.name, s.name
go

select * from dbo.TablesInfo
order by 'columns_count' desc, 'schema'

-- with schemabinding
drop view if exists Sales.USCustomers;
create view Sales.USCustomers with schemabinding
as
	-- note: you HAVE TO speciry the columns here, you can not use *.
	select c.custid, c.contactname, c.companyname, c.address, c.phone
	from Sales.Customers as c
	where c.country = N'USA'
go

-- now this line should give us an error
-- becuase we used schemabinding option on our view
alter table Sales.Customers drop address;
select * from Sales.USCustomers

-- with encryption
alter view Sales.USCustomers with encryption
as
	select c.custid, c.contactname, c.companyname, c.address, c.phone
	from Sales.Customers as c
	where c.country = N'USA'
go

-- with check option
alter view Sales.USCustomers 
as
	select c.custid, c.contactname, c.companyname, c.address, c.phone
	from Sales.Customers as c
	where c.country = N'USA'
	with check option
go