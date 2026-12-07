\# Deal Due Diligence Analysis



\## Project Overview

A SQL-based business analysis project using MySQL 8 to evaluate sales performance, revenue, profitability, customer behavior, and data quality.



The project focuses on transforming raw sales data into meaningful business insights to support data-driven decision-making.



\## Tools \& Technologies

\- MySQL 8

\- SQL

\- Common Table Expressions (CTEs)

\- Window Functions

\- Aggregate Functions

\- Data Cleaning and Validation



\## Dataset Overview

\- Original Records: 8,000

\- Cleaned Records: 7,920

\- Unique Customers: 300

\- Time Period: January 2024 – December 2025

\- Regions: 5

\- Product Categories: 5



\### Database Schema



| Column | Description |

|---|---|

| invoice\_id | Invoice identifier |

| invoice\_date | Date of transaction |

| customer\_id | Customer identifier |

| customer\_name | Customer name |

| region | Sales region |

| product\_category | Product category |

| quantity | Quantity sold |

| unit\_price | Price per unit |

| discount | Discount percentage |

| revenue | Recorded revenue |

| cost | Transaction cost |

| profit | Recorded profit |



\## Data Cleaning

\- Investigated missing customer names.

\- Corrected 80 blank customer names using valid customer ID-to-name mappings.

\- Identified and verified 80 exact duplicate records.

\- Removed 80 duplicate rows.

\- Retained original backup tables for safety.

\- Final cleaned dataset contains 7,920 records.



\## Analysis Performed



1\. \*\*Data Quality Analysis\*\* – Record counts, duplicate invoices, missing values, and negative quantities.

2\. \*\*Sales Performance Analysis\*\* – Total revenue, cost, profit, profit margin, average order value, and monthly trends.

3\. \*\*Regional Analysis\*\* – Region-wise revenue, profit, and profitability.

4\. \*\*Product Category Analysis\*\* – Category-wise sales and profit performance.

5\. \*\*Customer Analysis\*\* – Revenue-based customer segmentation and RFM analysis.

6\. \*\*Discount Analysis\*\* – Revenue and profit margins across discount levels.

7\. \*\*Transaction Analysis\*\* – Top 10 and bottom 10 profitable transactions.

8\. \*\*Data Validation\*\* – Revenue and profit formula checks.



\## Key Business Results



| Metric | Result |

|---|---:|

| Total Orders | 7,920 |

| Total Customers | 300 |

| Total Revenue | 13,537,358.52 |

| Total Cost | 8,768,223.24 |

| Total Profit | 4,769,135.28 |

| Overall Profit Margin | 35.23% |

| Average Order Value | 1,709.26 |

| Average Profit per Order | 602.16 |



\*Amounts are reported in dataset units; the source currency was not specified.\*



\## Key Insights

\- Software generated the highest total profit among product categories.

\- Services recorded the highest average profit per order.

\- Consumables showed the lowest average profit per order.

\- A 10% discount level had the highest number of orders.

\- The 5% discount group recorded the highest profit margin.

\- All 7,920 records passed the profit = revenue − cost validation.

\- No missing values were found in the cleaned dataset.



\## Data Quality Observations

\- 20 transactions contained negative quantities and require further investigation.

\- 50 records did not match the expected revenue formula of quantity × unit price × (1 − discount).

\- These records were flagged for investigation rather than automatically modified.

\- Profit values were consistent with recorded revenue minus cost.



\## SQL Concepts Used

\- SELECT, WHERE, ORDER BY

\- GROUP BY and HAVING

\- Aggregate functions: SUM, AVG, COUNT

\- CASE statements

\- Common Table Expressions (CTEs)

\- Window functions: NTILE()

\- Date functions: DATE\_FORMAT(), DATEDIFF()

\- Data validation and conditional aggregation



\## Project Structure



```text

deal-due-diligence-analysis/

│

├── README.md

│

└── sql/

&#x20;   └── analysis.sql

```



\## How to Use

1\. Install MySQL 8 or a compatible version.

2\. Create the database named `deal\_due\_diligence`.

3\. Import the sales dataset and prepare the cleaned `sales` table.

4\. Open `sql/analysis.sql`.

5\. Review and execute the appropriate analysis queries.



\*\*Note:\*\* The data-cleaning section documents completed operations. Do not rerun old table-creation operations against an existing database without checking the table state first.



\## Conclusion

This project demonstrates practical SQL skills in data cleaning, business analysis, customer segmentation, profitability analysis, and data validation using MySQL 8.

