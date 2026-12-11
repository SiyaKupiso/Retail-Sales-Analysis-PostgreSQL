/*
Retail Sales Analysis
Database: PostgreSQL
Dataset: 2,000 source rows covering 2022-01-01 to 2023-12-31.

Run from the repository root:
  psql -d retail_sales_analysis -f analysis.sql

Create the database once before the first run:
  createdb retail_sales_analysis

The CSV is loaded into a staging table first. Incomplete rows are audited
and excluded from the analytical table; the source CSV is not silently altered.
*/

DROP TABLE IF EXISTS retail_sales;
DROP TABLE IF EXISTS retail_sales_staging;

CREATE TABLE retail_sales_staging (
    transactions_id INTEGER,
    sale_date DATE,
    sale_time TIME,
    customer_id INTEGER,
    gender VARCHAR(15),
    age INTEGER,
    category VARCHAR(30),
    quantity INTEGER,
    price_per_unit NUMERIC(10, 2),
    cogs NUMERIC(10, 2),
    total_sale NUMERIC(12, 2)
);

-- Run psql from the repository root so this relative path resolves.
\copy retail_sales_staging FROM 'data/retail_sales.csv' WITH (FORMAT csv, HEADER true, NULL '');

-- 1. Source-data audit
SELECT COUNT(*) AS source_rows FROM retail_sales_staging;

SELECT
    COUNT(*) FILTER (WHERE transactions_id IS NULL) AS missing_transaction_id,
    COUNT(*) FILTER (WHERE sale_date IS NULL) AS missing_sale_date,
    COUNT(*) FILTER (WHERE sale_time IS NULL) AS missing_sale_time,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE gender IS NULL) AS missing_gender,
    COUNT(*) FILTER (WHERE age IS NULL) AS missing_age,
    COUNT(*) FILTER (WHERE category IS NULL) AS missing_category,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS missing_quantity,
    COUNT(*) FILTER (WHERE price_per_unit IS NULL) AS missing_price_per_unit,
    COUNT(*) FILTER (WHERE cogs IS NULL) AS missing_cogs,
    COUNT(*) FILTER (WHERE total_sale IS NULL) AS missing_total_sale
FROM retail_sales_staging;

-- 2. Create the analysis table from complete records only.
CREATE TABLE retail_sales (
    transactions_id INTEGER PRIMARY KEY,
    sale_date DATE NOT NULL,
    sale_time TIME NOT NULL,
    customer_id INTEGER NOT NULL,
    gender VARCHAR(15) NOT NULL,
    age INTEGER NOT NULL CHECK (age >= 0),
    category VARCHAR(30) NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price_per_unit NUMERIC(10, 2) NOT NULL CHECK (price_per_unit >= 0),
    cogs NUMERIC(10, 2) NOT NULL CHECK (cogs >= 0),
    total_sale NUMERIC(12, 2) NOT NULL CHECK (total_sale >= 0)
);

INSERT INTO retail_sales
SELECT
    transactions_id, sale_date, sale_time, customer_id, gender, age,
    category, quantity, price_per_unit, cogs, total_sale
FROM retail_sales_staging
WHERE transactions_id IS NOT NULL
  AND sale_date IS NOT NULL
  AND sale_time IS NOT NULL
  AND customer_id IS NOT NULL
  AND gender IS NOT NULL
  AND age IS NOT NULL
  AND category IS NOT NULL
  AND quantity IS NOT NULL
  AND price_per_unit IS NOT NULL
  AND cogs IS NOT NULL
  AND total_sale IS NOT NULL;

-- 3. Cleaning impact
SELECT
    (SELECT COUNT(*) FROM retail_sales_staging) AS source_rows,
    (SELECT COUNT(*) FROM retail_sales) AS retained_rows,
    (SELECT COUNT(*) FROM retail_sales_staging)
      - (SELECT COUNT(*) FROM retail_sales) AS excluded_rows;

-- 4. Basic exploration
SELECT COUNT(*) AS transaction_count FROM retail_sales;
SELECT COUNT(DISTINCT customer_id) AS unique_customers FROM retail_sales;
SELECT DISTINCT category FROM retail_sales ORDER BY category;
SELECT MIN(sale_date) AS first_sale, MAX(sale_date) AS last_sale
FROM retail_sales;

