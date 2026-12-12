--STANDARDISE CHANEL NAMES
SELECT DISTINCT channel2,
    CASE
        WHEN LOWER(TRIM(channel2)) = 'supersport live events' THEN 'SuperSport Live Events'
        WHEN LOWER(TRIM(channel2)) = 'sawsee' THEN 'SawSee'
        ELSE TRIM(channel2)
    END AS channel_names
FROM brightlearn.brighttv.viewership
ORDER BY channel_names;

--BREAK IN TRANSMISSION RECORDS
SELECT COUNT(*) AS break_records
FROM brightlearn.brighttv.viewership
WHERE LOWER(TRIM(channel2)) = 'break in transmission';

--CONVERT UTC to SA
SELECT
    RecordDate2,
    to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm') AS record_ts_utc,
    from_utc_timestamp(to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm'),
                       'Africa/Johannesburg') AS record_ts_sa
FROM brightlearn.brighttv.viewership
LIMIT 10;

--Extracts date parts from SA time
SELECT
    from_utc_timestamp(to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm'),
                       'Africa/Johannesburg') AS record_ts_sa,
    CAST(from_utc_timestamp(to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm'),
                       'Africa/Johannesburg') AS DATE) AS record_date_sa,
    date_format(from_utc_timestamp(to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm'),
                       'Africa/Johannesburg'), 'EEEE') AS day_name,
    date_format(from_utc_timestamp(to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm'),
                       'Africa/Johannesburg'), 'MMMM') AS month_name,
    hour(from_utc_timestamp(to_timestamp(RecordDate2, 'yyyy/MM/dd HH:mm'),
                       'Africa/Johannesburg')) AS hour_sa
FROM brightlearn.brighttv.viewership
LIMIT 10;

--Convert durations into minutes and seconds
SELECT
    `Duration 2`,
    CAST(split(`Duration 2`, ':')[0] AS INT) * 3600
      + CAST(split(`Duration 2`, ':')[1] AS INT) * 60
      + CAST(split(`Duration 2`, ':')[2] AS INT) AS duration_sec,
    ROUND((CAST(split(`Duration 2`, ':')[0] AS INT) * 3600
      + CAST(split(`Duration 2`, ':')[1] AS INT) * 60
      + CAST(split(`Duration 2`, ':')[2] AS INT)) / 60.0, 2) AS duration_min
FROM brightlearn.brighttv.viewership
LIMIT 10;

--Clean demographics
SELECT
    UserID,
    COALESCE(NULLIF(TRIM(Gender),   ''), 'Unknown') AS male_or_female,
    COALESCE(NULLIF(TRIM(Race),     ''), 'Unknown') AS ethnicity,
    COALESCE(NULLIF(TRIM(Province), ''), 'Unknown') AS province_name
FROM brightlearn.brighttv.user_profiles
LIMIT 20;

--AGE GROUPS
SELECT UserID,
    Age,
    CASE
        WHEN Age < 13 THEN 'Under 13'
        WHEN Age BETWEEN 13 AND 17 THEN '13-17'
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        WHEN Age BETWEEN 55 AND 64 THEN '55-64'
        WHEN Age BETWEEN 65 AND 90 THEN '65+'
        ELSE 'Unknown'
    END AS age_group
FROM brightlearn.brighttv.user_profiles
LIMIT 10;

--JOIN TABLES
SELECT v.UserID0 AS UserID,
    v.Channel2,
    v.RecordDate2,
    v.`Duration 2`,
    u.Gender,
    u.Race,
    u.Age,
    u.Province
FROM brightlearn.brighttv.viewership AS v
LEFT JOIN  brightlearn.brighttv.user_profiles AS u
      ON u.UserID= v.UserID0
LIMIT 50;

---------------------------------------COMBINE ALL-----------------------------------------------

WITH base AS (
    SELECT
        v.UserID0 AS UserID,
        v.Channel2,
        v.RecordDate2,
        v.`Duration 2` AS duration_raw,
        from_utc_timestamp(
            to_timestamp(v.RecordDate2, 'yyyy/MM/dd HH:mm'),
            'Africa/Johannesburg'
        ) AS record_ts_sa,
        to_timestamp(v.RecordDate2, 'yyyy/MM/dd HH:mm') AS record_ts_utc,
        u.Name,
        u.Surname,
        u.Email,
        u.Gender,
        u.Race,
        u.Age,
        u.Province
    FROM brightlearn.brighttv.viewership AS v
    LEFT JOIN brightlearn.brighttv.user_profiles AS u
        ON u.UserID = v.UserID0
)

SELECT
    UserID,
    COALESCE(NULLIF(TRIM(Name),    ''), 'Unknown') AS name,
    COALESCE(NULLIF(TRIM(Surname), ''), 'Unknown') AS surname,
    COALESCE(NULLIF(LOWER(TRIM(Email)), ''), 'Unknown') AS email,
    CASE
        WHEN LOWER(TRIM(Channel2)) = 'supersport live events' THEN 'SuperSport Live Events'
        WHEN LOWER(TRIM(Channel2)) = 'sawsee' THEN 'SawSee'
        ELSE TRIM(Channel2)
    END AS channel_names,
    RecordDate2 AS record_date_raw,
    record_ts_utc,
    record_ts_sa,
    CAST(record_ts_sa AS DATE)        AS record_date_sa,
    date_format(record_ts_sa, 'EEEE') AS day_name,
    date_format(record_ts_sa, 'MMMM') AS month_name,
    hour(record_ts_sa)                AS hour_sa,
    duration_raw AS duration,
    CAST(split(duration_raw, ':')[0] AS INT) * 3600
      + CAST(split(duration_raw, ':')[1] AS INT) * 60
      + CAST(split(duration_raw, ':')[2] AS INT) AS duration_sec,
    ROUND((CAST(split(duration_raw, ':')[0] AS INT) * 3600
      + CAST(split(duration_raw, ':')[1] AS INT) * 60
      + CAST(split(duration_raw, ':')[2] AS INT)) / 60.0, 2) AS duration_min,
    COALESCE(NULLIF(TRIM(Gender),   ''), 'Unknown') AS male_or_female,
    COALESCE(NULLIF(TRIM(Race),     ''), 'Unknown') AS ethnicity,
    COALESCE(NULLIF(TRIM(Province), ''), 'Unknown') AS province_name,
    Age,
    CASE
        WHEN Age < 13 THEN 'Under 13'
        WHEN Age BETWEEN 13 AND 17 THEN '13-17'
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        WHEN Age BETWEEN 55 AND 64 THEN '55-64'
        WHEN Age BETWEEN 65 AND 90 THEN '65+'
        ELSE 'Unknown'
    END AS age_group

FROM base
ORDER BY record_ts_sa;