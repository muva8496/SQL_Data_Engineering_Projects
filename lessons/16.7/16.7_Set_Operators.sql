select  UNNEST([1,1,1,2])
UNION
select  UNNEST([1,1,3]);

select  UNNEST([1,1,1,2])
UNION ALL
select  UNNEST([1,1,3]);

select  UNNEST([1,1,1,2])
intersect
select  UNNEST([1,1,3]);

select  UNNEST([1,1,1,2])
intersect all
select  UNNEST([1,1,3]);

select  UNNEST([1,1,1,2])
except
select  UNNEST([1,1,3]);

create temp table jobs_2023 AS
select * exclude (job_id,  job_posted_date)
from job_postings_fact
where extract(year from job_posted_date) = 2023;

select * from jobs_2023;

create temp table jobs_2024 AS
select * exclude (job_id,  job_posted_date)
from job_postings_fact
where extract(year from job_posted_date) = 2024;

select * from jobs_2024;

---what unique job postings appeared in either 2023 or 2024?
select 
    'jobs_2023' AS table_name,
    count(*)
from jobs_2023
union
select 
    'jobs_2024' AS table_name,
    count(*) 
from jobs_2024;

select count(*) from jobs_2023
UNION
select count(*) from jobs_2024;

-- which job postings appeared across both years, counting duplicates?
select count(*) from jobs_2023
UNION All
select count(*) from jobs_2024;

--which job postings appeared in 2023 but not in 2024?
select * from jobs_2023
EXCEPT
select * from jobs_2024;

-- which  job postings from 2023 remain after subtracting matching 2024 postings, one-for-one??
select * from jobs_2023
except ALL
select * from jobs_2024;

--which job poatings appeared  in both 2023 and 2024?
select * from jobs_2023
intersect
select * from jobs_2024;

--which job postings appeared in both years, preserving duplicate counts??
select * from jobs_2023
intersect ALL
select * from jobs_2024;