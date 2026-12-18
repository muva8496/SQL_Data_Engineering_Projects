/*
Find the top 10 companies for posting jobs
they must have >3000 postings
*/

select
    cd.name as company_name,
    count(jpf.*) AS posting_count
from job_postings_fact as jpf
left join company_dim as cd  
    on jpf.company_id = cd.company_id
where jpf.job_country = 'United States'
group by cd.name
having COUNT(jpf.job_id) > 3000
order by posting_count DESC;

EXPLAIN
select
    cd.name as company_name,
    count(jpf.*) AS posting_count
from job_postings_fact as jpf
left join company_dim as cd  
    on jpf.company_id = cd.company_id
where jpf.job_country = 'United States'
group by cd.name
having COUNT(jpf.job_id) > 3000
order by posting_count DESC;

EXPLAIN ANALYZE
select
    cd.name as company_name,
    count(jpf.*) AS posting_count
from job_postings_fact as jpf
left join company_dim as cd  
    on jpf.company_id = cd.company_id
where jpf.job_country = 'United States'
group by cd.name
having COUNT(jpf.job_id) > 3000
order by posting_count DESC;

