--Array Intro
select ['python', 'sql', 'r'];

with skills as (
select 'python'  AS skill
union ALL
select 'sql'
UNION ALL
select 'r'
),skills_array as (
select array_agg(skill) AS skills
from skills
)
select
    skills[1] AS first_skill,
    skills[2] AS second_skill,
    skills[3] as third_skill
from skills_array;

with skills as (
select 'python'  AS skill
union ALL
select 'sql'
UNION ALL
select 'r'
),skills_array as (
select array_agg(skill order by skill) AS skills
from skills
)
select
    skills[1] AS first_skill,
    skills[2] AS second_skill,
    skills[3] as third_skill
from skills_array;

-- struct
select {skill: 'python' , type: 'programming'} AS skill_struct;

with skill_struct AS  (
SELECT
    struct_pack(
        skill:= 'python',
        type:= 'programming'
    ) as s
)
select 
    s.skill,
    s.type
from skill_struct;

with skill_table AS (
    select 'python'  AS skill, 'programming' AS type
    union ALL
    select 'sql', 'query_language'
    UNION ALL
    select 'r', 'programming'
)
select
    struct_pack(
        skill := skill,
        type  := type
    )
from skill_table;

--Array of structs
select [
    {skill:'python', type:'programming'},
    {skill:'sql', type:'query_language'}
]AS skills_array_of_structs;

with skill_table AS (
    select 'python'  AS skill, 'programming' AS type
    union ALL
    select 'sql', 'query_language'
    UNION ALL
    select 'r', 'programming'
), skills_array_struct AS (
    select
        ARRAY_AGG(
            struct_pack(
                skill := skill,
                type  := type
            )
        ) AS array_struct
    from skill_table
)
SELECT
    array_struct[1].skill,
    array_struct[2].type,
    array_struct[3]
from skills_array_struct;

--map/object/dictionary
with skill_map AS (
select map{'skill' : 'python', 'type':'programming'} AS skill_type
)
SELECT
    skill_type['skill'],
    skill_type['type']
from skill_map;

--json
WITH raw_json AS (
    SELECT
    '[ 
    {"skill":"Python", "type":"programming"},
    {"skill":"SQL", "type":"query_langauage"},
    {"skill":"r", "type":"programming"}
    ]'::JSON AS skills_json
)
SELECT
    array_agg(
      struct_pack(
        skill := json_extract_string(e.value, '$.skill'),
        type  := json_extract_string(e.value, '$.type')
      )
        order by json_extract_string(e.value, '$.skill')
    ) AS skills
FROM raw_json, json_each(skills_json) AS e;

--Array - Final Example
--Build a flat skill table for co-workers to access job titles, salary info, and skills in one table
create or replace temp table job_skills_array as
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg,
    ARRAY_AGG(sd.skills) AS skills_array

from job_postings_fact AS jpf
left join skills_job_dim AS sjd
    on jpf.job_id = sjd.job_id
left join skills_dim AS sd 
    on sd.skill_id = sjd.skill_id
group by all;

select *
from job_skills_array;                  

-- From the perspective of a Data Analyst, analyze the median salary per skill
with flat_skills AS (
    SELECT
        job_id,
        job_title_short,
        salary_year_avg,
        unnest(skills_array) AS skill
    FROM
        job_skills_array

)
select 
    skill,
    MEDIAN(salary_year_avg) AS median_salary
from flat_skills
group by skill
order by median_salary DESC;

--Array of Structs - Final Example
-- Build a flat skill  & type table for co workers to access job titles,salary info, skills , and type into one table
create or replace temp table job_skills_array_struct as
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg,
    ARRAY_AGG(
        STRUCT_PACK(
            skill_type := sd.type,
            skill_name := sd.skills
        )
    ) AS skills_type
from job_postings_fact AS jpf
left join skills_job_dim AS sjd
    on jpf.job_id = sjd.job_id
left join skills_dim AS sd 
    on sd.skill_id = sjd.skill_id
group by all;

--From the perpective of a Data ANalysts. analayze the median salary per type of skill
with flat_skills AS (
    SELECT
        job_id,
        job_title_short,
        salary_year_avg,
        unnest(skills_type).skill_type AS skill_type,
        unnest(skills_type).skill_name as skill_name
    from job_skills_array_struct
)
SELECT
    skill_type,
    median(salary_year_avg) AS median_salary
from flat_skills
group by skill_type
order by median_salary DESC;