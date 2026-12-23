/*
What are the most in-demand skills for data engineers?
- Identify the top 10 in-demand skills for data engineers
- Focus on remote job postings
- Why?
    Retrives the top 10 skills with the highest demand in the remote job market,
    providing insights into the most valuable skills for data engineers seeking remote work.
*/

SELECT
    sd.skills,
    COUNT(jpf.*) as demand_count
FROM job_postings_fact as jpf
INNER JOIN skills_job_dim as sjd
    on jpf.job_id = sjd.job_id
INNER JOIN skills_dim as sd 
    on sjd.skill_id = sd.skill_id
where jpf.job_title_short = 'Data Engineer'
     and jpf.job_work_from_home= True
group by sd.skills
order by  demand_count DESC
limit 10;

/*
Python and SQL are by far the most indemand skills ,with around 20,000 job postings each.
Cloud platforms round out the top skills,with AWS leading at -18,000 postings,followed by Azure at -14,000.
Apache Spark completes  the top 5 with nearly 13,000 postings,highlighting importance of big data processing skill

Key takeaways:
-SQL and Python remain foundational skills for data engineers
-Cloud platforms AWS, Azure) are critical for ,modern data engineering
-Big data tools like Spark continue to be higly valued.
-Data pipeline tools(Airflow,Snowflake, Datbricks) show growing demand
-Java and GCP round out the top 10 most requested skills.


┌────────────┬──────────────┐
│   skills   │ demand_count │
│  varchar   │    int64     │
├────────────┼──────────────┤
│ sql        │        29221 │
│ python     │        28776 │
│ aws        │        17823 │
│ azure      │        14143 │
│ spark      │        12799 │
│ airflow    │         9996 │
│ snowflake  │         8639 │
│ databricks │         8183 │
│ java       │         7267 │
│ gcp        │         6446 │
└────────────┴──────────────┘
  10 rows         2 columns
*/