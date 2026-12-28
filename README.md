# E-Commerce Sales Analysis | SQL Server + Power BI

In this project I analysed Indian e-commerce sales from April 2018 to March 2019 using SQL Server and Power BI. The data has 500 orders (1,500 order lines) from 19 states, worth ₹4.31L.

![Sales Overview](Images/Sales_Overview.png)

## What I wanted to find out

1. Which categories and products make or lose money?
2. Which states and customers bring in the most revenue?
3. How do revenue and profit change over the year?
4. Are monthly category targets being met?

## What I found

| Area | Finding |
|---|---|
| Overall | ₹4,31,502 revenue, ₹23,955 profit, **5.55% margin**, ₹863 average order value |
| Seasonality | **Every month from April to September 2018 made a loss** (₹21,795 in total); October to March made ₹45,750 profit |
| Loss-makers | Tables (-₹4,011, -17.7% margin) and Electronic Games (-₹1,236) lose money |
| Order lines | 503 of 1,500 lines (34%) were sold at a loss |
| Geography | Madhya Pradesh and Maharashtra give **46%** of revenue |
| Categories | Electronics leads revenue (38%); Clothing has the best margin (8.0%); Furniture the weakest (1.8%) |
| Targets | 16 of 36 monthly category targets met; total revenue is 1.0% below total target |
| Customers | The top 10 customers give about 14% of revenue |

## What I would suggest

1. **Review pricing and discounting for Tables and Electronic Games**, the two loss-making sub-categories.
2. **Investigate the April to September losses** before the next season: check discounts, costs and product mix.
3. **Improve Furniture margin.** It brings 29% of revenue but under 10% of profit.
4. **Revisit Clothing targets**, which were met in only 3 of 12 months.
5. **Reduce reliance on two states** by testing campaigns in Delhi, Uttar Pradesh and West Bengal, which are profitable.

These are the areas I would check first. The data has no cost or discount details, so I can't yet say why the losses happened.

## Dashboard

Built in Power BI with slicers, KPI cards and three pages: [`PowerBI/Dashboard.pbix`](PowerBI/Dashboard.pbix).

### Customer Analysis
![Customer Analysis](Images/Customer_Details.png)

### Product Analysis
![Product Analysis](Images/Product_Details.png)

### Things I still need to fix

If the dashboard and the SQL results differ, go by the SQL results.

- The "+12.4% vs target" card is not correct; revenue is 1.0% below total target.
- "Sales vs Target" shows the total target against every category.
- The order count shows 501; the data has 500 orders.
- The header says "2024 Dataset"; the data covers April 2018 to March 2019.
- The monthly trend runs January to December instead of April to March.

## Data and Cleaning

| File | Contents |
|---|---|
| `List of Orders.csv` | Order ID, date, customer, state, city |
| `Order Details.csv` | Amount, profit, quantity, category, sub-category per line |
| `Sales target.csv` | Monthly revenue target per category |

While loading the data in SQL, I kept the CSV files as they are and:

- converts text to proper date and number types
- skips 60 blank rows and trims stray spaces (for example `Kerala `)
- corrects the spelling "Hankerchief" to "Handkerchief"
- enforces primary keys, a foreign key and value checks

Not auto-corrected, only reported: Delhi and Chandigarh each appear under two states. There is no customer ID, so customers are identified by name, state and city.

## Key SQL Queries

```sql
-- Sales and profit by category
SELECT category, SUM(amount) AS revenue, SUM(profit) AS profit
FROM dbo.vw_sales
GROUP BY category
ORDER BY revenue DESC;

-- Loss-making sub-categories
SELECT sub_category, SUM(profit) AS profit
FROM dbo.vw_sales
GROUP BY sub_category
HAVING SUM(profit) < 0
ORDER BY profit;

-- Monthly performance
SELECT order_month, SUM(amount) AS revenue, SUM(profit) AS profit
FROM dbo.vw_sales
GROUP BY order_month
ORDER BY order_month;

-- Top 5 states by revenue
SELECT TOP (5) state, SUM(amount) AS revenue
FROM dbo.vw_sales
GROUP BY state
ORDER BY revenue DESC;
```

All queries are in [`SQL/03_analysis.sql`](SQL/03_analysis.sql).

## How to Run

You need Git, SQL Server (the free Express edition works) and Power BI Desktop. Type these in PowerShell, one at a time.

**Step 1: Download the project**

```powershell
git clone https://github.com/jyothirmayiL-insights/Ecommerce-sales-analysis.git C:\Users\Public\Ecommerce-sales-analysis
cd C:\Users\Public\Ecommerce-sales-analysis
```

**Step 2: Create the database** (first time only)

```powershell
sqlcmd -S .\SQLEXPRESS -E -C -Q "CREATE DATABASE EcommerceSales"
```

**Step 3: Load the data**

```powershell
$env:DataPath = "$PWD\XL"
sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -b -i SQL\01_load.sql
```

No message means it worked.

**Step 4: Check the data** (you should see 500 orders, 1500 order lines, 36 targets)

```powershell
sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -W -i SQL\02_data_quality.sql
```

**Step 5: See the results**

```powershell
sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -W -i SQL\03_analysis.sql
```

**Step 6: Open the dashboard:** double-click `PowerBI\Dashboard.pbix`.

## Project Structure

```
Ecommerce-sales-analysis/
├── Images/                 dashboard screenshots
├── PowerBI/Dashboard.pbix
├── SQL/
│   ├── 01_load.sql         tables, cleaning, loading, view
│   ├── 02_data_quality.sql validation checks
│   └── 03_analysis.sql     business questions
├── XL/                     source CSV files
└── README.md
```

## Tools

SQL Server (T-SQL), Power BI (data modelling, DAX), Excel/CSV.

---

## About Me

I'm Jyothirmayi Lakumarapu, a data analyst. I work with SQL, Power BI, Python and Excel, and I like using data to answer practical business questions.

LinkedIn: https://www.linkedin.com/in/jyothirmayi-lakumarapu-88a96a3ab/  
Email: jyothirmayilakumarapu@gmail.com  

*Dataset: Indian E-Commerce Sales Data — Kaggle (Ben Roshan)*
