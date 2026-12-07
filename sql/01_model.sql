DROP TABLE IF EXISTS dim_customer;
CREATE TABLE dim_customer AS
SELECT customer_id, age,
  CASE WHEN age<25 THEN '<25' WHEN age<35 THEN '25-34' WHEN age<45 THEN '35-44'
       WHEN age<55 THEN '45-54' WHEN age<65 THEN '55-64' ELSE '65+' END AS age_band,
  job, marital, education, "default" AS credit_default, balance,
  CASE WHEN balance<0 THEN 'Negative' WHEN balance<500 THEN '0-499'
       WHEN balance<1500 THEN '500-1499' WHEN balance<4000 THEN '1500-3999'
       ELSE '4000+' END AS balance_band,
  housing, loan
FROM stg_bank;

DROP TABLE IF EXISTS fact_call;
CREATE TABLE fact_call AS
SELECT customer_id, contact AS channel, month, day AS day_of_month,
       campaign, pdays, previous, poutcome, was_contacted_before,
       duration, y AS subscribed
FROM stg_bank;
