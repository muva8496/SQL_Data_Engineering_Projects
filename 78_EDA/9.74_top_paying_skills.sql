/*
Question:What are the highest-paying skills for data engineers?
- Calculate the median salary for each skill required in data engineer positions
- Focus on remote positions with specifiec salaries
- Include skill frequency to identify both salary and demand
- Why?
     Help identify which skills command the highest compensation while also showing how common those skilss are, proviing a more complete picture for skill development priorities
     The median is used instead of average to reduce impact of outliers.
*/

SELECT
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    COUNT(jpf.*) as demand_count
FROM job_postings_fact as jpf
INNER JOIN skills_job_dim as sjd
    on jpf.job_id = sjd.job_id
INNER JOIN skills_dim as sd 
    on sjd.skill_id = sd.skill_id
where jpf.job_title_short = 'Data Engineer'
    and jpf.job_work_from_home= True
group by sd.skills
having COUNT(jpf.*) > 100
order by  median_salary DESC
limit 25;

/*
Insights

Rust pays the most but is the rarest. At $210K it leads by $26K, but it has only 232 postings, so it is a niche premium skill.
Terraform is the best mix of pay and demand. It pays $184K with 3,248 postings, about 14 times as many as rust. Infrastructure-as-code skills seem to carry a strong premium and a real job market.
Some entries are sample-size noise. Zoom has 127 postings and fastapi 204, so a handful of salary listings can swing their medians. GDPR and zoom aren't really technical skills, and they probably appear because of a few unusual postings.
High demand does not mean top pay. In your 25 rows, airflow has the most postings (9,996) at $150K, and kubernetes has 4,202 at $150.5K. Neither makes the top 10, but both have far more openings than the highest-paid skills, which matters if you're targeting data engineering roles.
There is a cluster of modern backend and infrastructure tools. Terraform, golang, spring, graphql and fastapi all sit between $157K and $184K, which suggests the market pays most for engineering-heavy skills.

Caveats: median salary only counts postings that list a salary, so the figures are skewed towards employers that publish pay. The ties at $184,000 and $150,000 also suggest a lot of postings round to the same numbers.
┌────────────┬───────────────┬──────────────┐
│   skills   │ median_salary │ demand_count │
│  varchar   │    double     │    int64     │
├────────────┼───────────────┼──────────────┤
│ rust       │      210000.0 │          232 │
│ terraform  │      184000.0 │         3248 │
│ golang     │      184000.0 │          912 │
│ spring     │      175500.0 │          364 │
│ neo4j      │      170000.0 │          277 │
│ gdpr       │      169616.0 │          582 │
│ zoom       │      168438.0 │          127 │
│ graphql    │      167500.0 │          445 │
│ mongo      │      162250.0 │          265 │
│ fastapi    │      157500.0 │          204 │
│ django     │      155000.0 │          265 │
│ bitbucket  │      155000.0 │          478 │
│ crystal    │      154224.0 │          129 │
│ c          │      151500.0 │          444 │
│ atlassian  │      151500.0 │          249 │
│ typescript │      151000.0 │          388 │
│ kubernetes │      150500.0 │         4202 │
│ ruby       │      150000.0 │          736 │
│ css        │      150000.0 │          262 │
│ airflow    │      150000.0 │         9996 │
│ node       │      150000.0 │          179 │
│ redis      │      149000.0 │          605 │
│ vmware     │      148798.0 │          136 │
│ ansible    │      148798.0 │          475 │
│ jupyter    │      147500.0 │          400 │
└────────────┴───────────────┴──────────────┘
*/