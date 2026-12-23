select 
    job_posted_date,
    job_posted_date::DATE as date,
    job_posted_date::TIME as time,
    job_posted_date::TIMESTAMP AS timestamp,
    job_posted_date::TIMESTAMPTZ AS timestampz
from job_postings_fact
limit 10;


SELECT
    job_posted_date,
    EXTRACT(YEAR FROM job_posted_date) AS job_posted_year
FROM job_postings_fact;

SELECT
    job_posted_date,
    EXTRACT(YEAR FROM job_posted_date) AS job_posted_year,
    EXTRACT(MONTH FROM job_posted_date) AS job_posted_month,
    EXTRACT(DAY from job_posted_date) AS job_posted_day
FROM job_postings_fact
limit 10;

SELECT
    EXTRACT(YEAR FROM job_posted_date) AS job_posted_year,
    EXTRACT(MONTH FROM job_posted_date) AS job_posted_month,
    COUNT(job_id) AS job_count
FROM job_postings_fact
where job_title_short = 'Data Engineer'
group by 
    job_posted_year,
    job_posted_month
ORDER BY
   job_posted_year,
   job_posted_month ;

SELECT
    job_posted_date,
    DATE_TRUNC('month' , job_posted_date) AS  job_posted_month
from job_postings_fact
order by random()
limit 10;

SELECT
    job_posted_date,
    DATE_TRUNC('year' , job_posted_date) AS truncated_year,
    DATE_TRUNC('quarter' , job_posted_date) AS truncated_quarter,
    DATE_TRUNC('month', job_posted_date) AS truncated_month,
    DATE_TRUNC('week', job_posted_date) AS  truncated_week,
    DATE_TRUNC('day', job_posted_date) AS truncated_day,
    DATE_TRUNC('hour', job_posted_date) AS truncated_hour
from job_postings_fact
order by random() 
limit 10;

SELECT
    
    DATE_TRUNC('month', job_posted_date) AS job_posted_month,
    COUNT(job_id) AS job_count
FROM job_postings_fact
where job_title_short = 'Data Engineer' AND 
    extract(year from job_posted_date) = 2024
group by 
    job_posted_month
ORDER BY
   job_posted_month;

select

    '2026-01-01 00:00:00+00'::TIMESTAMPTZ;

select
    job_title_short,
    job_location,
    '2026-01-01 00:00:00+00'::TIMESTAMPTZ AT TIME ZONE 'EAT';

SELECT
    job_title_short,
    job_location,
    job_posted_date AT TIME ZONE 'UTC' AT  TIME ZONE 'EST'
FROM
    job_postings_fact
where job_location LIKE 'New York, NY';

SELECT
    EXTRACT(hour from job_posted_date at  time zone 'UTC' AT TIME ZONE 'EST') AS job_posted_hour,
    count(job_id)
FROM
    job_postings_fact
where job_location LIKE 'New York, NY'
GROUP BY
    EXTRACT(hour from job_posted_date at  time zone 'UTC' AT TIME ZONE 'EST')
order by  job_posted_hour;