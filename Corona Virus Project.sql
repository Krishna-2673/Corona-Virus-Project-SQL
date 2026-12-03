CREATE DATABASE Corona_virus;
USE Corona_virus;

-- Create table for storing the dataset
CREATE TABLE corona_data (
    Province VARCHAR(50),
    Country_Reign VARCHAR(50),
    Latitude DECIMAL(10,6) NULL,
    Longitude DECIMAL(10,6) NULL,
    Date DATE,
    Confirmed INT,
    Deaths INT,
    Recovered INT
);

SET SESSION sql_mode ='';

LOAD DATA INFILE 
'C:/SQL/CORONA VIRUS ANALYSIS USING SQL/Corona_Virus_Dataset_Cleaned.csv'
INTO TABLE corona_data
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1) Check for NULL values in the dataset
SELECT * FROM corona_data WHERE 
Province IS NULL OR 
Country_Reign IS NULL OR 
Latitude IS NULL OR 
Longitude IS NULL OR 
Date IS NULL OR 
Confirmed IS NULL OR
Deaths IS NULL OR
Recovered IS NULL;

-- 2) Update NULL values with 0
UPDATE corona_data SET 
Confirmed = COALESCE(Confirmed, 0),
Deaths = COALESCE(Deaths, 0),
Recovered = COALESCE(Recovered, 0)
WHERE 
CONFIRMED IS NULL AND DEATHS IS NULL AND RECOVERED IS NULL;SELECT 
COUNT(DISTINCT EXTRACT(MONTH FROM str_to_date(DATE ,'%Y-%M-%D'))) AS NUM_MONTHS FROM CORONA_DATA;

-- 3) Count total number of rows
SELECT COUNT(*) as total_rows FROM corona_data;

SELECT mIN(Date) FROM corona_data;

SELECT COUNT(*) FROM corona_data WHERE Date IS NULL;
SELECT * FROM corona_data WHERE Date = '0000-00-00';
SELECT @@sql_mode;
DELETE FROM corona_data WHERE Date = '0000-00-00';
SET sql_mode = 'STRICT_TRANS_TABLES,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION';
SELECT * FROM corona_data LIMIT 5;

-- 4) Find the start and end date
SELECT MIN(Date) AS start_date, MAX(Date) AS end_date FROM corona_data;

-- 5) Count the number of months present in the dataset
SELECT COUNT(DISTINCT extract(month from str_to_date(Date,'%Y-%m-%d'))) AS number_of_months FROM corona_data;

-- 6) Find monthly average for confirmed, deaths, recovered
SELECT date_format(Date,'%Y-%M-%D') AS Month, 
       AVG(Confirmed) AS avg_confirmed, 
       AVG(Deaths) AS avg_deaths, 
       AVG(Recovered) AS avg_recovered
FROM corona_data
GROUP BY Month;

-- 7) Find most frequent value for confirmed, deaths, recovered each month
SELECT Month, Confirmed, Deaths, Recovered, COUNT(*) AS frequency
FROM (
    SELECT DATE_FORMAT(Date, '%Y-%m-%d') AS Month, Confirmed, Deaths, Recovered
    FROM corona_data
) AS subquery
GROUP BY Month, Confirmed, Deaths, Recovered
ORDER BY frequency DESC;

SELECT
DATE_FORMAT(Date, '%m') AS Month,
DATE_FORMAT(Date, '%Y') AS Year,
 SUBSTRING_INDEX(GROUP_CONCAT(Confirmed
ORDER BY Confirmed DESC),',',1) AS Most_frequent_confirmed,
SUBSTRING_INDEX(GROUP_CONCAT(Deaths
ORDER BY Deaths DESC),',' ,1) AS Most_frequent_deaths,
SUBSTRING_INDEX(GROUP_CONCAT(Recovered
ORDER BY Recovered DESC),',',1) AS Most_frequent_recovered
FROM
corona_data
GROUP BY Month,year
ORDER BY Month,year;

-- 8) Find minimum values for confirmed, deaths, recovered per year
SELECT DATE_FORMAT(Date, '%Y') AS Year, 
       MIN(Confirmed) AS min_confirmed, 
       MIN(Deaths) AS min_deaths, 
       MIN(Recovered) AS min_recovered
FROM corona_data
GROUP BY Year;

-- 9) Find maximum values for confirmed, deaths, recovered per year
SELECT DATE_FORMAT(Date, '%Y') AS Year, 
       MAX(Confirmed) AS max_confirmed, 
       MAX(Deaths) AS max_deaths, 
       MAX(Recovered) AS max_recovered
FROM corona_data
GROUP BY Year;

-- 10) Find total values for confirmed, deaths, recovered per year
SELECT DATE_FORMAT(Date, '%Y') AS Year,
	  DATE_FORMAT(Date, '%m') AS month,
       SUM(Confirmed) AS total_confirmed, 
       SUM(Deaths) AS total_deaths, 
       SUM(Recovered) AS total_recovered
FROM corona_data
GROUP BY Month,year
ORDER BY Month,year;

-- 11) Variance and standard deviation for confirmed cases 
SELECT  
       SUM(Confirmed) AS total_confirmed,
	   avg(Confirmed) AS avg_confirmed,
       VARIANCE(Confirmed) AS variance_confirmed, 
       STDDEV(Confirmed) AS stddev_confirmed
FROM corona_data;

-- 12) Variance and standard deviation for death cases per month
SELECT DATE_FORMAT(Date, '%Y') AS Year,
	  DATE_FORMAT(Date, '%m') AS month,
       SUM(Deaths) AS total_deaths, 
       avg(Deaths) AS avg_deaths,
       round(VARIANCE(Deaths),2) AS variance_deaths, 
       round(STDDEV(Deaths),2) AS stddev_deaths
FROM corona_data
GROUP BY Month,year
ORDER BY Month,year;

-- 13) Variance and standard deviation for recovered cases
SELECT 
       SUM(Recovered) AS total_recovered, 
       avg(Recovered) AS avg_recovered,
       VARIANCE(Recovered) AS variance_recovered, 
       STDDEV(Recovered) AS stddev_recovered
FROM corona_data;

-- 14) Find country with the highest number of confirmed cases
SELECT Country_Reign, SUM(Confirmed) AS total_confirmed
FROM corona_data
GROUP BY Country_Reign
ORDER BY total_confirmed DESC
LIMIT 1;

-- 15) Find country with the lowest number of death cases
SELECT Country_Reign, SUM(Deaths) AS total_deaths
FROM corona_data
GROUP BY Country_Reign
ORDER BY total_deaths ASC
LIMIT 5;

WITH rankingCountry AS (
SELECT
Country_reign,
Sum(Deaths) AS Total_death_cases,
RANK() OVER(ORDER BY SUM(Deaths) ASC) AS rank_no
FROM corona_data
GROUP BY Country_reign)
select Country_reign, Total_death_cases
FROM rankingCountry
WHERE rank_no = 1;

-- 16) Find top 5 countries with the highest recovered cases
SELECT Country_Reign, SUM(Recovered) AS total_recovered
FROM corona_data
GROUP BY Country_Reign
ORDER BY total_recovered DESC
LIMIT 5;
