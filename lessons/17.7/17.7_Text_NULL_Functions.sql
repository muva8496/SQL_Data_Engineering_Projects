select substring('sql', 2, 2);

select CONCAT 'sql' || '-' ||'Functions';

select regexp_replace('data.nerd@gmail.com', '^.*(@)', '\1');

with title_Lower AS(
    SELECT
        job_title,
        LOWER(trim(job_title)) AS job_title_clean
    from job_postings_fact
)
SELECT
    job_title,
    CASE
        when job_title LIKE '%data%'
            and job_title like '%analysis%' THEN 'Data Analyst'
        when job_title like '%data%'
            and job_title like '%scientist%' THEN 'Data Scientist'
        when job_title like '%data' 
            and job_title like 'engineers' THEN 'Data Engineer'
        else 'Other'
    END AS job_title_category
from title_lower
order by RANDOM()
LIMIT 30;

select
    NULLIF(salary_year_avg,0),
    NULLIF(salary_hour_avg,0)
from  job_postings_fact
where salary_hour_avg IS NOT NULL OR salary_year_avg IS NOT NULL
limit 10;

--coalesce
SELECT
    salary_year_avg,
    salary_hour_avg,
    COALESCE(salary_year_avg, salary_hour_avg * 2080)
from job_postings_fact
where salary_hour_avg IS NOT NULL OR salary_year_avg IS NOT NULL
limit 10;

--final exampl  coalesce
SELECT
    job_title_short,
    salary_year_avg,
    salary_hour_avg,
    coalesce(salary_year_avg, salary_hour_avg * 2080) AS standardized_salary,
    CASE 
        WHEN coalesce(salary_year_avg, salary_hour_avg * 2080) is null then 'missing'
        WHEN coalesce(salary_year_avg, salary_hour_avg * 2080) < 75000 then 'low'
        WHEN coalesce(salary_year_avg, salary_hour_avg * 2080) < 150000 then 'Mid'
        ELSE 'high'
    END AS salary_budget
from job_postings_fact
order by standardized_salary DESC;
