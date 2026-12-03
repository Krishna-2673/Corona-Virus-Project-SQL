# 🦠 Corona Virus Analysis SQL Project

An exploratory data analysis and statistical reporting project on **78,386 coronavirus records** from the `corona_data` table, crafted in **SQL** across 16 analytical tasks covering data quality checks, dataset boundaries, monthly and yearly aggregations, statistical dispersion metrics, and country-level rankings.

---

## 📌 Executive Summary & Key Insights

- **Dataset Scale:** `78,386` records across 8 core attributes (`Province`, `Country_Reign`, `Latitude`, `Longitude`, `Date`, `Confirmed`, `Deaths`, and `Recovered`), with **0 `NULL` values** across all columns.
- **Date Range & Data Hygiene:** Records span up to `2021-06-13` across **12 distinct months**, alongside zero/unformatted date entries (`0000-00-00`) that appear under year `0000` / month `00` in grouped date queries.
- **Confirmed Cases Spread:** Total confirmed cases reached **168,982,023** (`16,90,65,144` in presentation summary), with an average of **2,155.77**, variance of **157,292,543.43**, and standard deviation of **12,541.63**.
- **Mortality Peaks:** Monthly death tracking highlights major waves, including **January 2021** with **401,385** deaths (`4,01,893` in presentation summary).
- **Recovered Cases Spread:** Total recovered cases reached **113,098,782** (`11,30,89,548` in presentation summary), with an average of **1,442.84**, variance of **107,029,192.11**, and standard deviation of **10,345.49**.
- **Highest Confirmed Burden:** The **US** leads all countries with **33,461,982** confirmed cases.
- **Top Recovery Leaders:** **India** (**28,089,649**) and **Brazil** (**15,400,169**) record the highest total recoveries, followed by the **US** (**6,303,715**), **Turkey** (**5,202,251**), and **Russia** (**4,745,756**).
- **Lowest Death Counts:** **Dominica**, **Kiribati**, **Marshall Islands**, and **Samoa** tie for the lowest death count with **0** total deaths.

---

## 🛠️ Tech Stack & Analytical Workflow

- **Database & Querying:** MySQL (`corona_data` table) queried with standard SQL aggregations, date formatting/extraction functions (`DATE_FORMAT`, `EXTRACT`, `str_to_date`), `GROUP_CONCAT` with `SUBSTRING_INDEX`, statistical functions (`AVG`, `VARIANCE`, `STDDEV`, `ROUND`), Common Table Expressions (`WITH`), and window ranking (`RANK() OVER (...)`).
- **Data Quality & Time Boundaries:** Null auditing (`IS NULL`), safe zero-fallback updates (`COALESCE`), row counting (`COUNT(*)`), date boundary checks (`MIN`/`MAX`), and distinct month counting.
- **Time-Series & Statistical Analysis:** Monthly and yearly averages, mode-style top values per month/year, annual minimums and maximums, monthly/yearly cumulative totals, and spread metrics (variance and standard deviation).
- **Geographic Comparisons:** Country-level totals (`SUM` + `GROUP BY`) for highest confirmed cases, lowest death counts via ranking, and top 5 countries by recovered cases.

---

## 📈 Step-by-Step Solutions & Analytical Breakdown

The project is organized into five structured stages covering all 16 questions:

### 1. Data Quality & Null Handling
- **Q1 — Check for `NULL` Values:** Audited every column (`Province`, `Country_Reign`, `Latitude`, `Longitude`, `Date`, `Confirmed`, `Deaths`, `Recovered`) using `IS NULL` conditions; confirmed **0 `NULL` rows**.
  ```sql
  SELECT *
  FROM corona_data
  WHERE Province IS NULL
     OR Country_Reign IS NULL
     OR Latitude IS NULL
     OR Longitude IS NULL
     OR Date IS NULL
     OR Confirmed IS NULL
     OR Deaths IS NULL
     OR Recovered IS NULL;
  ```
