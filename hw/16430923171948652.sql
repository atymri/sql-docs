


-- 1
/*
کد زیر سعی میکند فروشهایی که در اخرین روز ماه قرار دارد را فیلتر کند. ولی خطای زیر را دریافت میکند. دلیل خطا و راه حل معتبر جهت حل آن بفرمایید
*/
USE TSQLV4;
GO

SELECT orderid, orderdate, custid, empid,
  DATEFROMPARTS(YEAR(orderdate), 12, 31) AS endofyear
FROM Sales.Orders
WHERE orderdate <> endofyear;

select o.orderid, o.orderdate, o.custid, o.empid, o.endofyear
from (SELECT orderid, orderdate, custid, empid,
	  DATEFROMPARTS(YEAR(orderdate), 12, 31) AS endofyear
	  FROM Sales.Orders) as o
where o.endofyear <> o.orderdate;

/*
Msg 207, Level 16, State 1, Line 233
Invalid column name 'endofyear'.
*/

-- 2-1
 /*
به ازای هر فروشنده آخرین تاریخ سفارش را بدست بیاورید
*/

-- Tables involved: TSQLV4 database, Sales.Orders table

select distinct o.empid, max(o.orderdate) as maxorderdate
from sales.orders as o
group by o.empid
order by maxorderdate asc, o.empid asc

--Desired output
empid       maxorderdate
----------- -------------
3           2016-04-30
6           2016-04-23
9           2016-04-29
7           2016-05-06
1           2016-05-06
4           2016-05-06
2           2016-05-05
5           2016-04-22
8           2016-05-06

(9 row(s) affected)

-- 2-2
/*
کد مرحله قبل را به در یک Derived Table نوشته و بواسطه یک جوین با جدول Orders مقادیر مربوط به Orders را برای اخرین تاریخ د ر فروشنده بدست بیاورید
*/
-- Tables involved: Sales.Orders

select distinct o.empid, max(o.orderdate) as orderdate, d.orderid, d.custid
from sales.orders as o
	inner join sales.orders as d
		on o.empid = d.empid and (select max(orderdate) from sales.orders where empid = o.empid) = d.orderdate
group by o.empid, d.orderid, d.custid
order by o.empid desc, orderid, custid

-- Desired output:
empid       orderdate   orderid     custid
----------- ----------- ----------- -----------
9           2016-04-29  11058       6
8           2016-05-06  11075       68
7           2016-05-06  11074       73
6           2016-04-23  11045       10
5           2016-04-22  11043       74
4           2016-05-06  11076       9
3           2016-04-30  11063       37
2           2016-05-05  11073       58
2           2016-05-05  11070       44
1           2016-05-06  11077       65

(10 row(s) affected)

-- 3-1
/*
کدی بنویسید که به ازای هر مشتری براساس تاریخ فروش و شماره فروش یک شماره ردیف یا Row number به آن اختصاص دهد
*/
-- Tables involved: Sales.Orders

select o.orderid, o.orderdate, o.custid, o.empid, 
	max(o.orderid) - ((select min(orderid) from sales.orders)) + 1 as rownum
from sales.orders as o
group by o.orderdate, o.custid, o.empid, o.orderid


-- Desired output:
orderid     orderdate   custid      empid       rownum
----------- ----------- ----------- ----------- -------
10248       2014-07-04  85          5           1
10249       2014-07-05  79          6           2
10250       2014-07-08  34          4           3
10251       2014-07-08  84          3           4
10252       2014-07-09  76          4           5
10253       2014-07-10  34          3           6
10254       2014-07-11  14          5           7
10255       2014-07-12  68          9           8
10256       2014-07-15  88          3           9
10257       2014-07-16  35          4           10
...

(830 row(s) affected)

-- 3-2
/*
کدی بنویسید که نتیجه تمرین قبلی را ردیف های بین 11 تا 20 را برگرداند. کد تمرین قبلی را داخل یک CTE بنویسید.
*/
-- Tables involved: Sales.Orders

with CustomerOrders as 
(
	select o.orderid, o.orderdate, o.custid, o.empid, 
		max(o.orderid) - ((select min(orderid) from sales.orders)) + 1 as rownum
	from sales.orders as o
	group by o.orderdate, o.custid, o.empid, o.orderid
)
select *
from CustomerOrders
where rownum between 11 and 20

-- Desired output:
orderid     orderdate   custid      empid       rownum
----------- ----------- ----------- ----------- -------
10258       2014-07-17  20          1           11
10259       2014-07-18  13          4           12
10260       2014-07-19  56          4           13
10261       2014-07-19  61          4           14
10262       2014-07-22  65          8           15
10263       2014-07-23  20          9           16
10264       2014-07-24  24          6           17
10265       2014-07-25  7           2           18
10266       2014-07-26  87          3           19
10267       2014-07-29  25          4           20

(10 row(s) affected)

-- 4 (Optional, Advanced)
/*
یک کد بازگشتی بنویسید که زنجیره مدیران مربوط به کارمند شماره 9 را بدست بیاورد
*/

-- Tables involved: HR.Employees

with HREmployees 
as
(
	select empid, mgrid, firstname, lastname
	from HR.Employees 
	where empid = 9
	
	union all
	
	select e.empid, e.mgrid, e.firstname, e.lastname
	from HREmployees as h
	inner join HR.Employees as e 
		on e.empid = h.mgrid

)
select * from HREmployees

-- Desired output:
empid       mgrid       firstname  lastname
----------- ----------- ---------- --------------------
9           5           Patricia   Doyle
5           2           Sven       Mortensen
2           1           Don        Funk
1           NULL        Sara       Davis

(4 row(s) affected)

