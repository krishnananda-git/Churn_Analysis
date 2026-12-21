# Customer Churn Analysis: Telco

An end-to-end analysis of why telecom customers leave, built with **MySQL, Python and Power BI**.

## Problem
A telecom company is losing customers. This project finds **who is leaving, why, and what the business can do about it**.

## Dataset
Telco Customer Churn (Kaggle, IBM sample data): **7,043 customers** and 20 features covering demographics, services, contract, billing and churn status.

## Tools
| Stage | Tool |
|---|---|
| Storage and analysis | MySQL |
| Cleaning and EDA | Python (pandas, matplotlib, seaborn) in Jupyter |
| Dashboard | Power BI |
| First look | Excel |

## Approach
1. **Loaded** the raw data into MySQL.
2. **Cleaned** it into a new table (`telco_clean`): converted the blank `TotalCharges` values (new customers with zero tenure) to 0 and stored the column as numeric, standardised yes/no columns, merged "No phone service" and "No internet service" into "No", and added a `churn_flag` column.
3. **Analysed** churn by segment with SQL.
4. **Explored and visualised** the patterns in Python.
5. **Built an interactive dashboard** in Power BI with KPI cards, charts and slicers.

## Dashboard
![Dashboard](dashboard/dashboard_overview.png)

## Key Findings
| Finding | Number |
|---|---|
| Overall churn rate | **26.5%** (1,869 of 7,043 customers) |
| Monthly revenue lost to churn | **about $139K of $456K (30.5%)** |
| Churn on month-to-month contracts | **42.7%** (vs 11.3% one-year, 2.8% two-year) |
| Share of all churners on month-to-month | **88%** |
| Churn in the first 12 months | **47.4%** (falls to 9.5% after 4 years) |
| Churn with electronic check payment | **45.3%** (15 to 19% for other methods) |
| Fiber optic customers without tech support | **49.4%** (22.6% with tech support) |

Even among month-to-month customers only, electronic check users churn at **53.7%**, versus about 32 to 34% for other payment methods, so payment method matters beyond contract type.

## Predictive Model
Trained logistic regression and random forest models on 80% of customers
and tested them on the remaining 20% (1,409 customers).

| Model | ROC-AUC | Churn Recall | Churn Precision |
|---|---|---|---|
| Logistic Regression | 0.842 | 0.786 | 0.507 |
| Random Forest | 0.846 | 0.786 | 0.537 |

The models performed almost the same, so logistic regression was chosen
for its explainability. It catches about 79% of churners.

Customers were scored and grouped into risk segments:

| Segment | Customers | Actual churn rate |
|---|---|---|
| Low | 3,594 | 6.7% |
| Medium | 1,668 | 30.6% |
| High | 1,781 | 62.8% |

The High-risk segment is 25% of customers but holds about 60% of all
churners, so retention offers can be targeted at it first.

![Churn drivers](images/churn_drivers.png)

## Recommendations
- Offer discounts or perks to move **month-to-month customers onto annual contracts**.
- Build a **first-year onboarding and check-in programme**, since nearly half of early customers leave.
- Encourage **electronic check users to switch to automatic payment**, for example with a small bill credit.
- **Bundle tech support** for fiber optic customers, who show the highest churn.

## Limitations

- The SQL and Python findings show **associations, not proven causes**. The
  model predicts who is likely to leave, but it can't prove that a discount
  would keep them. Retention offers should be tested (for example with an A/B test).
- The dataset is a **single snapshot** with no dates, so churn trends over time
  can't be analysed.
- Risk segments were scored on the full dataset, including customers the model
  trained on, so they look slightly better than they would on new customers.
  Model performance (ROC-AUC 0.84, 79% recall) is reported on the held-out test set.
- Some features move together (tenure, monthly charges and total charges),
  so individual model coefficients for those should not be read literally.

## Repository Structure
```
customer-churn-analysis/
data/
├── Raw_data/
│   ├── IT_customer_churn.xlsx     
│   └── Telco_churn.csv              
└── Processed_daat/
    └── telco_clean.csv             
├── SQL/           telco_sql_analysis.sql
├── Notebook/     churn_eda.ipynb
├── dashboard/     churn_dashboard.pbix ,dashboard_overview.png
├── images/         EDA charts
└── README.md
```

## How to Reproduce
1. Create a MySQL database (`churn_db`) and import the dataset into a `telco_churn` table.
2. Run `telco_sql_analysis` to build `telco_clean`and for the segment analysis.
3. Open `Notebook/churn_eda.ipynb`, enter your MySQL password when prompted, and run the cells.
4. Open `dashboard/churn_dashboard.pbix` in Power BI Desktop.