- **Q2 — Update `NULL` Values with Zeros:** Applied `COALESCE(col, 0)` on `Confirmed`, `Deaths`, and `Recovered` so missing metric values default to `0` if present.
  ```sql
  UPDATE corona_data
  SET Confirmed = COALESCE(Confirmed, 0),
      Deaths = COALESCE(Deaths, 0),
      Recovered = COALESCE(Recovered, 0)
  WHERE Confirmed IS NULL
    AND Deaths IS NULL
    AND Recovered IS NULL;
  ```

### 2. Dataset Dimensions & Time Range
- **Q3 — Total Number of Rows:** Counted all records using `COUNT(*)`, returning **78,386** rows.
  ```sql
  SELECT COUNT(*) AS total_rows
  FROM corona_data;
  ```
- **Q4 — Start Date & End Date:** Retrieved `MIN(Date)` (`0000-00-00` due to zero-date entries) and `MAX(Date)` (`2021-06-13`).
  ```sql
  SELECT MIN(Date) AS start_date,
         MAX(Date) AS end_date
  FROM corona_data;
  ```
- **Q5 — Number of Months in Dataset:** Parsed dates with `str_to_date(Date, '%Y-%m-%d')`, extracted the month, and counted distinct values, returning **12** months.
  ```sql
  SELECT COUNT(DISTINCT EXTRACT(MONTH FROM str_to_date(Date, '%Y-%m-%d'))) AS number_of_months
  FROM corona_data;
  ```

### 3. Monthly & Yearly Aggregations
- **Q6 — Monthly Average (Confirmed, Deaths, Recovered):** Grouped records by formatted date and calculated `AVG` across all three case metrics.
  ```sql
  SELECT date_format(Date, '%Y-%M-%D') AS Month,
         AVG(Confirmed) AS avg_confirmed,
         AVG(Deaths) AS avg_deaths,
         AVG(Recovered) AS avg_recovered
  FROM corona_data
  GROUP BY Month;
  ```
- **Q7 — Most Frequent Value Each Month:** Grouped by month (`%m`) and year (`%Y`) and extracted the leading value per group using `GROUP_CONCAT` and `SUBSTRING_INDEX`.
  ```sql
  SELECT DATE_FORMAT(Date, '%m') AS Month,
         DATE_FORMAT(Date, '%Y') AS Year,
         SUBSTRING_INDEX(GROUP_CONCAT(Confirmed ORDER BY Confirmed DESC), ',', 1) AS Most_frequent_confirmed,
         SUBSTRING_INDEX(GROUP_CONCAT(Deaths ORDER BY Deaths DESC), ',', 1) AS Most_frequent_deaths,
         SUBSTRING_INDEX(GROUP_CONCAT(Recovered ORDER BY Recovered DESC), ',', 1) AS Most_frequent_recovered
  FROM corona_data
  GROUP BY Month, Year
  ORDER BY Month, Year;
  ```
- **Q8 — Minimum Values Per Year:** Grouped by `DATE_FORMAT(Date, '%Y')` using `MIN()` for confirmed, deaths, and recovered (`0` across 2020 and 2021).
  ```sql
  SELECT DATE_FORMAT(Date, '%Y') AS Year,
         MIN(Confirmed) AS min_confirmed,
         MIN(Deaths) AS min_deaths,
         MIN(Recovered) AS min_recovered
  FROM corona_data
  GROUP BY Year;
  ```
- **Q9 — Maximum Values Per Year:** Grouped by year using `MAX()` (`823,225` confirmed and `1,123,456` recovered in 2020; `7,374` deaths in 2021).
  ```sql
  SELECT DATE_FORMAT(Date, '%Y') AS Year,
         MAX(Confirmed) AS max_confirmed,
         MAX(Deaths) AS max_deaths,
         MAX(Recovered) AS max_recovered
  FROM corona_data
  GROUP BY Year;
  ```
- **Q10 — Total Values Per Year (and Month):** Aggregated `SUM` of confirmed, deaths, and recovered grouped by month and year to track growth over time.
  ```sql
  SELECT DATE_FORMAT(Date, '%Y') AS Year,
         DATE_FORMAT(Date, '%m') AS month,
         SUM(Confirmed) AS total_confirmed,
         SUM(Deaths) AS total_deaths,
         SUM(Recovered) AS total_recovered
  FROM corona_data
  GROUP BY Month, Year
  ORDER BY Month, Year;
  ```

