-- DEAL DUE DILIGENCE ANALYSIS
-- Database: deal_due_diligence
-- Tool: MySQL 8

USE deal_due_diligence;

-- 1. DATA QUALITY CHECKS
-- 2. DATA CLEANING
-- 3. SALES PERFORMANCE ANALYSIS
-- 4. REGIONAL AND CATEGORY ANALYSIS
-- 5. CUSTOMER SEGMENTATION AND RFM
-- 6. DISCOUNT ANALYSIS
-- 7. REVENUE AND PROFIT VALIDATION

-- ==========================================
-- 1. DATA QUALITY CHECKS
-- ==========================================

-- Check total records
SELECT COUNT(*) AS total_records
FROM sales;

-- Check duplicate invoices
SELECT invoice_id, COUNT(*) AS record_count
FROM sales
GROUP BY invoice_id
HAVING COUNT(*) > 1;

-- Check missing customer names
SELECT COUNT(*) AS missing_customer_names
FROM sales
WHERE customer_name IS NULL
   OR TRIM(customer_name) = '';

-- Check negative quantities
SELECT COUNT(*) AS negative_quantity_records
FROM sales
WHERE quantity < 0;

-- NOTE:
-- Data cleaning was already completed.
-- Original backup tables: sales_old and sales_backup.
-- Cleaned table: sales (7,920 records).
-- Do not rerun CREATE TABLE statements.


-- ==========================================
-- 2. DATA CLEANING
-- ==========================================
-- Data cleaning completed before this analysis.
-- Original records: 8,000
-- Cleaned records: 7,920
-- Exact duplicate rows removed: 80
-- Customer names cleaned: 80
-- Backup tables retained: sales_old and sales_backup.
-- ==========================================
-- 3. SALES PERFORMANCE ANALYSIS
-- ==========================================

-- Overall business performance
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(cost), 2) AS total_cost,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)
        AS overall_profit_margin,
    ROUND(AVG(revenue), 2) AS average_order_value,
    ROUND(AVG(profit), 2) AS average_profit_per_order
FROM sales;

-- Monthly revenue and profit
SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS sales_month,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)
        AS profit_margin
FROM sales
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY sales_month;

-- ==========================================
-- 4. REGIONAL AND CATEGORY ANALYSIS
-- ==========================================

-- Region-wise sales performance
SELECT
    region,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)
        AS profit_margin
FROM sales
GROUP BY region
ORDER BY total_revenue DESC;

-- Category-wise sales performance
SELECT
    product_category,
    COUNT(*) AS total_orders,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)
        AS profit_margin
FROM sales
GROUP BY product_category
ORDER BY total_profit DESC;

-- Region-wise and category-wise performance
SELECT
    region,
    product_category,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)
        AS profit_margin
FROM sales
GROUP BY region, product_category
ORDER BY region, total_revenue DESC;

-- ==========================================
-- 5. CUSTOMER SEGMENTATION AND RFM
-- ==========================================

-- Customer revenue segmentation
SELECT
    customer_id,
    customer_name,
    ROUND(SUM(revenue), 2) AS total_revenue,
    CASE
        WHEN SUM(revenue) >= 50000 THEN 'High Value'
        WHEN SUM(revenue) >= 20000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM sales
GROUP BY customer_id, customer_name
ORDER BY total_revenue DESC;

-- RFM Analysis
WITH customer_rfm AS (
    SELECT
        customer_id,
        customer_name,
        DATEDIFF(
            (SELECT MAX(invoice_date) FROM sales),
            MAX(invoice_date)
        ) AS recency,
        COUNT(*) AS frequency,
        SUM(revenue) AS monetary
    FROM sales
    GROUP BY customer_id, customer_name
),
rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency) AS f_score,
        NTILE(5) OVER (ORDER BY monetary) AS m_score
    FROM customer_rfm
)
SELECT
    customer_id,
    customer_name,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,
    r_score,
    f_score,
    m_score,
    CONCAT(r_score, f_score, m_score) AS rfm_score
FROM rfm_scores
ORDER BY monetary DESC;

-- ==========================================
-- 6. DISCOUNT ANALYSIS
-- ==========================================

-- Discount-wise performance
SELECT
    discount,
    COUNT(*) AS total_orders,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(revenue) * 100, 2)
        AS profit_margin
FROM sales
GROUP BY discount
ORDER BY discount;

-- Top 10 profitable transactions
SELECT
    invoice_id,
    customer_name,
    region,
    product_category,
    revenue,
    cost,
    profit,
    ROUND(profit / revenue * 100, 2) AS profit_margin
FROM sales
ORDER BY profit DESC
LIMIT 10;

-- Bottom 10 profitable transactions
SELECT
    invoice_id,
    customer_name,
    region,
    product_category,
    quantity,
    revenue,
    cost,
    profit,
    ROUND(profit / revenue * 100, 2) AS profit_margin
FROM sales
ORDER BY profit ASC
LIMIT 10;

-- Average order performance by category
SELECT
    product_category,
    COUNT(*) AS total_orders,
    ROUND(AVG(revenue), 2) AS average_revenue,
    ROUND(AVG(profit), 2) AS average_profit,
    ROUND(SUM(profit), 2) AS total_profit
FROM sales
GROUP BY product_category
ORDER BY total_profit DESC;

-- ==========================================
-- 7. REVENUE AND PROFIT VALIDATION
-- ==========================================

-- Validate profit formula
SELECT
    COUNT(*) AS mismatch_records
FROM sales
WHERE ABS(profit - (revenue - cost)) > 0.01;

-- Validate revenue formula
SELECT
    COUNT(*) AS mismatch_records,
    ROUND(SUM(ABS(
        revenue - (quantity * unit_price * (1 - discount))
    )), 2) AS total_absolute_difference
FROM sales
WHERE ABS(
    revenue - (quantity * unit_price * (1 - discount))
) > 0.01;

-- Negative quantity investigation
SELECT
    COUNT(*) AS negative_quantity_records,
    SUM(quantity) AS total_negative_quantity,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(cost), 2) AS total_cost,
    ROUND(SUM(profit), 2) AS total_profit
FROM sales
WHERE quantity < 0;

-- Check missing values
SELECT
    COUNT(*) AS total_records,
    SUM(customer_id IS NULL) AS missing_customer_ids,
    SUM(customer_name IS NULL OR TRIM(customer_name) = '')
        AS missing_customer_names,
    SUM(region IS NULL OR TRIM(region) = '') AS missing_regions,
    SUM(product_category IS NULL OR TRIM(product_category) = '')
        AS missing_categories,
    SUM(invoice_date IS NULL) AS missing_invoice_dates,
    SUM(quantity IS NULL) AS missing_quantities,
    SUM(revenue IS NULL) AS missing_revenue,
    SUM(cost IS NULL) AS missing_cost,
    SUM(profit IS NULL) AS missing_profit
FROM sales;
