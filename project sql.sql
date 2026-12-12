CREATE DATABASE olympics;
USE olympics;
 CREATE TABLE athlete_events (
    ID INT,
    Name VARCHAR(255),
    Sex VARCHAR(10),
    Age INT,
    Height VARCHAR(10),
    Weight VARCHAR(10),
    Team VARCHAR(255),
    NOC VARCHAR(10),
    Games VARCHAR(50),
    Year INT,
    Season VARCHAR(20),
    City VARCHAR(100),
    Sport VARCHAR(100),
    Event VARCHAR(255),
    Medal VARCHAR(20)
);

CREATE TABLE noc_regions ( 
    NOC VARCHAR(5),
    region VARCHAR(100),
    notes VARCHAR(255)
);
 SELECT count(*)
 FROM athlete_events;
 

 SELECT 
    Year,
    COUNT(DISTINCT NOC) AS participating_countries
FROM athlete_events
GROUP BY Year
ORDER BY Year;

WITH country_count AS (
    SELECT 
        Year,
        COUNT(DISTINCT NOC) AS participating_countries
    FROM athlete_events
    GROUP BY Year
)
SELECT *
FROM country_count
WHERE participating_countries = (SELECT MAX(participating_countries) FROM country_count)
   OR participating_countries = (SELECT MIN(participating_countries) FROM country_count);
   
WITH total_years AS (
    SELECT COUNT(DISTINCT Year) AS total_olympics
    FROM athlete_events
  ),

country_participation AS (
    SELECT 
        NOC,
        COUNT(DISTINCT Year) AS participated_years
    FROM athlete_events
    GROUP BY NOC
)

SELECT cp.NOC
FROM country_participation cp
JOIN total_years ty
ON cp.participated_years = ty.total_olympics;

SELECT 
    Year,
    Sex,
    COUNT(*) AS participants
FROM athlete_events
GROUP BY Year, Sex
ORDER BY Year;
SELECT 
    NOC,
    COUNT(Medal) AS total_medals
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC
ORDER BY total_medals DESC
LIMIT 10;
SELECT 
    NOC,
    COUNT(Medal) * 1.0 / COUNT(DISTINCT ID) AS medal_efficiency
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC
ORDER BY medal_efficiency DESC;
SELECT 
    NOC,
    COUNT(CASE WHEN Medal = 'Gold' THEN 1 END) * 1.0 / COUNT(*) AS gold_ratio
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC
ORDER BY gold_ratio DESC;
WITH decade_data AS (
    SELECT 
        NOC,
        (Year / 10) * 10 AS decade,
        COUNT(*) AS medals
    FROM athlete_events
    WHERE Medal IS NOT NULL
    GROUP BY NOC, (Year / 10) * 10
)

SELECT 
    NOC,
    AVG(medals) AS avg_medals,
    MAX(medals) AS max_medals,
    MIN(medals) AS min_medals,
    MAX(medals) - MIN(medals) AS volatility
FROM decade_data
GROUP BY NOC
ORDER BY volatility DESC;
WITH athlete_stats AS (
    SELECT 
        ID,
        Name,
        COUNT(DISTINCT Year) AS appearances,
        COUNT(Medal) AS total_medals
    FROM athlete_events
    WHERE Medal IS NOT NULL
    GROUP BY ID, Name
)

SELECT 
    ID,
    Name,
    total_medals,
    appearances,
    total_medals * 1.0 / appearances AS efficiency
FROM athlete_stats
ORDER BY efficiency DESC
LIMIT 5;
SELECT 
    ID,
    Name,
    COUNT(Medal) AS total_medals
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY ID, Name
ORDER BY total_medals DESC
LIMIT 5;
SELECT 
    ID,
    Name,
    COUNT(*) AS gold_medals
FROM athlete_events
WHERE Medal = 'Gold'
GROUP BY ID, Name
ORDER BY gold_medals DESC
LIMIT 5;
WITH total_years AS (
    SELECT COUNT(DISTINCT Year) AS total_olympics
    FROM athlete_events
    WHERE Season = 'Summer'
),

sport_years AS (
    SELECT 
        Sport,
        COUNT(DISTINCT Year) AS sport_olympics
    FROM athlete_events
    WHERE Season = 'Summer'
    GROUP BY Sport
)

SELECT s.Sport
FROM sport_years s
JOIN total_years t
ON s.sport_olympics = t.total_olympics;
SELECT 
    Sport,
    COUNT(DISTINCT Year) AS appearances
FROM athlete_events
WHERE Season = 'Summer'
GROUP BY Sport
HAVING COUNT(DISTINCT Year) = 1;
SELECT 
    NOC,
    Sport,
    COUNT(*) AS total_medals
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC, Sport
ORDER BY total_medals DESC;
SELECT 
    NOC,
    SUM(CASE WHEN Year = (SELECT MIN(Year) FROM athlete_events) THEN 1 ELSE 0 END) AS earliest,
    SUM(CASE WHEN Year = (SELECT MAX(Year) FROM athlete_events) THEN 1 ELSE 0 END) AS latest,
    SUM(CASE WHEN Year = (SELECT MAX(Year) FROM athlete_events) THEN 1 ELSE 0 END) -
    SUM(CASE WHEN Year = (SELECT MIN(Year) FROM athlete_events) THEN 1 ELSE 0 END) AS growth
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC
ORDER BY growth DESC;
SELECT 
    Sport,
    COUNT(*) AS total_medals
FROM athlete_events
WHERE Medal IS NOT NULL
AND NOC = 'IND'
GROUP BY Sport
ORDER BY total_medals DESC
LIMIT 1;
SELECT 
    Year,
    COUNT(*) AS total_medals
FROM athlete_events
WHERE NOC = 'IND'
AND Sport = 'Hockey'
AND Medal IS NOT NULL
GROUP BY Year
ORDER BY Year;
SELECT 
    Year,
    COUNT(*) AS total_medals
FROM athlete_events
WHERE NOC = 'IND'
AND Medal IS NOT NULL
GROUP BY Year
ORDER BY Year;
SELECT 
    (Year / 10) * 10 AS decade,
    COUNT(DISTINCT Sport) AS sports_count
FROM athlete_events
WHERE NOC = 'IND'
AND Medal IS NOT NULL
GROUP BY (Year / 10) * 10
ORDER BY decade;

SELECT 
    NOC,
    COUNT(*) AS total_medals
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC;

SELECT *
FROM (
    SELECT 
        (Year / 10) * 10 AS decade,
        NOC,
        COUNT(*) AS total_medals,
        RANK() OVER (
            PARTITION BY (Year / 10) * 10 
            ORDER BY COUNT(*) DESC
        ) AS rank_position
    FROM athlete_events
    WHERE Medal IS NOT NULL
    GROUP BY (Year / 10) * 10, NOC
) ranked
WHERE rank_position = 1
ORDER BY decade;

SELECT 
    NOC
FROM athlete_events
WHERE Medal IS NOT NULL
GROUP BY NOC
HAVING 
    SUM(CASE WHEN Medal = 'Gold' THEN 1 ELSE 0 END) = 0
    AND COUNT(*) > 0;


