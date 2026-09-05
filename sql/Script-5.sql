SELECT *
FROM olist_order_items_dataset;

SELECT *
FROM olist_orders_dataset;

SELECT *
FROM olist_products_dataset;


SELECT
	count(*) AS total_rows,
	count(DISTINCT order_id) AS unique_orders
FROM olist_orders_dataset;

DROP TABLE IF EXISTS master_orders;

CREATE TABLE master_orders AS 
SELECT 
	orders.order_id,
	customer.customer_state,
	items_agg.seller_state,
	items_agg.product_category,
	items_agg.total_price,
	items_agg.total_freight,
	payments_agg.payment_value,
	orders.order_purchase_timestamp,
	orders.order_estimated_delivery_date,
	orders.order_delivered_customer_date,
	CASE 
		WHEN orders.order_delivered_customer_date IS NULL THEN 'Undelivered'
		WHEN orders.order_delivered_customer_date > orders.order_estimated_delivery_date THEN 'Delayed'
		ELSE 'On Time'
	END AS delivery_status	
FROM olist_orders_dataset AS orders
LEFT JOIN olist_customers_dataset AS customer
	ON orders.customer_id = customer.customer_id
LEFT JOIN (
	SELECT 
		order_id,
		sum(payment_value) AS payment_value
	FROM olist_order_payments_dataset
	GROUP BY order_id
)  AS payments_agg
	ON orders.order_id = payments_agg.order_id
LEFT JOIN (
SELECT 
	oi.order_id,
	sum(oi.price) AS total_price,
	sum(oi.freight_value) AS total_freight,
	max(p.product_category_name) AS product_category,
	max(s.seller_state) AS seller_state
FROM olist_order_items_dataset oi
LEFT JOIN olist_products_dataset AS p
	ON oi.product_id = p.product_id
LEFT JOIN olist_sellers_dataset s
	ON oi.seller_id = s.seller_id
GROUP BY oi.order_id
) AS items_agg
	ON orders.order_id = items_agg.order_id;


SELECT *
FROM master_orders;

SELECT COUNT(*)
FROM olist_orders_dataset o
LEFT JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;











