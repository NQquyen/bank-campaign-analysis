-- Q1_conversion_by_job
WITH seg AS (
  SELECT c.job, COUNT(*) AS calls, AVG(f.subscribed) AS conv
  FROM fact_call f JOIN dim_customer c USING (customer_id)
  GROUP BY c.job HAVING COUNT(*) >= 200),
overall AS (SELECT AVG(subscribed) AS avg_conv FROM fact_call)
SELECT job, calls, ROUND(100*conv,2) AS conv_pct,
       ROUND(conv/avg_conv,2) AS lift,
       RANK() OVER (ORDER BY conv DESC) AS rnk
FROM seg, overall ORDER BY rnk;

-- Q2_volume_vs_conversion_by_month
SELECT month, COUNT(*) AS calls, SUM(subscribed) AS wins,
       ROUND(100.0*AVG(subscribed),2) AS conv_pct
FROM fact_call GROUP BY month ORDER BY calls DESC;

-- Q3_diminishing_returns_by_call_number
WITH by_n AS (
  SELECT MIN(campaign, 10) AS nth_call, COUNT(*) AS calls, SUM(subscribed) AS wins
  FROM fact_call GROUP BY MIN(campaign, 10))
SELECT nth_call, calls, ROUND(100.0*wins/calls,2) AS conv_pct,
       ROUND(100.0*SUM(wins) OVER (ORDER BY nth_call) / SUM(wins) OVER (),1) AS cum_wins_pct
FROM by_n ORDER BY nth_call;

-- Q4_previous_campaign_outcome
SELECT poutcome, COUNT(*) AS calls, ROUND(100.0*AVG(subscribed),2) AS conv_pct
FROM fact_call GROUP BY poutcome ORDER BY conv_pct DESC;

-- Q5_age_band_x_channel
SELECT c.age_band, f.channel, COUNT(*) AS calls,
       ROUND(100.0*AVG(f.subscribed),2) AS conv_pct
FROM fact_call f JOIN dim_customer c USING (customer_id)
GROUP BY c.age_band, f.channel HAVING COUNT(*) >= 300
ORDER BY conv_pct DESC LIMIT 10;

-- Q6_conversion_by_balance_band
SELECT balance_band, COUNT(*) AS calls,
       ROUND(100.0*AVG(f.subscribed),2) AS conv_pct
FROM fact_call f JOIN dim_customer c USING (customer_id)
GROUP BY balance_band
ORDER BY CASE balance_band WHEN 'Negative' THEN 1 WHEN '0-499' THEN 2
         WHEN '500-1499' THEN 3 WHEN '1500-3999' THEN 4 ELSE 5 END;

