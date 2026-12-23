-- Bucket Salaries
-- < 25 = 'Low'
-- 25-50 = 'Median'
-- > 50 = 'High'

SELECT
     job_title_short,
     salary_hour_avg,
     CASE
         when salary_hour_avg < 25 then 'low'
         when salary_hour_avg < 50 then 'Medium'
         else 'High'
    END AS salary_category
from job_postings_fact
where salary_hour_avg IS NOT NULL
limit 10;

-- Handling Missing Data (Nulls)
-- Filter NULL salary values

SELECT
     job_title_short,
     salary_hour_avg,
     CASE
         when salary_hour_avg IS NULL THEN 'Missing'
         when salary_hour_avg < 25 then 'low'
         when salary_hour_avg < 50 then 'Medium'
         else 'High'
    END AS salary_category
from job_postings_fact
limit 10;

--categorizing Categorical Values
-- Classify the 'job-title' column :
    -- 'Data Analyst'
    -- 'Data Engineer'
    -- 'Data Scientist'

select job_title, job_title_short
from job_postings_fact
limit 20;

SELECT
    job_title,
    CASE
        when job_title like '%Data%' AND job_title like '%Analyst%' THEN 'Data Analyst'
        when job_title like '%Data%' AND job_title like '%Engineer%' THEN 'Data Engineer'
        when job_title like '%Data%' AND job_title like '%Scientist%' THEN 'Data Scientist'
        else 'Other'
    END AS job_title_category,
    job_title_short
from job_postings_fact
order by RANDOM()
limit 20;

-- Conditional Aggregation
-- Calculate median salaries for Different Buckets
    --< $100k
    -->= &100k

SELECT
    job_title_short,
    count(*) as total_postings,
    median(
        CASE 
            when salary_year_avg < 100_000 then salary_year_avg
        END
    ) AS median_low_salary,
    Median(
        CASE
            when salary_year_avg >= 100_000 then salary_year_avg
        END
    ) as median_high_salary
from job_postings_fact
where salary_year_avg IS NOT NULL
group by job_title_short;
limit 10;

-- Final Example: Conditional calculation
-- Compute a standardized_salary using yearly salary and adjusted hourly salary (e.g 2000 hours/year)
-- Categorize salaries into tiers of:
        --< 75K 'low'
        -- 75k- 150k 'Medium'
        -- 158k 'High'

with salaries as (
    select 
        job_title_short,
        salary_hour_avg,
        salary_year_avg,
        CASE
            WHEN salary_year_avg IS NOT NULL THEN salary_year_avg
            WHEN salary_hour_avg IS NOT NULL THEN salary_hour_avg * 2080
        END AS standardized_salary
    FROM 
        job_postings_fact
    WHERE salary_year_avg IS NOT NULL OR  salary_hour_avg IS NOT NULL
),

select 
    *,
    CASE
        when standardized_salary < 75_000 then 'low'
        when standardized_salary < 150_000 then 'Medium'
        else 'high'
    END AS salary_bucket
from salaries
order by standardized_salary DESC
limit 10;