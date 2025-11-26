SELECT DATABASE();
CREATE TABLE Walmart (
    Store INT,
    Date DATE,
    Weekly_Sales DOUBLE,
    Holiday_Flag INT,
    Temperature DOUBLE,
    Fuel_Price DOUBLE,
    CPI DOUBLE,
    Unemployment DOUBLE
);
#count of rows and columns
SELECT COUNT(*) FROM Walmart;
#count of all rows
SELECT COUNT(*) AS total_rows FROM Walmart;
#counting all the distinct stores from the dataset
SELECT COUNT(DISTINCT Store) AS total_stores FROM Walmart;
#select all rows and columns
SELECT * FROM Walmart LIMIT 10;
#sum of revenue of all sales
SELECT SUM(Weekly_Sales) AS total_revenue FROM Walmart;
#Top 10 best-performing stores based on their average weekly sales.
SELECT Store, AVG(Weekly_Sales) AS avg_weekly_sales
FROM Walmart
GROUP BY Store
ORDER BY avg_weekly_sales DESC
LIMIT 10;
#caluculating avg sales of holidayflag
SELECT Holiday_Flag, AVG(Weekly_Sales) AS avg_sales
FROM Walmart
GROUP BY Holiday_Flag;
# Top 6 highest-revenue months
SELECT DATE_FORMAT(STR_TO_DATE(Date, '%d-%m-%Y'), '%Y-%m') AS month,
       SUM(Weekly_Sales) AS month_revenue
FROM Walmart
GROUP BY month
ORDER BY month_revenue DESC
LIMIT 6;
#Top 10 stores with the MOST UNSTABLE weekely sales
SELECT Store,
       ROUND(AVG(Weekly_Sales),2) AS avg_sales,
       ROUND(STDDEV_POP(Weekly_Sales),2) AS std_sales,
       ROUND(STDDEV_POP(Weekly_Sales)/NULLIF(AVG(Weekly_Sales),0)*100,2) AS cv_pct
FROM Walmart
GROUP BY Store
ORDER BY cv_pct DESC
LIMIT 10;
#Correlation / sensitivity between Fuel_Price and Weekly_Sales (beta)
SELECT
  (SUM(Fuel_Price * Weekly_Sales) - SUM(Fuel_Price)*SUM(Weekly_Sales)/COUNT(*))
  /
  (SUM(Fuel_Price * Fuel_Price) - SUM(Fuel_Price)*SUM(Fuel_Price)/COUNT(*)) AS beta_fuel_to_sales
FROM Walmart;
#which store benifits from holiday
WITH agg AS (
  SELECT Store,
         AVG(CASE WHEN Holiday_Flag=1 THEN Weekly_Sales END) AS avg_holiday,
         AVG(CASE WHEN Holiday_Flag=0 THEN Weekly_Sales END) AS avg_nonholiday
  FROM Walmart
  GROUP BY Store
)
SELECT Store, avg_holiday, avg_nonholiday,
       ROUND((avg_holiday - avg_nonholiday) / NULLIF(avg_nonholiday,0) * 100,2) AS pct_uplift
FROM agg
ORDER BY pct_uplift DESC
LIMIT 10;
#top 10% weeks that drive most revenue.
SELECT Store, COUNT(*) AS top_weeks_count
FROM (
  SELECT Store, Weekly_Sales,
         NTILE(10) OVER (PARTITION BY Store ORDER BY Weekly_Sales DESC) AS decile
  FROM Walmart
) t
WHERE decile = 1
GROUP BY Store
ORDER BY top_weeks_count DESC
LIMIT 10;
#summary Dashboard
CREATE TABLE IF NOT EXISTS revenue_summary AS
SELECT
  Store,
  DATE_FORMAT(STR_TO_DATE(Date, '%d-%m-%Y'), '%Y-%m') AS month,
  SUM(Weekly_Sales) AS month_revenue,
  AVG(Weekly_Sales) AS avg_weekly_sales,
  COUNT(*) AS weeks_count
FROM Walmart
GROUP BY Store, month;












