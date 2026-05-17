CREATE DATABASE test;
USE test;
create table audience (
date date,
user_id varchar(100),
view_adverts int
);
create table ab_test (
experiment_num int,
experiment_group varchar(50),
user_id int,
revenue int
);
create table listers (
user_id int,
date date,
cnt_adverts	int,
age int,
cnt_contacts int,	
revenue int
);

select * from ab_test;
select * from audience;
select * from listers;

#1
select MONTH(date) as month,
count(distinct user_id) as MAU
from audience
group by month
order by month; 

#2
select round(avg(DAU)) as Average_DAU_per_day
from (
select
DAY(date) as day,
count(distinct user_id) as DAU
from audience
group by day
order by day) d;

#3
with first_seen as (
    select user_id, min(date) as first_date
    from audience
    group by user_id
),

first_nov as (
    select user_id
    from first_seen
    where first_date = '2023-11-01'
)

select 
    sum(case when a.user_id is not null then 1 else 0 end) * 100.0 / count(*) as retention_1
from first_nov n
left join audience a 
    on n.user_id = a.user_id 
    and a.date = '2023-11-02';

#5
select (count(distinct case when view_adverts!=0 then user_id end))*100.0/count(distinct user_id) as user_conversion
from audience
where month(date)=11;


#6
select sum(view_adverts)/count(distinct user_id) as avg_adv_per_user
from audience 
where month(date)=11;


#8
select
    experiment_num,
    experiment_group,
    count(*) as users,
    avg(revenue) as arpu,
    stddev(revenue) as std
from ab_test
group by experiment_num, experiment_group;


#9
select sum(revenue)/count(distinct user_id) as arpu
from listers;

#10
SET @rowindex := -1;

SELECT
   AVG(a.age) as Median 
FROM
   (SELECT @rowindex:=@rowindex + 1 AS rowindex,
           listers.age AS age
    FROM listers
    ORDER BY listers.age) AS a
WHERE
a.rowindex IN (FLOOR(@rowindex / 2), CEIL(@rowindex / 2));
