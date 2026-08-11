use TSQLV4;

select t.name as 'table', s.name as 'schema'
from sys.tables as t
	inner join sys.schemas as s
	on t.schema_id = s.schema_id
order by 'schema' desc

select  s.name , count(t.name) as countOfTables
from sys.schemas as s
	inner join sys.tables as t
	on s.schema_id = t.schema_id
group by s.name

select * 
into Sales.OrdersBackup
from Sales.Orders

select distinct year(ob.orderdate) 
from Sales.OrdersBackup as ob

delete from Sales.OrdersBackup
output deleted.orderid as id, deleted.orderdate as date
where year(orderdate) < 2015

select 'src.' + name + ',' from sys.columns as sc
where sc.object_id = OBJECT_ID('Sales.OrdersBackup')

set IDENTITY_INSERT Sales.OrdersBackup on;
merge into Sales.OrdersBackup as tgt
using Sales.Orders as src
	on tgt.orderid = src.orderid
when not matched by target then
	insert(
		orderid,
		custid,
		empid,
		orderdate,
		requireddate,
		shippeddate,
		shipperid,
		freight,
		shipname,
		shipaddress,
		shipcity,
		shipregion,
		shippostalcode,
		shipcountry)
	values(
		src.orderid,
		src.custid,
		src.empid,
		src.orderdate,
		src.requireddate,
		src.shippeddate,
		src.shipperid,
		src.freight,
		src.shipname,
		src.shipaddress,
		src.shipcity,
		src.shipregion,
		src.shippostalcode,
		src.shipcountry)
when not matched by source then
	delete
output $action as theactoin, inserted.orderid as id, inserted.orderdate as date;
set IDENTITY_INSERT Sales.OrdersBackup off;