-- 5. Business question 1: transactions on 5 November 2022.
SELECT *
FROM retail_sales
WHERE sale_date = DATE '2022-11-05'
ORDER BY sale_time;

-- 6. Business question 2: clothing transactions with more than four items
-- during November 2022.
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantity > 4
  AND sale_date >= DATE '2022-11-01'
  AND sale_date < DATE '2022-12-01'
ORDER BY sale_date, sale_time;

-- 7. Business question 3: category-level sales performance.
SELECT
    category,
    COUNT(*) AS transaction_count,
    SUM(quantity) AS units_sold,
    SUM(total_sale) AS revenue,
    ROUND(AVG(total_sale), 2) AS average_transaction_value
FROM retail_sales
GROUP BY category
ORDER BY revenue DESC;

-- 8. Business question 4: average customer age for Beauty and all categories.
SELECT
    category,
    ROUND(AVG(age), 1) AS average_customer_age
FROM retail_sales
WHERE category = 'Beauty'
GROUP BY category;

SELECT
    category,
    ROUND(AVG(age), 1) AS average_customer_age
FROM retail_sales
GROUP BY category
ORDER BY category;

-- 9. Business question 5: high-value transactions above 1,000.
SELECT *
FROM retail_sales
WHERE total_sale > 1000
ORDER BY total_sale DESC;

-- 10. Business question 6: transaction count by gender and category.
SELECT
    category,
    gender,
    COUNT(*) AS transaction_count,
    SUM(total_sale) AS revenue
FROM retail_sales
GROUP BY category, gender
ORDER BY category, gender;

-- 11. Business question 7: monthly revenue and average transaction value.
-- "Best-selling month" is defined here by total revenue, not average basket value.
WITH monthly_performance AS (
    SELECT
        DATE_TRUNC('month', sale_date)::DATE AS sales_month,
        COUNT(*) AS transaction_count,
        SUM(total_sale) AS monthly_revenue,
        AVG(total_sale) AS average_transaction_value
    FROM retail_sales
    GROUP BY DATE_TRUNC('month', sale_date)
),
ranked_months AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY EXTRACT(YEAR FROM sales_month)
            ORDER BY monthly_revenue DESC
        ) AS revenue_rank
    FROM monthly_performance
)
SELECT
    EXTRACT(YEAR FROM sales_month)::INTEGER AS sales_year,
    TO_CHAR(sales_month, 'Mon') AS month_name,
    transaction_count,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(average_transaction_value, 2) AS average_transaction_value,
    revenue_rank
FROM ranked_months
WHERE revenue_rank = 1
ORDER BY sales_year;

-- Full monthly trend for charting or further analysis.
SELECT
    DATE_TRUNC('month', sale_date)::DATE AS sales_month,
    COUNT(*) AS transaction_count,
    SUM(total_sale) AS monthly_revenue,
    ROUND(AVG(total_sale), 2) AS average_transaction_value
FROM retail_sales
GROUP BY DATE_TRUNC('month', sale_date)
ORDER BY sales_month;

-- 12. Business question 8: five highest-spending customers.
SELECT
    customer_id,
    COUNT(*) AS transaction_count,
    SUM(total_sale) AS customer_revenue
FROM retail_sales
GROUP BY customer_id
ORDER BY customer_revenue DESC
LIMIT 5;

-- 13. Business question 9: unique customers per product category.
SELECT
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category
ORDER BY category;

-- 14. Business question 10: transactions by time-of-day shift.
-- Morning: before 12:00; Afternoon: 12:00-17:59; Evening: 18:00 onward.
WITH transaction_shifts AS (
    SELECT
        CASE
            WHEN sale_time < TIME '12:00:00' THEN 'Morning'
            WHEN sale_time < TIME '18:00:00' THEN 'Afternoon'
            ELSE 'Evening'
        END AS sales_shift
    FROM retail_sales
)
SELECT sales_shift, COUNT(*) AS transaction_count
FROM transaction_shifts
GROUP BY sales_shift
ORDER BY CASE sales_shift
    WHEN 'Morning' THEN 1
    WHEN 'Afternoon' THEN 2
    ELSE 3
END;

-- 15. Additional data-quality check: duplicate transaction IDs in staging.
SELECT transactions_id, COUNT(*) AS occurrences
FROM retail_sales_staging
GROUP BY transactions_id
HAVING COUNT(*) > 1;
