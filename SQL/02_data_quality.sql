/* 02_data_quality.sql: run after loading. */

-- Row counts (expected: 500 orders, 1500 order lines, 36 targets)
SELECT (SELECT COUNT(*) FROM dbo.orders)        AS orders,
       (SELECT COUNT(*) FROM dbo.order_lines)   AS order_lines,
       (SELECT COUNT(*) FROM dbo.sales_targets) AS targets;

-- Orders that have no order lines (expected: none)
SELECT o.order_id
FROM dbo.orders AS o
WHERE NOT EXISTS (SELECT 1 FROM dbo.order_lines AS l WHERE l.order_id = o.order_id);

-- Cities listed under more than one state: review with the data owner, not auto-corrected
SELECT city, STRING_AGG(state, ', ') AS states
FROM (SELECT DISTINCT city, state FROM dbo.orders) AS x
GROUP BY city
HAVING COUNT(*) > 1;

-- Share of order lines sold at a loss
SELECT COUNT(*) AS all_lines,
       SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) AS loss_lines,
       SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END) AS total_loss
FROM dbo.order_lines;
