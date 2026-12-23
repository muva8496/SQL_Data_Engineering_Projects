--subquery

select *
from (
    select *
    from job_postings_fact
    where salary_year_avg IS NOT NULL
        or salary_hour_avg IS NOT NULL
) AS valid_salaries
LIMIT 10;

--CTE
with valid_salaries AS (
        select *
    from job_postings_fact
    where salary_year_avg IS NOT NULL
    or salary_hour_avg IS NOT NULL
)
select *
from valid_salaries;

-- Scenario 1 - Sub query in 'select'
--show each job's salary next to the overall median:
SELECT
    job_title_short,
    salary_year_avg,
    (
        select median(salary_year_avg)
        from job_postings_fact
    ) AS market_median_salary
FROM job_postings_fact
where salary_year_avg IS NOT NULL
limit 10;

-- Scenario 2 - Sub query in from
--Stage only  jobs that are remote before aggregations to determine remote median salarybefore a job

SELECT
    job_title_short AS median_salary,
    MEDIAN(salary_year_avg),
    (
        select median(salary_year_avg)
        from job_postings_fact
        where job_work_from_home = True
    ) AS market_remote_median_salary
FROM (
    SELECT
        job_title_short,
        salary_year_avg
    from job_postings_fact
    where job_work_from_home = True
) AS clean_jobs
where salary_year_avg IS NOT NULL
group by job_title_short
limit 10;
--Scenario 3 - Subquery in 'HAVING'
--Keep only titles whose median salary is above the overall median:

SELECT
    job_title_short AS median_salary,
    MEDIAN(salary_year_avg),
    (
        select median(salary_year_avg)
        from job_postings_fact
        where job_work_from_home = True
    ) AS market_remote_median_salary
FROM (
    SELECT
        job_title_short,
        salary_year_avg
    from job_postings_fact
    where job_work_from_home = True)
 AS clean_jobs
group by job_title_short
having median(salary_year_avg) >(
    select median(salary_year_avg)
        from job_postings_fact
        where job_work_from_home = True)
limit 10;


--CTE example
--Compare how much more (or less) remote roles pay compared to onsite roles  for each job title.
--Use a CTE to calculate the median salary by title and work arrangement,then comapre medians

With title_median AS (
        SELECT
            job_title_short,
            job_work_from_home,
            MEDIAN(salary_year_avg)::INT AS median_salary
        from job_postings_fact
        where job_country = 'United States'
        GROUP BY
            job_title_short,
            job_work_from_home
)

select
    r.job_title_short,
    r.median_salary as remote_median_salary,
    o.median_salary as onsite_median_salary,
    (r.median_salary - o.median_salary) AS remote_premium
from title_median as r  
inner join title_median as o  
     on r.job_title_short = o.job_title_short
where r.job_work_from_home = true
    AND o.job_work_from_home = false
order by remote_premium DESC;

select range(10);

select *
from range(3) as src(key);

select *
from range(2) AS tgt(key);

select *
from range(3) as src(key)
where exists (
    select 1
    from range(2) AS tgt(key)
    where tgt.key = src.key
);

select *
from range(3) as src(key)
where not exists (
    select 1
    from range(2) AS tgt(key)
    where tgt.key = src.key
);

--Final example
-- Identify job postings that have no associated skills before loading them into a data set

select *
from job_postings_fact
order by job_id
limit 10;

select *
from skills_job_dim
order by job_id
limit 40;

select *
from job_postings_fact as tgt  
where not exists (
    select 1
    from skills_job_dim AS src  
    where tgt.job_id = src.job_id
)
order by job_id;

select *
from job_postings_fact as tgt  
where  exists (
    select 1
    from skills_job_dim AS src  
    where tgt.job_id = src.job_id
)
order by job_id;

