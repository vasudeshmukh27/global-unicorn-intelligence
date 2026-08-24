# 🌍 Global Unicorn Intelligence

### End-to-End Data Analytics, Statistical Modeling & Business Intelligence

> **Turning 1,074 global unicorn records into a decision-ready intelligence platform with Python, PostgreSQL, SQL, statistical analysis, and Tableau.**

---

## 🚀 Project at a Glance

**Global Unicorn Intelligence** is an end-to-end analytics project built to understand the structure, economics, geography, investor landscape, and valuation drivers of the global unicorn ecosystem.

Instead of stopping at descriptive dashboards, the project follows a complete analytical lifecycle:

**Raw Data → Data Quality → Relational Modeling → Analytical SQL → Statistical Inference → Tableau Intelligence**

| Metric | Result |
|---|---:|
| 🦄 Unicorn Companies | **1,074** |
| 🌎 Countries | **46** |
| 💰 Total Valuation | **$3.71T** |
| 💵 Total Funding | **$591.8B** |
| 🏆 Decacorns | **61** |
| 🤝 Company–Investor Relationships | **3,049** |
| 🏦 Unique Investors | **1,247** |
| 📅 Unicorn Years | **2007–2022** |
| 🚀 2021 Boom Cohort | **520 companies** |

---

# 🎯 Business Objective

The project is designed around five practical questions:

### 01 · Market Structure
**Where are unicorns concentrated?**

Identify the countries and continents that dominate unicorn creation and valuation.

### 02 · Industry Strategy
**Which industries are most attractive and strategically promising?**

Compare unicorn scale, valuation, decacorn formation, cohort exposure, and composite opportunity scores.

### 03 · Investor Intelligence
**Which investors have the broadest and most valuable unicorn exposure?**

Evaluate portfolio breadth, valuation exposure, geographic reach, and co-investment relationships.

### 04 · Cohort Economics
**How did unicorn economics change across market eras?**

Compare pre-boom, boom, expansion, pandemic, and snapshot cohorts across valuation, funding, multiples, and capital efficiency.

### 05 · Valuation Drivers
**What factors are statistically associated with unicorn valuation?**

Go beyond correlation with OLS, robust standard errors, sensitivity analysis, and model comparison.

---

# 🏗️ End-to-End Architecture

```text
                         RAW DATA
                            │
                            ▼
                 ┌────────────────────┐
                 │ Data Cleaning & QA │
                 │ Missingness        │
                 │ Duplicates         │
                 │ Entity Resolution  │
                 │ Geography Checks   │
                 └─────────┬──────────┘
                           │
                           ▼
                 ┌────────────────────┐
                 │    PostgreSQL      │
                 │                    │
                 │ staging            │
                 │ analytics          │
                 └─────────┬──────────┘
                           │
                ┌──────────┼──────────┐
                │          │          │
                ▼          ▼          ▼
         Analytical SQL  Statistics  BI Views
         KPIs & Metrics  OLS/HC3     Tableau
                │          │          │
                └──────────┼──────────┘
                           ▼
                  6 Tableau Dashboards
                           │
                           ▼
                 Business Intelligence
```

---

# 🗄️ Data Model

The project uses a relational analytical model instead of a single flat table.

```text
                         dim_company
                              │
                              │
             ┌────────────────┴────────────────┐
             │                                 │
             ▼                                 ▼
     dim_industry                       dim_geography
             │                                 │
             └────────────────┬────────────────┘
                              │
                              ▼
                    fact_company_metrics
                              │
                              │
                    bridge_company_investor
                              │
                              ▼
                       dim_investor
```

### Core analytical structures

| Object | Purpose |
|---|---|
| `dim_company` | Company identity, unicorn year, cohort, industry and geography keys |
| `dim_industry` | Standardized industry taxonomy |
| `dim_geography` | Country and continent reference data |
| `dim_investor` | Standardized investor dimension |
| `fact_company_metrics` | Valuation, funding, efficiency and derived company metrics |
| `bridge_company_investor` | Many-to-many company/investor relationships |

