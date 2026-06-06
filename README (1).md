# 📊 Customer Churn Prediction — End-to-End Data Analytics Project

![Python](https://img.shields.io/badge/Python-3.12-blue?style=flat-square&logo=python)
![SQL](https://img.shields.io/badge/SQL-SQLite-orange?style=flat-square&logo=sqlite)
![ML](https://img.shields.io/badge/ML-XGBoost%20%7C%20LogReg%20%7C%20RF%20%7C%20GBM-purple?style=flat-square)
![Excel](https://img.shields.io/badge/Dashboard-Excel%205%20Sheets-green?style=flat-square)
![PowerBI](https://img.shields.io/badge/PowerBI-Guide%20Included-yellow?style=flat-square&logo=powerbi)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen?style=flat-square)

> Telecom sector ke 5,000 customers ka churn predict karne wala **complete end-to-end data science project** — SQL database design se lekar Python ML models, Excel dashboards, aur Power BI guide tak.

---

## 📁 Project Structure

```
customer-churn-project/
│
├── 📊 Customer_Churn_Prediction_Dashboard.xlsx  # Excel dashboard (5 sheets)
├── 🗄️  churn_analysis.sql                       # Full SQL schema + views + 12 queries
├── 📄 customer_churn_scored.csv                 # 5,000 scored customers (Power BI ready)
├── 📄 feature_importance.csv                    # XGBoost feature scores
├── 📄 model_results.csv                         # 4 ML model comparison
└── 📝 README.md                                 # You are here
```

---

## 🔄 End-to-End Pipeline

```
Step 1          Step 2           Step 3          Step 4          Step 5
──────────    ────────────    ────────────    ────────────    ────────────
Generate   →  Load into    →  Run SQL EDA  →  ML Models   →  Excel +
Dataset       SQL Database    12 Queries      4 Algorithms    Power BI
(Python)      5 Tables        3 Views         Predictions     Dashboard
              FOREIGN KEYS    GROUP BY        written back
                              JOINs           to SQL DB
```

---

## 🗄️ SQL Database Design

### 5 Normalized Tables

```sql
customers     — Demographics (Age, Gender, Region, AgeGroup)
contracts     — Subscription (Contract, Tenure, MonthlyCharges)
services      — Products (Internet, Phone, Streaming, Security)
support       — CRM (Complaints, Satisfaction, ResponseDays)
churn_labels  — Target variable (Churn 0/1, TenureGroup)
predictions   — ML output (ChurnProbability, RiskSegment)  ← written back by Python
```

### 3 SQL Views (for Power BI & Excel)
```sql
v_customer_360      — Full JOIN of all 5 tables (5000 rows)
v_churn_by_contract — Churn rate per contract type
v_revenue_at_risk   — Revenue summary per risk segment
```

### 12 EDA Queries
| # | Query | Purpose |
|---|-------|---------|
| Q1 | Overall KPIs | Total customers, churn rate, revenue lost |
| Q2 | By Contract | Month-to-Month vs Annual churn |
| Q3 | By Region | Geographic churn distribution |
| Q4 | By Internet | Fiber vs DSL vs No Internet |
| Q5 | By Satisfaction | CSAT score vs churn rate |
| Q6 | By Tenure | Customer lifecycle cohort analysis |
| Q7 | By Complaints | Complaint count vs churn |
| Q8 | Revenue at Risk | Revenue exposure by charge category |
| Q9 | By Age Group | Demographic churn breakdown |
| Q10 | By Payment | Payment method vs churn |
| Q11 | Region × Contract | Cross-tab matrix |
| Q12 | Top 20 High Risk | Highest churn probability customers |

---

## 🤖 ML Models — Trained on SQL Data

Data loaded directly via SQL JOIN query across all 5 tables:

| Model | Accuracy | Precision | Recall | F1 | ROC-AUC |
|-------|----------|-----------|--------|----|---------|
| **Logistic Regression ⭐** | 0.698 | 0.707 | 0.749 | **0.748** | **0.737** |
| Gradient Boosting | 0.695 | 0.703 | 0.747 | 0.744 | 0.729 |
| Random Forest | 0.672 | 0.682 | 0.729 | 0.737 | 0.710 |
| XGBoost | 0.669 | 0.679 | 0.728 | 0.715 | 0.684 |

> Predictions written **back into SQL** `predictions` table after model training.

---

## 🔑 Top Feature Importances

```
Contract Type        ████████████████████  19.8%
Is High Value        ████████████████      15.5%
Satisfaction Score   ██████████████        14.2%
Internet Service     ████████████          11.8%
Tenure Months        ██████████            10.5%
Monthly Charges      █████████              9.2%
```

---

## 📊 Excel Dashboard — 5 Sheets

| Sheet | Contents |
|-------|----------|
| **Executive Summary** | KPIs, contract/region/risk tables, bar chart — data from SQL |
| **SQL Analysis** | All 12 query results rendered as styled tables + charts |
| **ML Model Performance** | Model comparison, confusion matrix, feature importance |
| **Customer Data (SQL)** | 500 rows from `v_customer_360` view with risk labels |
| **Power BI Guide** | 8-step setup guide with DAX measures |

---

## 📘 Power BI Quick Start

**Import Data:**
```
Power BI Desktop → Get Data → Text/CSV → customer_churn_scored.csv
```

**Key DAX Measures:**
```dax
Churn Rate =
DIVIDE(CALCULATE(COUNTROWS(Table),Table[Churn]=1), COUNTROWS(Table))

Revenue at Risk =
CALCULATE(SUM(Table[MonthlyCharges]),Table[RiskSegment]="High Risk")

Avg Churn Probability = AVERAGE(Table[ChurnProbability])
```

**Connect to SQLite directly:**
```
Power BI → Get Data → ODBC → DSN for SQLite → churn_database.db
→ Load tables: customers, contracts, v_customer_360
```

---

## 🚀 Run This Project

```bash
# Install dependencies
pip install pandas numpy scikit-learn xgboost openpyxl

# Run pipeline in order
python step1_generate_data.py      # Generate 5000 customers
python step2_sql_database.py       # Load into SQLite (5 tables)
python step3_sql_analysis.py       # Run 12 EDA queries
python step4_ml_pipeline.py        # Train 4 models, write predictions to DB
python step5_create_sql_file.py    # Export .sql schema + queries
python step6_build_excel.py        # Build Excel dashboard from SQL
```

---

## 🛠️ Tech Stack

| Tool | Usage |
|------|-------|
| **Python 3.12** | Data generation, ML pipeline, Excel builder |
| **SQLite / SQL** | Normalized database, views, 12 EDA queries |
| **Pandas / NumPy** | Data manipulation & feature engineering |
| **Scikit-learn** | Logistic Regression, Random Forest, Gradient Boosting |
| **XGBoost** | Gradient boosted trees + feature importance |
| **OpenPyXL** | Styled Excel dashboard generation |
| **Power BI** | Business dashboard (guide + DAX included) |

---

⭐ **Star this repo** if you found it useful!

> Made as a complete end-to-end data analytics portfolio project.
