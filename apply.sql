-- we are learning apply today!
/*

applies are just like joins, BUT
in join, you can not access the outer table in the drived table!
apply fixes this problem

*/

-- here we want to see last 3 orders of each customer
-- BUT if you uncomment this code, you will see a red line below 'c.custid'
-- WHY? cause you can not access the outer tabel from drived table in join!
/*
select a.orderid, a.orderdate, a.requireddate
from Sales.Customers as c
	inner join 
		(select top(3) orderid, empid, orderdate, requireddate
		 from Sales.Orders as o
		 where o.custid = c.custid
		 order by orderdate desc, orderid desc) as a;
*/

-- we can fix this problem with apply
select a.custid, a.contactname, a.orderid, a.orderdate, a.requireddate
from Sales.Customers as c
	cross apply
		(select top(3) o.custid, c.contactname, o.orderid, o.orderdate, o.requireddate
		 from Sales.Orders as o
		 where o.custid = c.custid
		 order by orderdate desc, orderid desc) as a;

-- but, the output of the code above does not show the customers that have no order!
-- in that case, instead of cross apply, we have to use outer apply
select a.custid, a.contactname, a.orderid, a.orderdate, a.requireddate
from Sales.Customers as c
	outer apply
		(select top(3) o.custid, c.contactname, o.orderid, o.orderdate, o.requireddate
		 from Sales.Orders as o
		 where o.custid = c.custid
		 order by orderdate desc, orderid desc) as a;

-- now ,lets write it inside a function!
drop function if exists dbo.TopOrdersForCustomer;
create function dbo.TopOrdersForCustomer(@custid as int, @c as int)
returns table with schemabinding, encryption
as
	return
		select top(@c) o.custid, o.orderid, o.orderdate, o.requireddate
		from Sales.Orders as o
		where o.custid = @custid

go

select *
from Sales.Customers as c
	cross apply dbo.TopOrdersForCustomer(c.custid, 3)