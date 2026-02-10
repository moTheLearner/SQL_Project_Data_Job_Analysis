SELECT *
FROM january_jobs
LIMIT 5;

SELECT 
    job_title_short,company_id, job_location, salary_year_avg
FROM january_jobs
WHERE salary_year_avg IS NOT NULL

UNION 

SELECT 
    job_title_short,company_id, job_location, salary_year_avg
FROM febuary_jobs
WHERE salary_year_avg IS NOT NULL

UNION

SELECT 
    job_title_short,company_id, job_location, salary_year_avg
FROM march_jobs
WHERE salary_year_avg IS NOT NULL


WITH first_quarter_jobs AS (
    SELECT 
        job_title_short,company_id, job_location, salary_year_avg
    FROM january_jobs
    WHERE salary_year_avg IS NOT NULL

    UNION 

    SELECT 
        job_title_short,company_id, job_location, salary_year_avg
    FROM febuary_jobs
    WHERE salary_year_avg IS NOT NULL

    UNION

    SELECT 
        job_title_short,company_id, job_location, salary_year_avg
    FROM march_jobs
    WHERE salary_year_avg IS NOT NULL
)

SELECT job_title_short, company_id, job_location, salary_year_avg
FROM first_quarter_jobs
WHERE salary_year_avg > 70000
LIMIT 5;
