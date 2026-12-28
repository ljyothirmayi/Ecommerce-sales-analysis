# E-Commerce Sales Analysis | SQL Server + Power BI

Analysis of an Indian e-commerce dataset (April 2018 to March 2019): **500 orders, 1,500 order lines, ₹4.31L revenue across 19 states**.

![Sales Overview](Images/Sales_Overview.png)

## Business Questions

The scenario: a retailer relying on static spreadsheet reports wants to know:

1. Which categories and products make or lose money?
2. Which states and customers bring in the most revenue?
3. How do revenue and profit change over the year?
4. Are monthly category targets being met?

## Key Findings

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

## Recommendations

1. **Review pricing and discounting for Tables and Electronic Games**, the two loss-making sub-categories.
2. **Investigate the April to September losses** before the next season: check discounts, costs and product mix.
3. **Improve Furniture margin.** It brings 29% of revenue but under 10% of profit.
4. **Revisit Clothing targets**, which were met in only 3 of 12 months.
5. **Reduce reliance on two states** by testing campaigns in Delhi, Uttar Pradesh and West Bengal, which are profitable.

These are starting points for investigation. The data has no cost, discount or price fields, so it cannot show why a sale lost money.

## Dashboard

Built in Power BI with slicers, KPI cards and three pages: [`PowerBI/Dashboard.pbix`](PowerBI/Dashboard.pbix).

### Customer Analysis
![Customer Analysis](Images/Customer_Details.png)

### Product Analysis
![Product Analysis](Images/Product_Details.png)

### Known limitations (planned fixes)

Where the dashboard differs from the SQL results, use the SQL results.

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

The SQL load step leaves the CSV files unchanged and:

- converts text to proper date and number types
- skips 60 blank rows and trims stray spaces (for example `Kerala `)
- corrects the spelling "Hankerchief" to "Handkerchief"
- enforces primary keys, a foreign key and value checks

Not auto-corrected, only reported: Delhi and Chandigarh each appear under two states. There is no customer ID, so customers are identified by name, state and city.

## How to Run

Requires SQL Server 2017 or later (Express is fine) and `sqlcmd`. In PowerShell, from the project folder:

```powershell
sqlcmd -S .\SQLEXPRESS -E -C -Q "CREATE DATABASE EcommerceSales"
$env:DataPath = "$PWD\XL"
sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -b -i SQL\01_load.sql
sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -b -i SQL\02_data_quality.sql
sqlcmd -S .\SQLEXPRESS -E -C -d EcommerceSales -b -i SQL\03_analysis.sql
```

The SQL Server service must be able to read the `XL` folder. If loading reports "Access is denied", copy the project to a folder such as `C:\Users\Public`.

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

## 👩‍💻 About Me

**Jyothirmayi Lakumarapu** — Data Analyst | SQL · Power BI · Python · Excel · AI Tools  

Data Analyst skilled in transforming raw data into actionable business insights using SQL, Power BI, and Python.  
Experienced in building end-to-end analytical solutions, from data preparation to interactive dashboards and advanced DAX-driven insights.  

Actively leveraging AI tools and automation to accelerate analysis, improve efficiency, and deliver scalable data solutions.  

Focused on solving real-world business problems and enabling data-driven decision-making.  

🔗 LinkedIn: https://www.linkedin.com/in/jyothirmayi-lakumarapu-88a96a3ab/  
📧 Email: jyothirmayilakumarapu@gmail.com  

*Dataset: Indian E-Commerce Sales Data — Kaggle (Ben Roshan)*
