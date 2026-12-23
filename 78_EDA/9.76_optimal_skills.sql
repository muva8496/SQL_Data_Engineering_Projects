/*
Question:what are the most optimal skills for data engineers-balancing both demand and salary?
- Create a ranking column that combines demand count and median salary to identify the most valuable skills
- Focus only on remote Data Engineer positions with specified annual salaries
- Why??
    This approach highlights skills that balance market demand and financial reward.
    It weighs core skills apppropriately ,rather than letting rare ,outlier skills distort the results.
*/

SELECT
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    COUNT(jpf.salary_year_avg) as corrected_demand_count,
    ROUND(LN(COUNT(jpf.salary_year_avg)), 1) as ln_demand_count,
    ROUND((MEDIAN(jpf.salary_year_avg) * LN(COUNT(jpf.salary_year_avg)))/1000_000, 2)  as optimal_score
FROM job_postings_fact as jpf
INNER JOIN skills_job_dim as sjd
    on jpf.job_id = sjd.job_id
INNER JOIN skills_dim as sd 
    on sjd.skill_id = sd.skill_id
where jpf.job_title_short = 'Data Engineer'
    and jpf.job_work_from_home= True
group by sd.skills
HAVING COUNT(jpf.salary_year_avg) > 100
order by  optimal_score DESC
limit 25;  

/*
Insights from the final table (remote Data Engineer postings with a listed salary, 100+ postings per skill)

Pay is flat for most skills. 21 of the 25 skills have medians between $128K and $140K. Only four rise above that: terraform ($184K), kubernetes ($150.5K), airflow ($150K) and kafka ($145K). The skills that pay extra are about infrastructure, orchestration and streaming, not languages or query tools.
Python and SQL are the entry ticket, not the premium. Together they account for about 27% of all skill mentions in the table (2,261 of 8,291). Their medians ($135K and $130K) are about average, because nearly every candidate has them, so they differentiate you less.
Terraform is the outlier. Its median is $49K above the typical $135K, and 193 salaried postings is a decent sample. It is also the clearest case of the log scoring working: on raw demand it ranked 11th, and with the log it ranks 1st.
The log shifted the middle of the ranking. Airflow rose from 7th to 5th, and kafka and kubernetes moved up as well. Azure fell from 5th to 9th, and spark from 4th to 6th. Azure has plenty of demand (475) but the lowest median in the table ($128K).
AWS leads the clouds on both counts. It has 783 postings at $137K, compared with Azure at 475 and $128K, and GCP at 196 and $136K. Among the warehouses, Snowflake leads on demand (438) over redshift (274), databricks (266) and bigquery (123), with very similar pay across all four.
The salary differences between the 21 clustered skills are small. Six skills share a median of exactly $135,000, which suggests that many postings round to the same figures. A gap like $128K vs $135K is within what noise and seniority mix could produce, so I wouldn't build conclusions on it.
Part of the premium is probably seniority, not the skill itself. A posting lists several skills, and terraform, kubernetes and kafka tend to appear in senior or platform-heavy roles. Learning terraform alone may not raise your pay by $49K. It is more a marker of the jobs that pay that much.
┌────────────┬───────────────┬────────────────────────┬─────────────────┬───────────────┐
│   skills   │ median_salary │ corrected_demand_count │ ln_demand_count │ optimal_score │
│  varchar   │    double     │         int64          │     double      │    double     │
├────────────┼───────────────┼────────────────────────┼─────────────────┼───────────────┤
│ terraform  │      184000.0 │                    193 │             5.3 │          0.97 │
│ python     │      135000.0 │                   1133 │             7.0 │          0.95 │
│ sql        │      130000.0 │                   1128 │             7.0 │          0.91 │
│ aws        │      137320.0 │                    783 │             6.7 │          0.91 │
│ airflow    │      150000.0 │                    386 │             6.0 │          0.89 │
│ spark      │      140000.0 │                    503 │             6.2 │          0.87 │
│ kafka      │      145000.0 │                    292 │             5.7 │          0.82 │
│ snowflake  │      135500.0 │                    438 │             6.1 │          0.82 │
│ azure      │      128000.0 │                    475 │             6.2 │          0.79 │
│ java       │      135000.0 │                    303 │             5.7 │          0.77 │
│ scala      │      137290.0 │                    247 │             5.5 │          0.76 │
│ kubernetes │      150500.0 │                    147 │             5.0 │          0.75 │
│ git        │      140000.0 │                    208 │             5.3 │          0.75 │
│ databricks │      132750.0 │                    266 │             5.6 │          0.74 │
│ redshift   │      130000.0 │                    274 │             5.6 │          0.73 │
│ gcp        │      136000.0 │                    196 │             5.3 │          0.72 │
│ nosql      │      134415.0 │                    193 │             5.3 │          0.71 │
│ hadoop     │      135000.0 │                    198 │             5.3 │          0.71 │
│ pyspark    │      140000.0 │                    152 │             5.0 │           0.7 │
│ mongodb    │      135750.0 │                    136 │             4.9 │          0.67 │
│ docker     │      135000.0 │                    144 │             5.0 │          0.67 │
│ go         │      140000.0 │                    113 │             4.7 │          0.66 │
│ r          │      134775.0 │                    133 │             4.9 │          0.66 │
│ github     │      135000.0 │                    127 │             4.8 │          0.65 │
│ bigquery   │      135000.0 │                    123 │             4.8 │          0.65 │
└────────────┴───────────────┴────────────────────────┴─────────────────┴───────────────┘
  25 rows                                                                     5 columns
*/