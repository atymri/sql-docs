-- we are learning window functions today!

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
