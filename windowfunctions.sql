-- we are learning window functions today!
/*
here we use 4 functions below (untill offset functions)
1.ROW_NUMBER : shows the row number.
2.RANK		 : rankes the data (skipps duplicates)
3.DENSE_RANK : ranks the data (doesnt skip duplicates)
4.NTILE		 : groups the values.
*/
-- row number
-- note that the "order by" inside the over, is different from general order by
use TSQLV4;
select orderid, custid, val, ROW_NUMBER() over (order by val) as rownum
from Sales.OrderValues

use TSQLV4;
select orderid, custid, val, ROW_NUMBER() over (order by orderid) as rownum
from Sales.OrderValues
order by val desc;


-- rank
-- assigns rank to rows, skipping duplicated values.
-- e.x:
/*
1
2
3
4
5
6
7
7
9
10
10
12

out put for the "rank" function, here you can see the last value is "12"
last row it shows that we have 12 values in general, 
and it assigns the same number to duplicates.
so the last number is always the count of preveious values.
*/
use TSQLV4;
select orderid, custid, val, RANK() over (order by val) as 'rank'
from Sales.OrderValues


-- dnese rank
-- assigns rank to rows, including duplicated values.
-- e.x:
/*
1
2
3
4
5
6
7
7
8
9
9
10

out put for the "rank" function, here you can see the last value is "10"
last row it shows that we have 10 unique values in general, 
and it assigns the same number to duplicates.
so the last number is always the count of unique values.
*/
use TSQLV4;
select orderid, custid, val, DENSE_RANK() over (order by val) as 'rank'
from Sales.OrderValues

use TSQLV4;
select orderid, custid, val, DENSE_RANK() over (order by val) as 'dense rank',
RANK() over (order by val) as 'rank'
from Sales.OrderValues

-- finding duplicated values (im bored, really)
select val, count(*) as c
from Sales.OrderValues
group by val
having count(*) > 1

-- with window functions
use TSQLV4;

select distinct t.val
from (
select orderid, custid, val, COUNT(val) over (partition by val) as 'count'
from Sales.OrderValues
) as t
where t.count > 1

-- this is my favorite, NTILE(n)
-- this functoin devides the total count of rows to 'n'
-- then group the numbers based on that division
-- e.x:
/*
assume that we have 830 records (we do in this case)
when we call the ntile with the number 10 as the argument,
it devides the 830 to 10 which is 83
means that in each rank number there has to be 83 values

its amazing for grouping records.
*/
use TSQLV4;
select orderid, custid, val, NTILE(10) over (order by val) as 'rank'
from Sales.OrderValues

-- here, see it yourself.
select rv.rank, count(rv.val) as 'count of values'
from 
	(select orderid, custid, val, NTILE(10) over (order by val) as 'rank'
	from Sales.OrderValues) as rv
group by rv.rank

-- now we combine these functions together:
select ov.orderid, ov.custid, ov.val,
	ROW_NUMBER() over (order by val) as rownum,
	RANK() over (order by val) as rowrank,
	DENSE_RANK() over (order by val) as rowdenserank,
	NTILE(10) over (order by val) as rowntile
from Sales.OrderValues as ov


-- partitioning
select ov.orderid, ov.custid, ov.val,
	ROW_NUMBER() over (partition by ov.custid order by ov.val) as rownum
from Sales.OrderValues as ov

select ov.orderid, ov.custid, ov.val,
	RANK() over (partition by ov.custid order by ov.val) as rank
from Sales.OrderValues as ov


-- offset functions
/*
we have 4 offset functions
1.LAG		  : shows the previous value of current column
2.LEAD		  : shows the next value of current column
3.FIRST_VALUE 
4.LAST_VALUE
*/

-- LAG
-- gets the last value of current column
-- first value of LAS is always null
select ov.orderid, ov.custid, ov.orderdate, ov.val, 
	LAG(ov.val) over (partition by ov.custid order by ov.orderdate, ov.orderid)
	as prev
from Sales.ORderValues as ov

-- LEAD
-- gets the next value of current column
-- last value of LEAD is always null
select ov.orderid, ov.custid, ov.orderdate, ov.val, 
	LEAD(ov.val) over (partition by ov.custid order by ov.orderdate, ov.orderid)
	as next
from Sales.ORderValues as ov

select ov.orderid, ov.custid, ov.orderdate, ov.val,
	ROW_NUMBER() over (partition by ov.custid order by ov.orderdate, ov.orderid) as rownum,
	LAG(ov.val) over (partition by ov.custid order by ov.orderdate, ov.orderid) as prev,
	LEAD(ov.val) over (partition by ov.custid order by ov.orderdate, ov.orderid) as next
from Sales.ORderValues as ov

-- FIRST_VALUE() & LAST_VALUE()
-- 
/*
this part:

partition by ov.custid order by ov.orderdate, ov.orderid
		  rows between unbounded preceding and current row

is called partitioning and is one of the most important things that you have to know in sql
rows between [num] [prediding / following] and [num] [prededing / following]
preceding: starting from
following: going to

by default, if you dont specify the 'rows between' clause, it will use the following:
rows between unbounded preceding and current row

*/
select ov.orderid, ov.custid, ov.orderdate, ov.val,
	FIRST_VALUE(ov.val) 
	over( partition by ov.custid order by ov.orderdate, ov.orderid
		 rows between current row and unbounded following) as firstval,

	LAST_VALUE(ov.val)
	over( partition by ov.custid order by ov.orderdate, ov.orderid
		  rows between current row and 2 following) as lastval 
from Sales.OrderValues as ov
