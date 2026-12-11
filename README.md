# Retail Sales Analysis | PostgreSQL & SQL Portfolio Project

A retail transaction analysis built with **PostgreSQL** and **SQL**, focused on sales performance, customer behaviour, product categories and purchasing patterns. The project demonstrates a reproducible PostgreSQL workflow: inspect source data, audit missing values, prepare an analysis-ready table and answer business questions using SQL queries.

## Project at a glance

| Item | Details |
|---|---|
| Database management system | PostgreSQL |
| Query language | SQL |
| Source records | 2,000 |
| Analysis-ready records | 1,987 |
| Excluded incomplete records | 13 |
| Date range | 1 January 2022 – 31 December 2023 |
| Product categories | Beauty, Clothing, Electronics |
| Distinct customers in retained data | 155 |

## Business questions

The analysis investigates:

1. Transactions recorded on a selected date.
2. Clothing purchases above a specified quantity during November 2022.
3. Revenue, units sold and average transaction value by category.
4. Average customer age by category.
5. Transactions with a value above 1,000.
6. Transaction volume and revenue by gender and category.
7. Monthly revenue trends and the highest-revenue month in each year.
8. The five highest-spending customers.
9. Unique customers purchasing from each category.
10. Transaction volume across morning, afternoon and evening shifts.

The monthly “best-selling” month is defined by **total revenue**. Average transaction value is reported separately so the two measures are not conflated.

## Repository structure

```text
.
├── analysis.sql
├── data/
│   └── retail_sales.csv
└── README.md
```

## Dataset and data preparation

The supplied dataset contains 2,000 transaction rows across 2022 and 2023. Its original CSV header contained the misspelling `quantiy`; the portfolio copy corrects this to `quantity` so it matches the PostgreSQL table schema. The values and records are otherwise retained in the project copy.

The staging table is loaded first so missing values can be measured before filtering. Thirteen records contain at least one missing field: ten have a missing age, while three have missing quantity, price, cost and sale values. The analysis table retains 1,987 complete records. The original missing values are not imputed because there is not enough evidence to infer them reliably.

## Key findings

The following figures were calculated from the complete records in the supplied CSV:

- **Total revenue:** 908,230 across 1,987 retained transactions.
- **Average transaction value:** 457.09.
- **Category revenue:** Electronics 311,445; Clothing 309,995; Beauty 286,790.
- **Transaction volume:** Clothing 698; Electronics 678; Beauty 611.
- **Customer count:** 155 distinct customers.
- **High-value transactions:** 306 transactions exceeded 1,000.
- **Time-of-day distribution:** Evening 1,062; Morning 548; Afternoon 377.
- **Highest monthly revenue:** December 2022, with 71,880.

These are descriptive results for this historical dataset, not forecasts or claims about current retail performance.

## How to run

### 1. Install PostgreSQL

Install PostgreSQL and ensure the command-line client `psql` is available.

### 2. Clone the repository

```bash
git clone https://github.com/SiyaKupiso/SQL_Project1_Retail-Sales-Analysis.git
cd SQL_Project1_Retail-Sales-Analysis
```

### 3. Create the database

```bash
createdb retail_sales_analysis
```

Alternatively, create a database named `retail_sales_analysis` using pgAdmin.

### 4. Run the analysis

From the repository root:

```bash
psql -d retail_sales_analysis -f analysis.sql
```

The script creates a staging table, imports the CSV, reports missing values, builds the clean analysis table and runs the documented SQL queries in PostgreSQL. The `\\copy` command uses a relative path, so run it from the repository root.

## Skills demonstrated

- PostgreSQL database workflow and table design
- SQL querying in PostgreSQL
- CSV import and staging-table workflow
- Data-quality checks and NULL handling
- Filtering, aggregation and grouping
- Date/time analysis
- Common table expressions (CTEs)
- Window functions (`RANK`)
- Customer and category segmentation
- Translating business questions into SQL queries

## Limitations and next steps

- The dataset is historical and relatively small; findings should not be generalised to a current retail business.
- Incomplete records are excluded rather than imputed. This can introduce bias if missingness is systematic.
- Revenue is analysed as supplied in `total_sale`; the project does not independently validate the source's pricing or accounting definitions.
- A useful next iteration would add a documented data dictionary, an executive dashboard and deeper cohort or repeat-purchase analysis.

## Author

**Siyabonga Kupiso**  
Cape Town, South Africa

- [LinkedIn](https://www.linkedin.com/in/siyabonga-kupiso)
- [GitHub](https://github.com/SiyaKupiso)
- [Credly](https://www.credly.com/users/siyabonga-kupiso)