### 4. Spread & Statistical Distribution Analysis
- **Q11 — Confirmed Cases Spread:** Computed total (`168,982,023`), average (`2,155.7679`), variance (`157,292,543.43202218`), and standard deviation (`12,541.632406988421`).
  ```sql
  SELECT SUM(Confirmed) AS total_confirmed,
         AVG(Confirmed) AS avg_confirmed,
         VARIANCE(Confirmed) AS variance_confirmed,
         STDDEV(Confirmed) AS stddev_confirmed
  FROM corona_data;
  ```
- **Q12 — Monthly Death Cases Spread:** Computed monthly total deaths, average deaths, and rounded variance and standard deviation (`ROUND(..., 2)`) grouped by year and month.
  ```sql
  SELECT DATE_FORMAT(Date, '%Y') AS Year,
         DATE_FORMAT(Date, '%m') AS month,
         SUM(Deaths) AS total_deaths,
         AVG(Deaths) AS avg_deaths,
         ROUND(VARIANCE(Deaths), 2) AS variance_deaths,
         ROUND(STDDEV(Deaths), 2) AS stddev_deaths
  FROM corona_data
  GROUP BY Month, Year
  ORDER BY Month, Year;
  ```
- **Q13 — Recovered Cases Spread:** Computed total (`113,098,782`), average (`1,442.8442`), variance (`107,029,192.11249703`), and standard deviation (`10,345.491390576719`).
  ```sql
  SELECT SUM(Recovered) AS total_recovered,
         AVG(Recovered) AS avg_recovered,
         VARIANCE(Recovered) AS variance_recovered,
         STDDEV(Recovered) AS stddev_recovered
  FROM corona_data;
  ```

### 5. Country-Level Comparisons
- **Q14 — Country with Highest Confirmed Cases:** Aggregated `SUM(Confirmed)` by `Country_Reign`, ordered descending, and limited to `1` (**US**: `33,461,982`).
  ```sql
  SELECT Country_Reign,
         SUM(Confirmed) AS total_confirmed
  FROM corona_data
  GROUP BY Country_Reign
  ORDER BY total_confirmed DESC
  LIMIT 1;
  ```
- **Q15 — Country with Lowest Death Cases:** Used a CTE (`rankingCountry`) with `RANK() OVER (ORDER BY SUM(Deaths) ASC)` and filtered `rank_no = 1` to capture all tied countries (**Dominica**, **Kiribati**, **Marshall Islands**, and **Samoa** at `0` deaths).
  ```sql
  WITH rankingCountry AS (
      SELECT Country_reign,
             SUM(Deaths) AS Total_death_cases,
             RANK() OVER (ORDER BY SUM(Deaths) ASC) AS rank_no
      FROM corona_data
      GROUP BY Country_reign
  )
  SELECT Country_reign,
         Total_death_cases
  FROM rankingCountry
  WHERE rank_no = 1;
  ```
- **Q16 — Top 5 Countries by Recovered Cases:** Aggregated `SUM(Recovered)` by `Country_Reign`, ordered descending, and limited to `5` (**India**, **Brazil**, **US**, **Turkey**, **Russia**).
  ```sql
  SELECT Country_Reign,
         SUM(Recovered) AS total_recovered
  FROM corona_data
  GROUP BY Country_Reign
  ORDER BY total_recovered DESC
  LIMIT 5;
  ```

---

## 📋 Conclusion

This SQL project turns **78,386** coronavirus records into structured operational and statistical insights across time and geography. Large standard deviations relative to mean case and recovery counts point to sharp outbreak waves and regional concentration—such as high confirmed totals in the **US**, peak monthly mortality in **January 2021**, leading recovery totals in **India** and **Brazil**, and zero recorded deaths in several island nations—providing clear takeaways for public health tracking and reporting.
