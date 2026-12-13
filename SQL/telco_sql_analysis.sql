CREATE DATABASE churn_db;
USE churn_db;

CREATE TABLE telco_churn (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    gender VARCHAR(10),
    SeniorCitizen TINYINT,
    Partner VARCHAR(5),
    Dependents VARCHAR(5),
    tenure INT,
    PhoneService VARCHAR(5),
    MultipleLines VARCHAR(25),
    InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(25),
    OnlineBackup VARCHAR(25),
    DeviceProtection VARCHAR(25),
    TechSupport VARCHAR(25),
    StreamingTV VARCHAR(25),
    StreamingMovies VARCHAR(25),
    Contract VARCHAR(20),
    PaperlessBilling VARCHAR(5),
    PaymentMethod VARCHAR(30),
    MonthlyCharges DECIMAL(8,2),
    TotalCharges VARCHAR(20),
    Churn VARCHAR(5)
);


USE churn_db;

SELECT COUNT(*) FROM telco_churn;                

SELECT * FROM telco_churn LIMIT 10;                
SELECT Churn, COUNT(*) AS customers
FROM telco_churn
GROUP BY Churn; 

SELECT COUNT(*) AS blank_rows
FROM telco_churn
WHERE TRIM(TotalCharges) = '' OR TotalCharges IS NULL;   


-- Any blank or NULL values in the key text columns
SELECT
  SUM(gender = '' OR gender IS NULL) AS gender_blank,
  SUM(Contract = '' OR Contract IS NULL) AS contract_blank,
  SUM(Churn = '' OR Churn IS NULL) AS churn_blank,
  SUM(MonthlyCharges IS NULL) AS monthly_null
FROM telco_churn;

-- Confirm the 11 blank TotalCharges rows are all new customers
SELECT customer_id, tenure, MonthlyCharges, TotalCharges
FROM telco_churn
WHERE TRIM(TotalCharges) = '';


CREATE TABLE telco_clean AS
SELECT
  customer_id,
  gender,
  CASE WHEN SeniorCitizen = 1 THEN 'Yes' ELSE 'No' END AS SeniorCitizen,
  Partner,
  Dependents,
  tenure,
  PhoneService,
  CASE WHEN MultipleLines = 'No phone service' THEN 'No' ELSE MultipleLines END AS MultipleLines,
  InternetService,
  CASE WHEN OnlineSecurity = 'No internet service' THEN 'No' ELSE OnlineSecurity END AS OnlineSecurity,
  CASE WHEN OnlineBackup = 'No internet service' THEN 'No' ELSE OnlineBackup END AS OnlineBackup,
  CASE WHEN DeviceProtection = 'No internet service' THEN 'No' ELSE DeviceProtection END AS DeviceProtection,
  CASE WHEN TechSupport = 'No internet service' THEN 'No' ELSE TechSupport END AS TechSupport,
  CASE WHEN StreamingTV = 'No internet service' THEN 'No' ELSE StreamingTV END AS StreamingTV,
  CASE WHEN StreamingMovies = 'No internet service' THEN 'No' ELSE StreamingMovies END AS StreamingMovies,
  Contract,
  PaperlessBilling,
  PaymentMethod,
  MonthlyCharges,
  CASE WHEN TRIM(TotalCharges) = '' THEN 0
       ELSE CAST(TotalCharges AS DECIMAL(10,2)) END AS TotalCharges,
  Churn,
  CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END AS churn_flag
FROM telco_churn;



SELECT COUNT(*) FROM telco_clean;                          -- 7043

SELECT SUM(TotalCharges) FROM telco_clean;                 -- should work, since it's numeric now

SELECT OnlineSecurity, COUNT(*) FROM telco_clean
GROUP BY OnlineSecurity;                                   -- only Yes and No now

SELECT ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_clean;               
                           
                           
SELECT
  COUNT(*) AS total_customers,
  SUM(churn_flag) AS churned_customers,
  ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct,
  ROUND(SUM(MonthlyCharges), 2) AS total_monthly_revenue,
  ROUND(SUM(CASE WHEN churn_flag = 1 THEN MonthlyCharges ELSE 0 END), 2) AS monthly_revenue_lost
FROM telco_clean;

SELECT
  Contract,
  COUNT(*) AS customers,
  SUM(churn_flag) AS churned,
  ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_clean
GROUP BY Contract
ORDER BY churn_rate_pct DESC;


SELECT
  CASE
    WHEN tenure <= 12 THEN '1. 0-12 months'
    WHEN tenure <= 24 THEN '2. 13-24 months'
    WHEN tenure <= 48 THEN '3. 25-48 months'
    ELSE '4. 49+ months'
  END AS tenure_group,
  COUNT(*) AS customers,
  ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_clean
GROUP BY tenure_group
ORDER BY tenure_group;


SELECT
  PaymentMethod,
  COUNT(*) AS customers,
  ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_clean
GROUP BY PaymentMethod
ORDER BY churn_rate_pct DESC;

SELECT
  InternetService,
  TechSupport,
  COUNT(*) AS customers,
  ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_clean
GROUP BY InternetService, TechSupport
ORDER BY churn_rate_pct DESC;