---

# 🧹 Data Quality Engineering

Data quality was treated as a dedicated analytical stage.

### Checks performed

- Duplicate company IDs
- Duplicate company–investor pairs
- Investor name normalization
- Missing industry, geography and valuation fields
- Country–continent consistency
- Unicorn-year consistency
- Decacorn and mega-unicorn validation
- Capital-efficiency classification
- Referential integrity
- Final row-count reconciliation

### Examples of reconciled issues

The data-quality log captured issues including:

- Duplicate investor entries within a company
- Duplicate company–investor relationships
- Investor-name casing and formatting differences
- A country/continent inconsistency involving **South Africa**
- A founding-year chronological inconsistency requiring source reconciliation

### Final relationship checks

```text
Companies                         1,074
Unique Company IDs                1,074
Company–Investor Relationships    3,049
Unique Investors                  1,247
Duplicate Relationships               0
```

---

# 🧮 Analytical Features

The project derives business-oriented features from the cleaned dataset.

### Cohort segmentation

- **Pre-Boom**
- **Unicorn Boom**
- **Expansion**
- **Pandemic Transition**
- **Snapshot / Partial Cohort**

### Maturity segmentation

- Early Scaler
- Fast Scaler
- Established Scaler
- Mature / Legacy

### Capital-efficiency segmentation

- High Efficiency
- Moderate Efficiency
- Lower Efficiency
- Not Available

### Additional metrics

- Company age at unicorn
- Time to unicorn
- Valuation/funding multiple
- Decacorn flag
- Mega-unicorn flag
- 2021 boom share
- Industry attractiveness score
- Strategic opportunity score
- Geographic coverage
- Investor portfolio breadth
- Country and industry concentration

---

# 📊 Statistical Analysis

A major objective was to move from **descriptive BI to evidence-based inference**.

## 1. Pre-Boom vs 2021 Boom

A two-sided Mann–Whitney U test was used to compare the valuation distributions.

```text
U statistic    = 36,410.5
p-value        = 0.01085
Rank-biserial   = 0.1385
```

The result provides evidence that the two cohort distributions differ statistically.

---

## 2. Correlation Analysis

### Funding ↔ Valuation

```text
Log-scale Pearson correlation ≈ 0.5995
```

This is the strongest simple relationship observed in the core valuation analysis.

### Company Age ↔ Valuation

```text
Correlation ≈ 0.0065
```

### Time to Unicorn ↔ Valuation

```text
Rank correlation ≈ -0.011
```

The contrast is important:

> **Funding has a meaningful relationship with valuation, while company age and time-to-unicorn show negligible relationships in this dataset.**

---

# 📈 OLS Regression

The analysis compared progressively richer valuation models.

| Model | R² | Adjusted R² | AIC |
|---|---:|---:|---:|
| Funding only | 0.3594 | 0.3588 | 2133.81 |
| Funding + Time | 0.3594 | 0.3582 | 2135.80 |
| Funding + Time + Cohort | 0.3726 | 0.3690 | 2121.81 |
| **Funding + Time + Cohort + Industry** | **0.4087** | **0.3973** | **2086.91** |

### Final model specification

```text
log_valuation ~
    log_funding
    + time_to_unicorn
    + C(unicorn_cohort)
    + C(industry_id)
```

The final model used **HC3 heteroscedasticity-robust standard errors**.

### Selected coefficients

| Variable | Coefficient | p-value |
|---|---:|---:|
| `log_funding` | **+0.5789** | <0.001 |
| `time_to_unicorn` | -0.0027 | 0.584 |
| 2021 Boom cohort | **-0.1866** | 0.0038 |
| Internet software & services | **+0.2249** | 0.0045 |
| Fintech | **+0.2076** | 0.0102 |
| Supply chain, logistics, & delivery | **-0.2720** | 0.0066 |
| Auto & transportation | **-0.3730** | 0.0210 |

### Core interpretation

The final model explains approximately **40.9% of variation in log valuation**.

