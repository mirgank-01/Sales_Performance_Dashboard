USE superstore;

SELECT COUNT(*) FROM orders;

-- 1. KPIs
SELECT ROUND(SUM(sales),0) sales, ROUND(SUM(profit),0) profit,
       COUNT(DISTINCT order_id) orders,
       ROUND(SUM(profit)/SUM(sales)*100,2) margin_pct
FROM orders;

-- 2. Region and category performance
SELECT region, category, ROUND(SUM(sales)) sales, ROUND(SUM(profit)) profit
FROM orders GROUP BY region, category ORDER BY profit DESC;

-- 3. Top 10 customers
SELECT customer_name, ROUND(SUM(sales)) sales
FROM orders GROUP BY customer_name ORDER BY sales DESC LIMIT 10;

-- 4. Month-over-month growth (CTE + LAG)
WITH m AS (
  SELECT year, month, SUM(sales) sales FROM orders GROUP BY year, month
)
SELECT year, month, ROUND(sales) sales,
  ROUND((sales - LAG(sales) OVER (ORDER BY year, month))
  / LAG(sales) OVER (ORDER BY year, month) * 100, 1) mom_pct
FROM m;

-- 5. Rank products within each category
SELECT * FROM (
  SELECT category, product_name, ROUND(SUM(profit)) profit,
    RANK() OVER (PARTITION BY category ORDER BY SUM(profit) DESC) rnk
  FROM orders GROUP BY category, product_name
) t WHERE rnk <= 5;

-- 6. Loss-making sub-categories
SELECT sub_category, ROUND(SUM(profit)) profit
FROM orders GROUP BY sub_category HAVING SUM(profit) < 0;

-- 7. Discount impact
SELECT CASE WHEN discount=0 THEN '0%' WHEN discount<=0.2 THEN '1-20%'
       WHEN discount<=0.4 THEN '21-40%' ELSE '40%+' END discount_band,
       ROUND(AVG(profit_margin)*100,1) avg_margin_pct, COUNT(*) EOF
FROM orders GROUP BY discount_band;

-- 8. Running total of sales by year
SELECT year, month, SUM(SUM(sales)) OVER (PARTITION BY year ORDER BY month) running_sales
FROM orders GROUP BY year, month;