CREATE VIEW v_data_jobs_clean AS
SELECT
  p.job_id,
  CAST(CAST(NULLIF(p.company_id,'') AS REAL) AS INTEGER) AS company_id,
  c.name AS company_name,
  p.title AS Original_Title,

  CASE
    WHEN LOWER(p.title) LIKE '%data engineer%'
      OR LOWER(p.title) LIKE '%analytics engineer%'
      OR LOWER(p.title) LIKE '%data architect%'  THEN 'Data Engineering'
    WHEN LOWER(p.title) LIKE '%data scientist%'
      OR LOWER(p.title) LIKE '%machine learning engineer%' THEN 'Data Science'
    ELSE 'Data Analytics'
  END AS Role_Category,

  NULLIF(p.location,'') AS location,
  NULLIF(p.formatted_experience_level,'') AS Experience_Level,
  CASE WHEN p.remote_allowed IN ('1','1.0') THEN 'Remote'
       ELSE 'Not Remote' END AS Work_Type,
  CAST(CAST(NULLIF(p.views,'')   AS REAL) AS INTEGER) AS views,
  CAST(CAST(NULLIF(p.applies,'') AS REAL) AS INTEGER) AS applies,
  p.pay_period,
  p.currency,
  DATE(CAST(p.original_listed_time AS REAL)/1000,'unixepoch') AS posting_date,
  CASE
    WHEN p.currency = 'USD' THEN
      CASE UPPER(p.pay_period)
        WHEN 'HOURLY'  THEN COALESCE(CAST(NULLIF(p.med_salary,'') AS REAL),
                              (CAST(NULLIF(p.min_salary,'') AS REAL)+CAST(NULLIF(p.max_salary,'') AS REAL))/2) * 2080
        WHEN 'MONTHLY' THEN COALESCE(CAST(NULLIF(p.med_salary,'') AS REAL),
                              (CAST(NULLIF(p.min_salary,'') AS REAL)+CAST(NULLIF(p.max_salary,'') AS REAL))/2) * 12
        WHEN 'YEARLY'  THEN COALESCE(CAST(NULLIF(p.med_salary,'') AS REAL),
                              (CAST(NULLIF(p.min_salary,'') AS REAL)+CAST(NULLIF(p.max_salary,'') AS REAL))/2)
      END
  END AS Annualized_Salary

FROM postings p
LEFT JOIN companies c
  ON CAST(CAST(NULLIF(p.company_id,'') AS REAL) AS INTEGER) = CAST(c.company_id AS INTEGER)

WHERE p.job_id IS NOT NULL AND TRIM(p.job_id) <> ''
  AND p.rowid IN (SELECT MIN(rowid) FROM postings GROUP BY job_id)
  AND ( LOWER(p.title) LIKE '%data engineer%'
     OR LOWER(p.title) LIKE '%analytics engineer%'
     OR LOWER(p.title) LIKE '%data architect%'
     OR LOWER(p.title) LIKE '%data scientist%'
     OR LOWER(p.title) LIKE '%machine learning engineer%'
     OR LOWER(p.title) LIKE '%data analyst%'
     OR LOWER(p.title) LIKE '%bi analyst%'
     OR LOWER(p.title) LIKE '%business intelligence analyst%'
     OR LOWER(p.title) LIKE '%reporting analyst%' )
  AND LOWER(p.title) NOT LIKE '%financial%'
  AND LOWER(p.title) NOT LIKE '%cyber%';
  SELECT * FROM v_data_jobs_clean LIMIT 20;
  SELECT COUNT(*) AS total,
       COUNT(DISTINCT job_id) AS distinct_jobs,
       COUNT(Annualized_Salary) AS with_salary
FROM v_data_jobs_clean;

SELECT COUNT(*) FROM v_data_jobs_clean WHERE Annualized_Salary = 0;

SELECT COUNT(*) AS total,
       COUNT(DISTINCT job_id) AS distinct_jobs,
       COUNT(Annualized_Salary) AS with_salary,
       COUNT(DISTINCT company_id) AS companies
FROM v_data_jobs_clean;