Funding remains strongly associated with valuation after controlling for cohort and industry.

Adding cohort and industry improves explanatory power over the funding-only specification.

> **Important:** these are statistical associations, not causal estimates.

---

# 🛡️ Robustness & Sensitivity Analysis

The project also tested whether the key conclusions depended on a single influential observation.

The workflow included:

- HC3 robust standard errors
- Influence diagnostics
- Cook's distance
- Removal of the most influential observation
- Coefficient comparison before and after removal

### Funding coefficient

```text
Original model       0.5789
Sensitivity model    0.6147
```

### 2021 Boom coefficient

```text
Original model      -0.1866
Sensitivity model   -0.1728
```

The main directional conclusions remained stable.

---

# 📊 Tableau Intelligence Suite

The final BI layer contains **six dashboards**, each answering a different management question.

---

## 01 · Executive Market Overview

**Purpose:** Global ecosystem snapshot.

### Included
- Total unicorns
- Total valuation
- Total funding
- Total decacorns
- Total countries
- New unicorns by year
- Top countries by unicorn count
- Industry attractiveness

**Dashboard:** `01_executive_overview.png`

---

## 02 · Industry & Market Intelligence

**Purpose:** Industry attractiveness, strategic opportunity and market structure.

### Included
- Strategic opportunity ranking
- Industry attractiveness ranking
- Unicorn count vs average valuation
- Decacorn rate by industry
- 2021 boom share by industry

**Dashboard:** `02_industry_market.png`

---

## 03 · Geographic Market Intelligence

**Purpose:** Geographic concentration and valuation power centers.

### Included
- Global unicorn concentration map
- Top countries by unicorn count
- Top countries by valuation
- Country valuation share
- Unicorn count by continent
- Valuation by continent

**Dashboard:** `03_geographic_market.png`

---

## 04 · Investor Intelligence

**Purpose:** Investor exposure, reach and co-investment behavior.

### Included
- Top investors by unicorn count
- Largest portfolio valuation
- Investor portfolio breadth
- Industries backed
- Countries backed
- Co-investment matrix

**Dashboard:** `04_investor_intelligence.png`

---

## 05 · Cohort & Capital Efficiency

**Purpose:** Compare unicorn economics across market cohorts.

### Included
- Cohort performance
- Valuation distribution
- Capital-efficiency mix
- Cohort × efficiency heatmap
- Valuation/funding multiple by cohort

**Dashboard:** `05_cohort_capital_efficiency.png`

---

## 06 · Valuation Drivers & Statistical Evidence

**Purpose:** Translate statistical analysis into executive-friendly evidence.

### Included
- Model R²
- Funding coefficient
- Funding correlation
- 2021 Boom coefficient
- Funding vs valuation
- Company age vs valuation
- Time to unicorn vs valuation
- Valuation/funding multiple by cohort

**Dashboard:** `06_valuation_drivers.png`

---

# 🧭 Key Findings

## 🇺🇸 1. Unicorn creation is highly concentrated

The United States accounts for approximately **52.3% of unicorns** in the dataset.

The top three countries account for roughly **74.5%** of unicorn count.

---

## 💰 2. Funding is the strongest valuation signal

The final regression produces a funding coefficient of approximately **+0.579**, with very strong statistical significance.

The log funding–valuation correlation is approximately **0.60**.

---

## 🚀 3. 2021 was an extreme formation year

The 2021 cohort contains **520 unicorns**, dramatically larger than surrounding annual cohorts in the historical dataset.

---

## 🏭 4. Industry matters beyond funding

The full model improves from approximately **35.9% R²** with funding alone to **40.9% R²** after adding cohort and industry information.

---

## ⏱️ 5. Age is not a strong valuation driver here

Company age and time-to-unicorn show near-zero correlations with valuation, and time-to-unicorn is not statistically significant in the final multivariate model.

---

# 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Data Preparation | Python, Pandas, NumPy |
| Data Quality | Python, Pandas, validation checks |
| Database | PostgreSQL 18 |
| Analytics | SQL |
| Statistical Testing | SciPy |
| Regression | Statsmodels |
| Robust Inference | HC3 standard errors |
| Visualization | Tableau |
| Notebook | Jupyter |
| Version Control | Git / GitHub |

