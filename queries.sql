-- name: base
CREATE TABLE base AS
SELECT o.order_id, c.customer_unique_id AS cust, c.customer_state AS state,
 substr(o.order_purchase_timestamp,1,7) AS month, i.revenue,
 julianday(o.order_delivered_customer_date)-julianday(o.order_purchase_timestamp) AS days,
 julianday(date(o.order_delivered_customer_date))-julianday(date(o.order_estimated_delivery_date)) AS delay,
 r.score
FROM orders o JOIN customers c USING(customer_id)
JOIN (SELECT order_id, SUM(price) revenue FROM items GROUP BY 1) i USING(order_id)
LEFT JOIN (SELECT order_id, AVG(review_score) score FROM reviews GROUP BY 1) r USING(order_id)
WHERE o.order_status='delivered' AND o.order_delivered_customer_date IS NOT NULL
 AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01';
-- name: kpi
SELECT COUNT(*) orders, SUM(revenue) revenue, AVG(revenue) aov, AVG(days) days,
 100.0*AVG(delay>0) late, AVG(score) score,
 (SELECT 100.0*AVG(n>1) FROM (SELECT COUNT(*) n FROM base GROUP BY cust)) repeat FROM base;
-- name: monthly
SELECT month label, ROUND(SUM(revenue)) value FROM base GROUP BY 1 ORDER BY 1;
-- name: delay
SELECT CASE WHEN delay<=0 THEN 'On time or early' WHEN delay<=3 THEN '1-3 days late'
 WHEN delay<=7 THEN '4-7 days late' ELSE '8+ days late' END label,
 ROUND(AVG(score),2) value, COUNT(*) n FROM base GROUP BY 1 ORDER BY MIN(delay);
-- name: category
SELECT COALESCE(t.product_category_name_english,'unknown') label, ROUND(SUM(i.price)) value
FROM base b JOIN items i USING(order_id) JOIN products p USING(product_id)
LEFT JOIN translation t USING(product_category_name) GROUP BY 1 ORDER BY 2 DESC LIMIT 10;
-- name: state
SELECT state label, ROUND(100.0*AVG(delay>0),1) value, COUNT(*) n FROM base
GROUP BY 1 HAVING n>=500 ORDER BY 2 DESC LIMIT 10;
