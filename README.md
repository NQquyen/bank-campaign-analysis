# Bank Telemarketing Campaign Analysis: Who to Call, When, and How Often

Personal analytics project on a public dataset (UCI Bank Marketing, a Portuguese
bank, 2008-2010). It is not data from, or a deliverable for, a real client.

## TL;DR
- **Problem:** only 11.7% of 45,211 telemarketing contacts led to a term deposit. Which customers, months and contact intensity are worth the call-centre effort?
- **Approach:** SQL star schema, 15 visualizations, statistical validation, Logistic Regression and XGBoost.
- **Result:** XGBoost ranks customers with test AUC 0.805 (KS 0.489). Contacting the top 30% by score captures 71.2% of subscribers.

![Month](images/04_month_volume_vs_conversion.png)
![Prior outcome](images/06_previous_outcome.png)
![Gains](images/14_decile_gains.png)

## 1. Business problem
Questions:
1 - which segments convert best? 
2 - is effort allocated well across months?
3 - how many contacts per customer are worth making?
4 - can a model rank customers so the call list can be shortened without losing many subscriptions?

## 2. Dataset and data-quality notes
`bank-full.csv`, 45,211 rows, 16 features + target `y` (subscribed). No missing values, no duplicates.
- `pdays = -1` means "not previously contacted"; replaced with NaN plus a `was_contacted_before` flag.
- `unknown` categories (e.g. `contact`, `poutcome`) kept as their own group, not dropped.
- `duration` (call length) is only known after the call, so it is **target leakage**. It is analysed
  but excluded from the models (AUC 0.805 without it vs 0.932 with it).
- No customer ID in the data: `customer_id` is a surrogate row key. `month` is the month of the customer's last contact.

## 3. Data model
Star schema in SQLite: `dim_customer` (demographics, age band, balance band) and `fact_call`
(contact details, campaign history, outcome). Scripts in `sql/01_model.sql`.

![Schema](images/schema.png)

## 4. SQL analysis (`sql/02_analysis.sql`)
| Query | Question |
|---|---|
| Q1 | Conversion and lift by job (CTE, RANK window) |
| Q2 | Volume vs conversion by month |
| Q3 | Conversion and cumulative subscriptions by number of contacts (window functions) |
| Q4 | Outcome of the previous campaign |
| Q5 | Age band x channel (with minimum group size) |
| Q6 | Conversion by balance band |

## 5. Key insights
- Customers whose last contact was in May are 30% of the base but convert at 6.7%; March, September, October and December convert at 44-52% on a small base.
- Customers who subscribed in a previous campaign convert at 64.7%, 7x never-contacted customers.
- Students (28.7%) and retirees (22.8%) convert at 2.5x and 1.9x the average; blue-collar, the largest group, converts at 7.3%.
- 92.6% of subscribers needed four contacts or fewer.
- Conversion rises with balance, from 5.6% (overdrawn) to 16.6% (1,500-3,999 EUR).

## 6. Statistical validation
- Cramér's V: previous outcome 0.31 and month 0.26 are strongest; education, marital status and default are negligible (<= 0.07) despite tiny p-values (large sample).
- Logistic regression odds ratios (reference: May, cellular, blue-collar): previous success 8.7 (95% CI 7.6-10.0); March 4.9; each extra contact 0.92; housing loan 0.58.
- VIF < 1.5 for all numeric predictors: no multicollinearity concern.
- These are associations, not causal effects.

## 7. Modeling
Stratified 80/20 split, 5-fold CV on the training set, no class re-balancing (calibrated probabilities are needed for the profit simulation).

| Model | CV AUC | Test AUC | Gini | KS | PR-AUC | Top-30% capture |
|---|---|---|---|---|---|---|
| Logistic Regression | 0.768 | 0.774 | 0.548 | 0.424 | 0.417 | 65.3% |
| XGBoost | 0.799 | 0.805 | 0.610 | 0.489 | 0.467 | 71.2% |

Accuracy is not used: predicting "no" for everyone is already 88.3% accurate. SHAP summary: `images/13_shap_summary.png`.

## 8. Campaign simulation
Customers ranked by XGBoost score; cost and revenue are **assumptions** (revenue = 20x the cost of one contact).

| Strategy | % customers | % contacts | % subscribers | Profit |
|---|---|---|---|---|
| Contact everyone | 100 | 100 | 100 | [X] |
| Top 30% by score | 30 | [X] | 71.2 | [X] |
| Profit-maximising cut | [X] | [X] | [X] | [X] |

![Profit](images/15_profit_simulation.png)

## 9. Limitations
- Cost and revenue figures are illustrative; replace them with the bank's real economics.
- Historical replay on customers who were already contacted; selection bias is possible. Only an A/B test can confirm the gains.
- A single random split; no out-of-time validation.
- Fewer contacts for non-subscribers may partly reflect reverse causality (people who agreed stopped being called).

## Source
Moro, S., Cortez, P., Rita, P. (2014). A Data-Driven Approach to Predict the Success of
Bank Telemarketing. *Decision Support Systems*, 62, 22-31.