-- Create temp table
CREATE OR REPLACE TEMP TABLE src_priority_jobs AS
SELECT
    jpf.job_id,
    jpf.job_title_short,
    cd.name AS company_name,
    jpf.job_posted_date,
    jpf.salary_year_avg,
    r.priority_lvl,
    CURRENT_TIMESTAMP AS updated_at
FROM data_jobs.job_postings_fact AS jpf
LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id
INNER JOIN staging.priority_roles AS r
    ON jpf.job_title_short = r.role_name;

-- --UPDATE statement
-- UPDATE main.priority_jobs_snapshot AS tgt 
-- SET
--     priority_lvl = src.priority_lvl,
--     updated_at = src.updated_at
-- from src_priority_jobs AS src  
-- where tgt.job_id = src.job_id
--     and tgt.priority_lvl IS DISTINCT FROM  src.priority_lvl;

-- --INSERT statement
-- INSERT into main.priority_jobs_snapshot (
--     job_id,
--     job_title_short,
--     company_name,
--     job_posted_date,
--     salary_year_avg,
--     priority_lvl,
--     updated_at,
-- )
-- SELECT
--     src.job_id,
--     src.job_title_short,
--     src.company_name,
--     src.job_posted_date,
--     src.salary_year_avg,
--     src.priority_lvl,
--     src.updated_at
-- from src_priority_jobs as src
-- where not exists (
--     select 1
--     from main.priority_jobs_snapshot as tgt  
--     where tgt.job_id = src.job_id
-- );

-- --DELETE statement
-- DELETE from main.priority_jobs_snapshot AS tgt 
-- where not exists (
--     select 1
--     from src_priority_jobs as src   
--     where src.job_id = tgt.job_id
-- );

--MERGE INTO
merge into main.priority_jobs_snapshot as tgt 
using src_priority_jobs as src  
on tgt.job_id = src.job_id

when matched and tgt.priority_lvl is distinct from src.priority_lvl  THEN
    update SET 
        priority_lvl = src.priority_lvl,
        updated_at = src.updated_at

when not matched THEN
    INSERT  (
        job_id,
        job_title_short,
        company_name,
        job_posted_date,
        salary_year_avg,
        priority_lvl,
        updated_at,
    )
    values (
        src.job_id,
        src.job_title_short,
        src.company_name,
        src.job_posted_date,
        src.salary_year_avg,
        src.priority_lvl,
        src.updated_at
    )

when not matched by source then delete; 
-- Final Check Query
SELECT
    job_title_short,
    COUNT(*)             AS job_count,
    MIN(priority_lvl)    AS priority_lvl,
    MIN(updated_at)      AS updated_at
FROM priority_jobs_snapshot
GROUP BY job_title_short
ORDER BY job_count DESC;