---

# 📁 Repository Structure

```text
global-unicorn-intelligence/
│
├── README.md
│
├── data/
│   └── README.md
│
├── sql/
│   ├── 01_schema.sql
│   ├── 02_*.sql
│   ├── 03_*.sql
│   ├── 04_*.sql
│   ├── 05_*.sql
│   ├── 06_*.sql
│   ├── 07_analytical_views.sql
│   └── 08_tableau_views.sql
│
├── analysis/
│   ├── statistical_analysis.ipynb
│   └── regression_results/
│
├── tableau/
│   └── Global_Unicorn_Intelligence.twbx
│
├── dashboards/
│   ├── 01_executive_overview.png
│   ├── 02_industry_market.png
│   ├── 03_geographic_market.png
│   ├── 04_investor_intelligence.png
│   ├── 05_cohort_capital_efficiency.png
│   └── 06_valuation_drivers.png
│
└── docs/
    ├── data_dictionary.md
    └── data_quality_log.md
```

> Update individual filenames to exactly match the files you commit.

---

# ▶️ Getting Started

## 1. Clone

```bash
git clone https://github.com/<your-username>/global-unicorn-intelligence.git
cd global-unicorn-intelligence
```

## 2. Create a Python environment

```bash
python3 -m venv .venv
source .venv/bin/activate
```

## 3. Install dependencies

```bash
pip install pandas numpy scipy statsmodels matplotlib seaborn jupyter
```

## 4. Create PostgreSQL database

```sql
CREATE DATABASE global_unicorn_intelligence;
```

Then:

```sql
CREATE SCHEMA staging;
CREATE SCHEMA analytics;
```

Run the SQL scripts in dependency order.

## 5. Open Tableau

Open:

```text
tableau/Global_Unicorn_Intelligence.twbx
```

The Tableau workbook is designed around the analytical views produced in PostgreSQL.

---

# ⚠️ Limitations

This project is intended for **portfolio, analytical and educational purposes**, not investment advice.

Key limitations:

- The dataset represents a historical snapshot rather than a live market feed.
- Reported valuation and funding figures may contain source-level measurement limitations.
- Some records required entity normalization and reconciliation.
- Regression coefficients should not be interpreted as causal effects.
- Industry coefficients are relative to the model's reference category.
- The analysis reflects the available historical coverage rather than today's unicorn market.

---

# 🔮 Future Enhancements

Potential next iterations:

- Automated data ingestion and refresh pipelines
- Live or periodically refreshed unicorn data
- Investor network centrality and graph analysis
- Survival analysis for time-to-unicorn outcomes
- Hierarchical valuation models
- Nonlinear machine-learning valuation models
- SHAP-based driver analysis
- Industry-level forecasting
- Cloud deployment with managed PostgreSQL
- Automated Tableau extract refresh

---

# 💼 Why This Project Is Different

This project is not just a Tableau dashboard.

It demonstrates the full chain:

```text
                    DATA
                     ↓
                DATA QUALITY
                     ↓
             RELATIONAL MODEL
                     ↓
               ANALYTICAL SQL
                     ↓
            STATISTICAL INFERENCE
                     ↓
             ROBUSTNESS TESTS
                     ↓
             BUSINESS INSIGHTS
                     ↓
             EXECUTIVE DASHBOARD
```

The result is a portfolio project that demonstrates practical capability across:

**Data Analytics · SQL · PostgreSQL · Statistics · BI · Data Storytelling · Business Analysis**

---

# 👤 Author

## Vasu Deshmukh

**B.Tech — Electronics & Computer Engineering, Mahindra University**

Interested in:

- Data Analytics
- Business Intelligence
- Statistical Modeling
- AI-powered Analytics

---

## ⭐ Project Philosophy

> **Good analytics doesn't stop at finding what happened.  
> It explains why it matters.**

