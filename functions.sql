-- we are learning inline functions today!
/*

we have 3 types of functions:
1.Inline functions
2.MSTV(Multy Statement Table Value) functions 
3.Scalar functions

this type of function used in this .sql file is an Inline function

functions can return anything, TABLE, INT, NVARCHAR, etc...
the options that we used in views can be applied here too.

function structure:
CREATE FUNCTION [function name]([function params]) returns [return type]
WITH [option1, [option2], ...]
AS
	RETURN
		[sql query]
GO

NOTE: you can just write queries inside functions, nothing else.

*/

-- declaring the function
use TSQLV4;
drop function if exists dbo.GetCustomerOrders;
create function dbo.GetCustomerOrders(@custid as int) 
returns table with encryption, schemabinding
as
	return
		select c.contactname, o.orderid, p.productname, od.unitprice, od.qty, od.qty * od.unitprice as totalprice
		from Sales.Orders as o
			inner join Sales.OrderDetails as od
				on o.orderid = od.orderid
			inner join Production.Products as p
				on od.productid = p.productid
			inner join Sales.Customers as c
				on o.custid = c.custid
		where o.custid = @custid
go

--using the function
select *
from dbo.GetCustomerOrders(1)


--just playing..
drop function if exists dbo.CustomerRevanue;
create function dbo.CustomerRevanue(@custid as int) returns table
with schemabinding, encryption
as
	return
		select sum(od.qty * od.unitprice) as total
		from Sales.Orders as o
			inner join Sales.OrderDetails as od
				on o.orderid = od.orderid
		where o.custid = @custid
go

select *
from dbo.CustomerRevanue(1)

--getting table fields!
drop function if exists dbo.TableFields;
create function dbo.TableFields(@objId as int) returns table
as
	return	
		select c.name, c.is_nullable, c.is_identity
		from sys.tables as t 
			inner join sys.all_columns as c
				on t.object_id = c.object_id
		where t.object_id = @objId
go

declare @id as int = OBJECT_ID('Sales.Orders');
select *
from dbo.TableFields(@id);

-- i love tsql!