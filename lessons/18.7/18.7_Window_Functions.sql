select count(*) from job_postings_fact;

--count rows- WIndow Function
SELECT
    job_id,
    count(*) OVER ()
FROM
    job_postings_fact;

SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    AVG(salary_hour_avg) OVER(
        partition by  job_title_short,company_id
    ) AS avg_hourly_by_title
FROM job_postings_fact
where salary_hour_avg is not null
order by random()
limit 10;

---orderby
SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    RANK() OVER(
        order by salary_hour_avg DESC
    ) AS rank_hourly_salary
FROM job_postings_fact
where salary_hour_avg IS NOT NULL
--where salary_hour_avg is not null
--order by random()
limit 10;

--orderby and partition by
SELECT
    job_posted_date,
    job_title_short,
    salary_hour_avg,
    AVG(salary_hour_avg) OVER (
        partition by job_title_short
        order by job_posted_date
    ) AS running_avg_hourly_by_title
from job_postings_fact
where salary_hour_avg IS NOT NULL AND
    job_title_short = 'Data Engineer'
order  by  job_title_short,
           job_posted_date
limit 10;

--ranking
SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    RANK() OVER(
        partition by job_title_short
        order by salary_hour_avg DESC
    ) AS rank_hourly_salary
FROM job_postings_fact
where salary_hour_avg IS NOT NULL
order by job_title_short,
         salary_hour_avg DESC
limit 10;

SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    RANK() OVER(
        partition by job_title_short
        order by salary_hour_avg DESC
    ) AS rank_hourly_salary
FROM job_postings_fact
where salary_hour_avg IS NOT NULL
order by
         salary_hour_avg DESC,
         job_title_short
limit 10;

--aggregaations functions
SELECT
    job_posted_date,
    job_title_short,
    salary_hour_avg,
    Sum(salary_hour_avg) OVER (
        partition by job_title_short
        order by job_posted_date
    ) AS running_avg_hourly_by_title
from job_postings_fact
where salary_hour_avg IS NOT NULL AND
    job_title_short = 'Data Engineer'
order  by  job_title_short,
           job_posted_date
limit 10;

--Rankinng function;; RANK() VS DENSE_RANK
SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    DENSE_RANK() OVER(
        order by salary_hour_avg DESC
    ) AS rank_hourly_salary
FROM job_postings_fact
where salary_hour_avg IS NOT NULL
order by
         salary_hour_avg DESC
limit 40;

--ROW_NUMBER() - providing a new job_id
select 
    *,
    row_number()  over (
        order by job_posted_date
    )
from job_postings_fact
order by job_posted_date
limit 20;

SELECT
    job_id,
    job_title_short,
    company_id,
    salary_hour_avg,
    row_number() OVER(
        order by salary_hour_avg DESC
    ) AS rank_hourly_salary
FROM job_postings_fact
where salary_hour_avg IS NOT NULL
order by
         salary_hour_avg DESC,
         rank_hourly_salary
limit 40;

--Lag() - time based Comparison of company yearly salary
SELECT
    job_id,
    company_id,
    job_title,
    job_title_short,
    job_posted_date,
    salary_year_avg,
    lag(salary_year_avg) over (
        partition by company_id,
        order by job_posted_date
    ) AS previous_posting_salary,
    salary_year_avg - previous_posting_salary
FROM
    job_postings_fact
where salary_year_avg is NOT NULL
order by company_id, job_posted_date
limit 50; 

SELECT
    job_id,
    company_id,
    job_title,
    job_title_short,
    job_posted_date,
    salary_year_avg,
    LEAD(salary_year_avg) over (
        partition by company_id,
        order by job_posted_date
    ) AS next_posting_salary,
    salary_year_avg - next_posting_salary
FROM
    job_postings_fact
where salary_year_avg is NOT NULL
order by company_id, job_posted_date
limit 50; 