-- 5-1
/*
یک View ایجاد کرده که برای هر فروشنده در هر سال جمع مقدار QTY را بدست بیاورد
*/
-- Tables involved: Sales.Orders and Sales.OrderDetails

drop view if exists Sales.VEmpOrders;
create view Sales.VEmpOrders
as
	select o.empid, year(o.orderdate) as orderyear, sum(od.qty) as qty
	from Sales.Orders as o
		inner join Sales.OrderDetails as od
			on o.orderid = od.orderid
	group by o.empid, year(o.orderdate)
go
SELECT * FROM  Sales.VEmpOrders ORDER BY empid, orderyear

-- Desired output when running:
-- SELECT * FROM  Sales.VEmpOrders ORDER BY empid, orderyear
empid       orderyear   qty
----------- ----------- -----------
1           2014        1620
1           2015        3877
1           2016        2315
2           2014        1085
2           2015        2604
2           2016        2366
3           2014        940
3           2015        4436
3           2016        2476
4           2014        2212
4           2015        5273
4           2016        2313
5           2014        778
5           2015        1471
5           2016        787
6           2014        963
6           2015        1738
6           2016        826
7           2014        485
7           2015        2292
7           2016        1877
8           2014        923
8           2015        2843
8           2016        2147
9           2014        575
9           2015        955
9           2016        1140

(27 row(s) affected)
 

-- 5-2 (Optional, Advanced)
/*
کدی بر روی Sales.VEmpOrders بنویسید که به ازای هر فروشنده و هر سال مقدار QTY به صورت محاسبه در ردیف ، حساب شود .
*/
-- Tables involved: TSQLV4 database, Sales.VEmpOrders view

drop view if exists sales.vemporders;
go

create view sales.vemporders
as
select h.empid, year(h.orderdate) as orderyear, d.qty, d.runqty
from sales.orders as h
cross apply
(
    select
        sum(od.qty) as qty,
        (
            select sum(od2.qty)
            from sales.orders as o2
            inner join sales.orderdetails as od2
                on o2.orderid = od2.orderid
            where o2.empid = h.empid
              and year(o2.orderdate) <= year(h.orderdate)
        ) as runqty
    from sales.orders as o
    inner join sales.orderdetails as od
        on o.orderid = od.orderid
    where o.empid = h.empid
      and year(o.orderdate) = year(h.orderdate)
) as d
group by
    h.empid,
    year(h.orderdate),
    d.qty,
    d.runqty;
go

select *
from sales.vemporders

-- Desired output:
empid       orderyear   qty         runqty
----------- ----------- ----------- -----------
1           2014        1620        1620
1           2015        3877        5497
1           2016        2315        7812
2           2014        1085        1085
2           2015        2604        3689
2           2016        2366        6055
3           2014        940         940
3           2015        4436        5376
3           2016        2476        7852
4           2014        2212        2212
4           2015        5273        7485
4           2016        2313        9798
5           2014        778         778
5           2015        1471        2249
5           2016        787         3036
6           2014        963         963
6           2015        1738        2701
6           2016        826         3527
7           2014        485         485
7           2015        2292        2777
7           2016        1877        4654
8           2014        923         923
8           2015        2843        3766
8           2016        2147        5913
9           2014        575         575
9           2015        955         1530
9           2016        1140        2670

(27 row(s) affected)

-- 6-1
/*
یک تابع Inline نوشته که یک مقدار ورودی supplier id (@supid AS INT), قبول کند و تعداد رکوردهای درخواستی هر محصول (@n AS INT) ، این تابع باید @n محصول با بیشترین قیمت که توسط Supplier ID خاص مشخص شده به ما بدهد.
*/
-- Tables involved: Production.Products

drop function if exists Production.ToProducts;
create function Production.ToProducts(@supid as int, @n as int)
returns table with schemabinding, encryption
as
	return
		select top(@n) productid, productname, unitprice
		from Production.Products
		where supplierid = @supid
		order by unitprice desc
go
SELECT * FROM Production.ToProducts(5, 2)

-- Desired output when issuing the following query:
-- SELECT * FROM Production.TopProducts(5, 2)

productid   productname                              unitprice
----------- ---------------------------------------- ---------------------
12          Product OSFNS                            38.00
11          Product QMVUN                            21.00

(2 row(s) affected)

-- 6-2
/*
به واسطه Cross Apply و تابعی که که در تمرین قثبل ایجاد شده برای هر تامین کننده دوتا گرانترین محصول را نمایش دهد
*/
-- return, for each supplier, the two most expensive products

select
    sp.supplierid,
    sp.companyname,
    x.productid,
    x.productname,
    x.unitprice
from Production.Suppliers as sp
cross apply
(
    select *
    from Production.ToProducts(sp.supplierid, 2)
) as x
order by sp.supplierid, x.unitprice desc;

-- Desired output 
supplierid  companyname     productid   productname     unitprice
----------- --------------- ----------- --------------- ----------
8           Supplier BWGYE  20          Product QHFFP   81.00
8           Supplier BWGYE  68          Product TBTBL   12.50
20          Supplier CIYNM  43          Product ZZZHR   46.00
20          Supplier CIYNM  44          Product VJIEO   19.45
23          Supplier ELCRN  49          Product FPYPN   20.00
23          Supplier ELCRN  76          Product JYGFE   18.00
5           Supplier EQPNC  12          Product OSFNS   38.00
5           Supplier EQPNC  11          Product QMVUN   21.00
...

(55 row(s) affected)

-- When you’re done, run the following code for cleanup:
DROP VIEW IF EXISTS Sales.VEmpOrders;
DROP FUNCTION IF EXISTS Production.TopProducts;

