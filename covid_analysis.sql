-- Q1: row count
SELECT COUNT(*) FROM covid;

-- Q2: date range and row count per entity
SELECT code,
       MIN(date), MAX(date), COUNT(*)
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code;

-- Q3: rows with no country code (rollups, not countries)
SELECT COUNT(*) FROM covid
WHERE code IS NULL OR code = '';

-- Q4: Egypt total rows vs blank new_cases cells
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN new_cases IS NULL
                OR new_cases = ''
                THEN 1 ELSE 0
           END) AS blank_cases
FROM covid
WHERE code = 'EGY';

-- Q5: latest total cases and deaths per country
SELECT code,
       MAX(CAST(total_cases AS REAL))
           AS total_cases,
       MAX(CAST(total_deaths AS REAL))
           AS total_deaths
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code
ORDER BY total_cases DESC;

-- Q6: death rate per country
SELECT code,
       MAX(CAST(total_cases AS REAL))
           AS total_cases,
       MAX(CAST(total_deaths AS REAL))
           AS total_deaths,
       ROUND(
         MAX(CAST(total_deaths
                  AS REAL))
         * 100.0
         / MAX(CAST(total_cases
                  AS REAL)),
         2
       ) AS death_rate_pct
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code
ORDER BY death_rate_pct DESC;

-- Q7: fair comparison, cases and deaths per million
SELECT code,
       MAX(CAST(total_cases_per_million
                AS REAL))
           AS cases_per_million,
       MAX(CAST(total_deaths_per_million
                AS REAL))
           AS deaths_per_million
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code
ORDER BY cases_per_million DESC;

-- Q8: Egypt reported total vs sum of daily new_cases
SELECT MAX(CAST(total_cases AS REAL))
           AS reported_total,
       SUM(CAST(new_cases AS REAL))
           AS sum_of_daily,
       SUM(CASE WHEN new_cases IS NULL
                OR new_cases = ''
                THEN 1 ELSE 0
           END) AS blank_days
FROM covid
WHERE code = 'EGY';

-- Q9: Egypt 7-day moving average, Feb 1-10 2022
SELECT date, new_cases_raw, avg_7day
FROM (
  SELECT date,
         CAST(new_cases AS REAL)
             AS new_cases_raw,
         ROUND(
           AVG(CAST(new_cases AS REAL))
           OVER (ORDER BY date
                 ROWS BETWEEN 6 PRECEDING
                      AND CURRENT ROW),
           1
         ) AS avg_7day
  FROM covid
  WHERE code = 'EGY'
)
WHERE date >= '2022-02-01'
  AND date <= '2022-02-10'
ORDER BY date;

-- Q10: Egypt day-over-day change with LAG, Feb 1-10 2022
SELECT date, today, yesterday, change
FROM (
  SELECT date,
         CAST(new_cases AS REAL)
             AS today,
         LAG(CAST(new_cases AS REAL))
         OVER (ORDER BY date)
             AS yesterday,
         CAST(new_cases AS REAL)
         - LAG(CAST(new_cases AS REAL))
         OVER (ORDER BY date)
             AS change
  FROM covid
  WHERE code = 'EGY'
)
WHERE date >= '2022-02-01'
  AND date <= '2022-02-10'
ORDER BY date;

-- Q11: fair country ranking with RANK
SELECT code,
       MAX(CAST(total_cases_per_million
                AS REAL)) AS cases_pm,
       RANK() OVER (
         ORDER BY MAX(
           CAST(total_cases_per_million
                AS REAL)) DESC
       ) AS rnk
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code
ORDER BY rnk;

-- Q12: Egypt's 5 biggest days by 7-day average
SELECT date, ROUND(a, 1) AS avg_7day
FROM (
  SELECT date,
         AVG(CAST(new_cases AS REAL))
         OVER (ORDER BY date
               ROWS BETWEEN 6 PRECEDING
                    AND CURRENT ROW) AS a
  FROM covid
  WHERE code = 'EGY'
)
ORDER BY a DESC
LIMIT 5;

-- Q13: vaccination coverage, fully vaccinated percent
SELECT code,
       MAX(CAST(
         people_fully_vaccinated_per_hundred
         AS REAL)) AS fully_vax_pct
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code
ORDER BY fully_vax_pct DESC;

-- Q14: peak vaccination pace per million per country
SELECT code,
       MAX(CAST(
         new_vaccinations_smoothed_per_million
         AS REAL)) AS peak_pace_pm
FROM covid
WHERE code IN ('EGY','SAU','ARE','USA',
               'GBR','DEU','OWID_WRL')
GROUP BY code
ORDER BY peak_pace_pm DESC;

-- Q14b: Egypt's 3 fastest vaccination days
SELECT date,
       CAST(
         new_vaccinations_smoothed_per_million
       AS REAL) AS pace_pm
FROM covid
WHERE code = 'EGY'
ORDER BY pace_pm DESC
LIMIT 3;

-- Q15: vaccination effect, 2020 wave vs 2022 wave
SELECT CASE WHEN date < '2021-01-01'
            THEN 'wave_2020'
            ELSE 'wave_2022'
            END AS wave,
       ROUND(AVG(CAST(new_cases
                      AS REAL)), 1)
           AS avg_cases,
       ROUND(AVG(CAST(new_deaths
                      AS REAL)), 1)
           AS avg_deaths
FROM covid
WHERE code = 'EGY'
  AND ((date >= '2020-06-01'
        AND date <= '2020-12-31')
    OR (date >= '2022-01-01'
        AND date <= '2022-03-31'))
GROUP BY wave;

-- Q16: Egypt vaccination milestones timeline
SELECT '10%' AS milestone,
       MIN(date) AS first_date
FROM covid
WHERE code = 'EGY'
  AND CAST(
  people_fully_vaccinated_per_hundred
  AS REAL) >= 10
UNION ALL
SELECT '20%', MIN(date)
FROM covid
WHERE code = 'EGY'
  AND CAST(
  people_fully_vaccinated_per_hundred
  AS REAL) >= 20
UNION ALL
SELECT '30%', MIN(date)
FROM covid
WHERE code = 'EGY'
  AND CAST(
  people_fully_vaccinated_per_hundred
  AS REAL) >= 30
UNION ALL
SELECT '35%', MIN(date)
FROM covid
WHERE code = 'EGY'
  AND CAST(
  people_fully_vaccinated_per_hundred
  AS REAL) >= 35;
