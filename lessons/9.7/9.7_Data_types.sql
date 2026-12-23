-- Select rows from a Table or View 'TableOrViewName' in schema 'SchemaName'
SELECT
    table_name,
    column_name,
    data_type
from information_schema.columns  
where table_name = 'job_postings_fact';

describe job_postings_fact;

DESCRIBE
SELECT
    job_title_short,
    salary_year_avg
FROM 
    job_postings_fact;

SELECT CAST(123 AS VARCHAR);

SELECT  
    CAST(job_id AS VARCHAR) ||'-' || CAST(company_id AS VARCHAR), --"more" unique identifier
    CAST(company_id AS VARCHAR),
    CAST(job_work_from_home AS INT) AS job_work_from_home, --from boolean to numeric value
    CAST(job_posted_date AS DATE) AS job_posted_date, -- from timestamp to date only
    CAST(salary_year_avg AS DECIMAL(10, 0)) AS avg_salary -- from double to no decimal places
FROM
    job_postings_fact
WHERE salary_year_avg IS NOT NULL
limit 10; 

SELECT  
    job_id :: VARCHAR ||'-' || company_id :: VARCHAR AS unique_id, --"more" unique identifier
    job_work_from_home :: INT AS job_work_from_home, --from boolean to numeric value
    job_posted_date :: DATE AS job_posted_date, -- from timestamp to date only
    salary_year_avg :: DECIMAL(10, 0) AS avg_salary -- from double to no decimal places
FROM
    job_postings_fact
WHERE salary_year_avg IS NOT NULL
limit 10;