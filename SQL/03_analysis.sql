/* 03_analysis.sql: my analysis queries. Run 01_load.sql first. */

-- Q1. How is the business doing overall?
SELECT COUNT(DISTINCT order_id) AS orders,
       COUNT(DISTINCT state)    AS states,
       SUM(amount)              AS revenue,
       SUM(profit)              AS profit,
       SUM(quantity)            AS units,
       CAST(100 * SUM(profit) / NULLIF(SUM(amount), 0) AS decimal(6, 2)) AS margin_pct,
       CAST(SUM(amount) / NULLIF(COUNT(DISTINCT order_id), 0) AS decimal(12, 2)) AS avg_order_value
FROM dbo.vw_sales;

-- Q2. Which categories and sub-categories make or lose money?
SELECT category, sub_category,
       SUM(amount) AS revenue,
       SUM(profit) AS profit,
       CAST(100 * SUM(profit) / NULLIF(SUM(amount), 0) AS decimal(6, 2)) AS margin_pct
FROM dbo.vw_sales
GROUP BY category, sub_category
ORDER BY profit;

-- Q3. Top 10 states by revenue, with share of total
SELECT TOP (10) state,
       COUNT(DISTINCT order_id) AS orders,
       SUM(amount) AS revenue,
       SUM(profit) AS profit,
       CAST(100 * SUM(amount) / SUM(SUM(amount)) OVER () AS decimal(6, 2)) AS revenue_share_pct
FROM dbo.vw_sales
GROUP BY state
ORDER BY revenue DESC;

-- Q4. Monthly revenue, profit and month-on-month growth
WITH monthly AS (
    SELECT order_month, SUM(amount) AS revenue, SUM(profit) AS profit
    FROM dbo.vw_sales
    GROUP BY order_month
)
SELECT order_month, revenue, profit,
       CAST(100 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
            / NULLIF(LAG(revenue) OVER (ORDER BY order_month), 0) AS decimal(8, 2)) AS mom_growth_pct
FROM monthly
ORDER BY order_month;

-- Q5. Top 10 customers. The data has no customer ID, so name + state + city is the closest key.
SELECT TOP (10) customer_name, state, city,
       COUNT(DISTINCT order_id) AS orders,
       SUM(amount) AS revenue,
       SUM(profit) AS profit
FROM dbo.vw_sales
GROUP BY customer_name, state, city
ORDER BY revenue DESC;

-- Q6. Sales vs target, by month and category
WITH actual AS (
    SELECT order_month, category, SUM(amount) AS sales
    FROM dbo.vw_sales
    GROUP BY order_month, category
)
SELECT t.target_month, t.category, t.target,
       COALESCE(a.sales, 0) AS sales,
       COALESCE(a.sales, 0) - t.target AS variance,
       CASE WHEN COALESCE(a.sales, 0) >= t.target THEN 'Met' ELSE 'Below Target' END AS status
FROM dbo.sales_targets AS t
LEFT JOIN actual AS a ON a.order_month = t.target_month AND a.category = t.category
ORDER BY t.target_month, t.category;

-- Q7. Quarterly performance (calendar quarters)
SELECT YEAR(order_date) AS year, DATEPART(QUARTER, order_date) AS quarter,
       COUNT(DISTINCT order_id) AS orders,
       SUM(amount) AS revenue,
       SUM(profit) AS profit
FROM dbo.vw_sales
GROUP BY YEAR(order_date), DATEPART(QUARTER, order_date)
ORDER BY year, quarter;
