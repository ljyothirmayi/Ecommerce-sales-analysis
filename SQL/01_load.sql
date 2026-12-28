/* 01_load.sql: build the tables and load the three CSV files (SQL Server 2017+).
   Set the DataPath variable to the full path of the XL folder, then run with sqlcmd. In PowerShell:
   $env:DataPath = "C:\path\to\XL"
   sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -b -i SQL\01_load.sql
   Safe to re-run: it drops and rebuilds its own tables. */
SET NOCOUNT ON;
SET XACT_ABORT ON;

DROP TABLE IF EXISTS dbo.order_lines, dbo.sales_targets, dbo.orders;
DROP TABLE IF EXISTS #orders, #lines, #targets;

/* 1. Load everything as text first, so bad formats don't stop the import */
CREATE TABLE #orders  (order_id varchar(20), order_date varchar(20), customer_name varchar(100), state varchar(100), city varchar(100));
CREATE TABLE #lines   (order_id varchar(20), amount varchar(20), profit varchar(20), quantity varchar(20), category varchar(50), sub_category varchar(50));
CREATE TABLE #targets (month_label varchar(10), category varchar(50), target varchar(20));

BULK INSERT #orders  FROM '$(DataPath)\List of Orders.csv' WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT #lines   FROM '$(DataPath)\Order Details.csv'  WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT #targets FROM '$(DataPath)\Sales target.csv'   WITH (FORMAT = 'CSV', FIRSTROW = 2);

/* 2. Typed tables with keys and checks */
CREATE TABLE dbo.orders (
    order_id      varchar(20)  NOT NULL PRIMARY KEY,
    order_date    date         NOT NULL,
    customer_name varchar(100) NOT NULL,
    state         varchar(100) NOT NULL,
    city          varchar(100) NOT NULL
);
CREATE TABLE dbo.order_lines (
    line_id      int IDENTITY   NOT NULL PRIMARY KEY,
    order_id     varchar(20)    NOT NULL REFERENCES dbo.orders (order_id),
    amount       decimal(12, 2) NOT NULL CHECK (amount >= 0),
    profit       decimal(12, 2) NOT NULL,
    quantity     int            NOT NULL CHECK (quantity > 0),
    category     varchar(50)    NOT NULL,
    sub_category varchar(50)    NOT NULL
);
CREATE TABLE dbo.sales_targets (
    target_month date           NOT NULL,
    category     varchar(50)    NOT NULL,
    target       decimal(12, 2) NOT NULL,
    PRIMARY KEY (target_month, category)
);

/* 3. Clean and load. Style 105 = dd-mm-yyyy. Blank CSV rows are skipped. */
INSERT INTO dbo.orders
SELECT TRIM(order_id), CONVERT(date, order_date, 105), TRIM(customer_name), TRIM(state), TRIM(city)
FROM #orders
WHERE NULLIF(TRIM(order_id), '') IS NOT NULL;

INSERT INTO dbo.order_lines (order_id, amount, profit, quantity, category, sub_category)
SELECT TRIM(order_id), CONVERT(decimal(12, 2), amount), CONVERT(decimal(12, 2), profit), CONVERT(int, quantity),
       TRIM(category),
       CASE TRIM(sub_category) WHEN 'Hankerchief' THEN 'Handkerchief' ELSE TRIM(sub_category) END
FROM #lines
WHERE NULLIF(TRIM(order_id), '') IS NOT NULL;

/* 'Apr-18' -> 2018-04-01 */
INSERT INTO dbo.sales_targets
SELECT CONVERT(date, '01 ' + REPLACE(month_label, '-', ' '), 6), TRIM(category), CONVERT(decimal(12, 2), target)
FROM #targets;

CREATE INDEX ix_order_lines_order_id ON dbo.order_lines (order_id);
GO

CREATE OR ALTER VIEW dbo.vw_sales AS
SELECT o.order_id, o.order_date, DATEFROMPARTS(YEAR(o.order_date), MONTH(o.order_date), 1) AS order_month,
       o.customer_name, o.state, o.city,
       l.category, l.sub_category, l.amount, l.profit, l.quantity
FROM dbo.orders AS o
JOIN dbo.order_lines AS l ON l.order_id = o.order_id;
GO
