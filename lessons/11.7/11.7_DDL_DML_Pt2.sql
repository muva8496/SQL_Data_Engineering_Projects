--.read lessons/11.7/11.7_DDL_DML_Pt2.sql

create or  replace table staging.job_postings_flat AS
select 
    jpf.*,
    cd.*
from data_jobs.job_postings_fact as jpf
left join data_jobs.company_dim as cd   
    on jpf.company_id = cd.company_id;

select *
from staging.job_postings_flat
limit 10;

select count(*)
from staging.job_postings_flat;

select *
from staging.job_postings_flat as jpf
join tableflip.staging.priority_roles AS r  
    on jpf.job_title_short = r.role_name;

create or replace  view staging.priority_jobs_flat_view AS
select *
from staging.job_postings_flat as jpf
join tableflip.staging.priority_roles AS r  
    on jpf.job_title_short = r.role_name
where r.priority_lvl = 1;

select
    job_title_short,
    count(*) AS job_count
from staging.priority_jobs_flat_view
group by job_title_short
order by job_count DESC;

create temporary table senoir_jobs_flat_temp AS
select *
from staging.priority_jobs_flat_view
where job_title_short = 'Senior Data Engineer';

select
    job_title_short,
    count(*) AS job_count
from senoir_jobs_flat_temp
group by job_title_short
order by job_count DESC;

select count(*) from staging.job_postings_flat;
select count(*) from staging.priority_jobs_flat_view;
select  count(*) from senoir_jobs_flat_temp;

delete from staging.job_postings_flat
where job_posted_date < '2024-01-01';


truncate table staging.job_postings_flat;

insert into staging.job_postings_flat
    select 
    jpf.*,
    cd.*
from data_jobs.job_postings_fact as jpf
left join data_jobs.company_dim as cd   
    on jpf.company_id = cd.company_id
where job_posted_date >= '2024-01-01';

select count(*) from staging.job_postings_flat;
select count(*) from staging.priority_jobs_flat_view;
select  count(*) from senoir_jobs_flat_temp;