/* =====================================================
   TASK 8: SQL WINDOW FUNCTIONS (SQLite)
   Dataset: Global Superstore
   Tool: DB Browser for SQLite
   ===================================================== */


/* -----------------------------------------------------
   STEP 2: Base Aggregation
   Total sales per customer per region
   ----------------------------------------------------- */

SELECT
    "Customer ID"    AS customer_id,
    "Customer Name"  AS customer_name,
    "Region"         AS region,
    SUM("Sales")     AS total_sales
FROM global_superstore_2016
GROUP BY
    "Customer ID",
    "Customer Name",
    "Region";


/* -----------------------------------------------------
   STEP 3: ROW_NUMBER()
   Rank customers by sales within each region
   ----------------------------------------------------- */

SELECT
    "Customer ID"    AS customer_id,
    "Customer Name"  AS customer_name,
    "Region"         AS region,
    SUM("Sales")     AS total_sales,

    ROW_NUMBER() OVER (
        PARTITION BY "Region"
        ORDER BY SUM("Sales") DESC
    ) AS row_num

FROM global_superstore_2016
GROUP BY
    "Customer ID",
    "Customer Name",
    "Region";


/* -----------------------------------------------------
   STEP 4: RANK() vs DENSE_RANK()
   Compare tie handling
   ----------------------------------------------------- */

SELECT
    "Customer ID"    AS customer_id,
    "Customer Name"  AS customer_name,
    "Region"         AS region,
    SUM("Sales")     AS total_sales,

    RANK() OVER (
        PARTITION BY "Region"
        ORDER BY SUM("Sales") DESC
    ) AS rank_val,

    DENSE_RANK() OVER (
        PARTITION BY "Region"
        ORDER BY SUM("Sales") DESC
    ) AS dense_rank_val

FROM global_superstore_2016
GROUP BY
    "Customer ID",
    "Customer Name",
    "Region";


/* -----------------------------------------------------
   STEP 5: Running Total of Sales
   Cumulative sales over time
   ----------------------------------------------------- */

SELECT
    "Order Date" AS order_date,
    SUM("Sales") AS daily_sales,

    SUM(SUM("Sales")) OVER (
        ORDER BY "Order Date"
    ) AS running_total_sales

FROM global_superstore_2016
GROUP BY
    "Order Date"
ORDER BY
    "Order Date";


/* -----------------------------------------------------
   STEP 6: Month-over-Month (MoM) Growth
   Using LAG() function
   ----------------------------------------------------- */

WITH monthly_sales AS (
    SELECT
        strftime('%Y-%m', "Order Date") AS month,
        SUM("Sales") AS total_sales
    FROM global_superstore_2016
    GROUP BY month
)
SELECT
    month,
    total_sales,

    LAG(total_sales) OVER (
        ORDER BY month
    ) AS previous_month_sales,

    ROUND(
        (total_sales - LAG(total_sales) OVER (ORDER BY month))
        * 100.0 / LAG(total_sales) OVER (ORDER BY month),
        2
    ) AS mom_growth_percent

FROM monthly_sales
ORDER BY month;


/* -----------------------------------------------------
   STEP 7: Top 3 Products per Category
   Using CTE + DENSE_RANK()
   ----------------------------------------------------- */

WITH product_sales AS (
    SELECT
        "Category"      AS category,
        "Product Name"  AS product_name,
        SUM("Sales")    AS total_sales
    FROM global_superstore_2016
    GROUP BY
        "Category",
        "Product Name"
),
ranked_products AS (
    SELECT
        category,
        product_name,
        total_sales,

        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_sales DESC
        ) AS rank_val
    FROM product_sales
)
SELECT
    category,
    product_name,
    total_sales,
    rank_val
FROM ranked_products
WHERE rank_val <= 3
ORDER BY category, rank_val;
