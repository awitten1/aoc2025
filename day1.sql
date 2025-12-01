
set variable ticks = 100;
with input(rot) as (select * from read_csv('input.csv',header=false)),
-- with input(rot) as (
--   values('L68'),('L30'),('R48'),('L5'),('R60'),('L55'),('L1'),('L99'),('R14'),('L82')
-- ),
union_with_50(rot) as (
  select 'R50' as rot
  union all
  select * from input
),
zipped_input(rot,seq) as (
  select rot, row_number() over()
  from union_with_50
),
ints(i, seq) as (
  select
    case
      when rot[1] = 'L' then -substring(rot from 2)::int
      else substring(rot from 2)::int
    end, seq
  from zipped_input
),
summed_input as (
  select i, seq, sum(i) over(order by seq) running_sum from ints
),
modulo_sum(step,seq,modded) as (
  select i as step, seq,
    ((running_sum % getvariable('ticks')) + getvariable('ticks')) % getvariable('ticks') from summed_input
),
-- part 1
-- select count(1) from modulo_sum where modded = 0;

-- part 2
x as (
  select modded as loc,lead(step) over(order by seq asc) as step from modulo_sum
),
y as (
  select loc,step,case when step > 0 then (loc+step-1)//100
        else (abs(step)>loc and loc != 0)::int + (abs(step+loc)-1)//100
        end i
  from x
)
select (select sum(i) from y)+(select count(1) from y where loc = 0)