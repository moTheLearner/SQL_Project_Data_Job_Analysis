SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date::DATE AS date
FROM job_postings_fact
limit 5;

SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date AT TIME ZONE 'UTC' AS date_time,
    EXTRACT (MONTH from job_posted_date)::INTEGER as month
FROM job_postings_fact
WHERE EXTRACT(MONTH FROM job_posted_date) = 7
limit 5;


SELECT
    COUNT(job_id),
    EXTRACT (MONTH from job_posted_date)::INTEGER as month 
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY COUNT(job_id) asc;

SELECT 
    COUNT(job_id) AS number_of_jobs,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY location_category;

SELECT 
    job_id, job_location
FROM job_postings_fact
WHERE job_location LIKE '%Seattle%';

SELECT *
FROM job_postings_fact
LIMIT 5;

SELECT 
    job_id, salary_year_avg,
    CASE    
        WHEN salary_year_avg > 70000 AND salary_year_avg < 100000 THEN 'In-Range'
        WHEN salary_year_avg > 100000 THEN 'Desired'
        ELSE 'Maybe'
    END AS job_salary
FROM job_postings_fact
WHERE salary_year_avg IS NOT Null AND job_title_short = 'Data Analyst';

--Temporary Tables
SELECT *
FROM (
    SELECT * 
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) AS january_jobs;

WITH jan_jobs AS (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 2
)

SELECT *
FROM jan_jobs
WHERE job_location = 'New York, NY';


WITH cleaned AS (
    SELECT *,
        CASE
            WHEN salary_year_avg >= 100000 THEN 'High'
            WHEN salary_year_avg >= 70000  THEN 'Mid'
            ELSE 'Low'
        END AS salary_bucket
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL AND job_title_short = 'Data Analyst'
)

SELECT 
    COUNT(job_id) AS number_of_jobs,
    salary_bucket
FROM cleaned
GROUP BY salary_bucket
ORDER BY number_of_jobs asc;


SELECT 
    company_id,
    name AS company_name
FROM company_dim
WHERE company_id IN (
    SELECT  
        company_id
    FROM job_postings_fact
    WHERE job_no_degree_mention =  true AND job_title_short = 'Data Analyst' 
)

--company_dim has company_name
--share company_id


WITH company_job_count AS (
    SELECT 
        company_id, COUNT(*) AS total_jobs
    FROM job_postings_fact
    GROUP BY company_id
)

SELECT name, total_jobs
FROM company_dim
LEFT JOIN company_job_count ON company_job_count.company_id = company_dim.company_id





--How many job postings does each company name have?

SELECT
    company_id, COUNT(*)
FROM job_postings_fact
GROUP BY company_id

WITH job_count AS(
    SELECT
    company_id, COUNT(*) AS number_of_jobs
    FROM job_postings_fact
    GROUP BY company_id
)

SELECT 
    job_count.company_id, company_dim.name, job_count.number_of_jobs
FROM company_dim
LEFT JOIN job_count ON job_count.company_id = company_dim.company_id
ORDER BY job_count.number_of_jobs DESC;

WITH job_count AS(
    SELECT 
    company_id, COUNT(*) AS number_of_jobs,
    CASE 
        WHEN COUNT(*) < 10 THEN 'Small'
        WHEN COUNT(*) < 50 THEN 'Medium'
        ELSE 'Large'
    END AS company_size
    FROM job_postings_fact
    GROUP BY company_id
)

SELECT 
    job_count.company_id, job_count.number_of_jobs, company_dim.name, job_count.company_size
FROM job_count
LEFT JOIN company_dim ON job_count.company_id = company_dim.company_id
ORDER BY job_count.number_of_jobs DESC;


SELECT *
FROM skills_dim
limit 5;

SELECT *
FROM job_postings_fact
WHERE job_location = 'Anywhere'
Limit 5;

SELECT *
FROM skills_job_dim
limit 5;

WITH jobs AS (
    SELECT *
    FROM job_postings_fact
    WHERE job_location = 'Anywhere'
)

SELECT     
    skills_job_dim.skill_id, skills_dim.skills, COUNT(DISTINCT jobs.job_id) AS number_of_jobs
FROM jobs
LEFT JOIN skills_job_dim
ON skills_job_dim.job_id = jobs.job_id
LEFT JOIN skills_dim
ON skills_dim.skill_id = skills_job_dim.skill_id
WHERE skills_job_dim.skill_id IS NOT NULL 
    AND jobs.job_title_short = 'Data Analyst'
GROUP BY skills_job_dim.skill_id, skills_dim.skills
ORDER BY number_of_jobs DESC;

SELECT *
FROM skills_dim
LIMIT 5;


