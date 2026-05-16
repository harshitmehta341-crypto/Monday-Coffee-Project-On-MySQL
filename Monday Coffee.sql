SELECT * FROM city;
SELECT * FROM products;
SELECT * FROM customers;
SELECT * FROM sales;

-- REPORT AND DATA ANALYSIS 

-- COFFEE CONSUMER COUNT "how many people in each city are estimated to consume coffee "
--
 
   
-- TOTAL REVENUS FROM COFFEE SHOP

SELECT *,
    YEAR(sale_date) as year,
    QUARTER(sale_date) as qtr
FROM sales
WHERE EXTRACT(YEAR FROM sale_date) = 2023 
  AND EXTRACT(quarter FROM sale_date) = 4;

SELECT 
 ci.city_name,
 sum(s.total) as total_revenue
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id 
JOIN city as ci
ON ci.city_id = c.city_id
WHERE
     EXTRACT(YEAR FROM s.sale_date)= 2023
     AND
     EXTRACT(quarter FROM s.sale_date) = 4
GROUP BY 1     

-- Sales count for each product

SELECT 
   p.product_name,
   COUNT(s.sale_id) as total_orders
FROM products as p
LEFT JOIN
sales as s
ON s.product_id = p.product_id
GROUP BY product_name  


-- AVERAGE AMOUNT PER CITY
SELECT 
 ci.city_name,
 sum(s.total) as total_revenue,
 COUNT(DISTINCT s.customer_id) as total_cx,
 SUM(s.total)/COUNT(DISTINCT s.customer_id) as avg_sale_pr_cx

FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id 
JOIN city as ci
ON ci.city_id = c.city_id
GROUP BY 1  

-- City population and coffee consumer

WITH city_table AS (
    SELECT 
        city_name,
        ROUND((population * 0.25) / 1000000, 2) AS coffee_consumers
    FROM city
),
customers_table AS (
    SELECT 
        ci.city_name,
        COUNT(DISTINCT c.customer_id) AS unique_cx
    FROM sales AS s
    JOIN customers AS c ON c.customer_id = s.customer_id
    JOIN city AS ci ON ci.city_id = c.city_id
    GROUP BY 1   
)
SELECT 
    ct.city_name,
    ct.coffee_consumers AS coffee_consumers_in_millions,
    cust.unique_cx
FROM city_table AS ct
JOIN customers_table AS cust ON ct.city_name = cust.city_name;

-- TOP SELLING PRODUCTS BY CITY

SELECT *
FROM sales AS s
JOIN products AS p ON s.product_id = p.product_id 
JOIN customers AS c ON c.customer_id = s.customer_id
JOIN city AS ci ON ci.city_id = c.city_id;


-- top 3 selling products by city

WITH ranked_products AS (
    SELECT 
        ci.city_name,
        p.product_name,
        COUNT(s.sale_id) AS total_sales_volume, 
        DENSE_RANK() OVER (
            PARTITION BY ci.city_name 
            ORDER BY COUNT(s.sale_id) DESC
        ) AS product_rank
    FROM sales AS s
    JOIN products AS p ON s.product_id = p.product_id
    JOIN customers AS c ON c.customer_id = s.customer_id
    JOIN city AS ci ON ci.city_id = c.city_id
    GROUP BY ci.city_name, p.product_name, p.product_id
)
SELECT 
    city_name,
    product_name,
    total_sales_volume,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY city_name, product_rank;






-- Average Sales Amount per City
-- What is the average sales amount per customer in each city?

-- city abd total sale
-- no cx in each these city


SELECT 
	ci.city_name,
	SUM(s.total) AS total_revenue,
	COUNT(DISTINCT s.customer_id) AS total_cx,
	ROUND(
		SUM(s.total) / COUNT(DISTINCT s.customer_id), 
		2
	) AS avg_sale_pr_cx
FROM sales AS s
JOIN customers AS c
	ON s.customer_id = c.customer_id
JOIN city AS ci
	ON ci.city_id = c.city_id
GROUP BY ci.city_name
ORDER BY total_revenue DESC;




-- City Population and Coffee Consumers (25%)
-- Provide a list of cities along with their populations and estimated coffee consumers.
-- return city_name, total current cx, estimated coffee consumers (25%)

WITH city_table AS 
(
	SELECT 
		city_name,
		ROUND((population * 0.25) / 1000000, 2) AS coffee_consumers
	FROM city
),
customers_table AS
(
	SELECT 
		ci.city_name,
		COUNT(DISTINCT c.customer_id) AS unique_cx
	FROM sales AS s
	JOIN customers AS c
		ON c.customer_id = s.customer_id
	JOIN city AS ci
		ON ci.city_id = c.city_id
	GROUP BY ci.city_name
)
SELECT 
	customers_table.city_name,
	city_table.coffee_consumers AS coffee_consumer_in_millions,
	customers_table.unique_cx
FROM city_table
JOIN customers_table
	ON city_table.city_name = customers_table.city_name;
    
    
-- Top Selling Products by City
-- What are the top 3 selling products in each city based on sales volume?

SELECT * 
FROM 
(
	SELECT 
		ci.city_name,
		p.product_name,
		COUNT(s.sale_id) AS total_orders,
		DENSE_RANK() OVER(PARTITION BY ci.city_name ORDER BY COUNT(s.sale_id) DESC) AS `rank`
	FROM sales AS s
	JOIN products AS p
		ON s.product_id = p.product_id
	JOIN customers AS c
		ON c.customer_id = s.customer_id
	JOIN city AS ci
		ON ci.city_id = c.city_id
	GROUP BY ci.city_name, p.product_name
) AS t1
WHERE `rank` <= 3;


-- Customer Segmentation by City
-- How many unique customers are there in each city who have purchased coffee products?

SELECT * FROM products;



SELECT 
	ci.city_name,
	COUNT(DISTINCT c.customer_id) as unique_cx
FROM city as ci
LEFT JOIN
customers as c
ON c.city_id = ci.city_id
JOIN sales as s
ON s.customer_id = c.customer_id
WHERE 
	s.product_id IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14)
GROUP BY 1


-- Average Sale vs Rent
-- Find each city and their average sale per customer and avg rent per customer

WITH city_table AS
(
	SELECT 
		ci.city_name,
		SUM(s.total) AS total_revenue,
		COUNT(DISTINCT s.customer_id) AS total_cx,
		ROUND(
			SUM(s.total) / COUNT(DISTINCT s.customer_id),
			2
		) AS avg_sale_pr_cx
	FROM sales AS s
	JOIN customers AS c
		ON s.customer_id = c.customer_id
	JOIN city AS ci
		ON ci.city_id = c.city_id
	GROUP BY ci.city_name
),
city_rent AS
(
	SELECT 
		city_name, 
		estimated_rent
	FROM city
)
SELECT 
	cr.city_name,
	cr.estimated_rent,
	ct.total_cx,
	ct.avg_sale_pr_cx,
	ROUND(
		CAST(cr.estimated_rent AS DECIMAL(12,2)) / NULLIF(ct.total_cx, 0), 
		2
	) AS avg_rent_per_cx
FROM city_rent AS cr
JOIN city_table AS ct
	ON cr.city_name = ct.city_name
ORDER BY ct.avg_sale_pr_cx DESC;

-- Monthly Sales Growth
-- Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly)
-- by each city

WITH monthly_sales AS
(
	SELECT 
		ci.city_name,
		EXTRACT(MONTH FROM s.sale_date) AS `month`,
		EXTRACT(YEAR FROM s.sale_date) AS `year`,
		SUM(s.total) AS total_sale
	FROM sales AS s
	JOIN customers AS c
		ON c.customer_id = s.customer_id
	JOIN city AS ci
		ON ci.city_id = c.customer_id  -- Note: Ensure this matches your schema (c.city_id or ci.city_id)
	GROUP BY ci.city_name, EXTRACT(YEAR FROM s.sale_date), EXTRACT(MONTH FROM s.sale_date)
),
growth_ratio AS
(
	SELECT
		city_name,
		`month`,
		`year`,
		total_sale AS cr_month_sale,
		LAG(total_sale, 1) OVER(PARTITION BY city_name ORDER BY `year`, `month`) AS last_month_sale
	FROM monthly_sales
)
SELECT
	city_name,
	`month`,
	`year`,
	cr_month_sale,
	last_month_sale,
	ROUND(
		(cr_month_sale - last_month_sale) / NULLIF(last_month_sale, 0) * 100, 
		2
	) AS growth_ratio
FROM growth_ratio
WHERE last_month_sale IS NOT NULL;

-- Market Potential Analysis
-- Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer

WITH city_table AS
(
	SELECT 
		ci.city_name,
		SUM(s.total) AS total_revenue,
		COUNT(DISTINCT s.customer_id) AS total_cx,
		ROUND(
			SUM(s.total) / NULLIF(COUNT(DISTINCT s.customer_id), 0),
			2
		) AS avg_sale_pr_cx
	FROM sales AS s
	JOIN customers AS c
		ON s.customer_id = c.customer_id
	JOIN city AS ci
		ON ci.city_id = c.city_id
	GROUP BY ci.city_name
),
city_rent AS
(
	SELECT 
		city_name, 
		estimated_rent,
		ROUND((population * 0.25) / 1000000, 3) AS estimated_coffee_consumer_in_millions
	FROM city
)
SELECT 
	cr.city_name,
	ct.total_revenue,
	cr.estimated_rent AS total_rent,
	ct.total_cx,
	cr.estimated_coffee_consumer_in_millions,
	ct.avg_sale_pr_cx,
	ROUND(
		cr.estimated_rent / NULLIF(ct.total_cx, 0), 
		2
	) AS avg_rent_per_cx
FROM city_rent AS cr
JOIN city_table AS ct
	ON cr.city_name = ct.city_name
ORDER BY total_revenue DESC;

-- Revenue & Sales Leader: Pune

-- Generates the highest total revenue across all locations.

-- Boasts a strong average sales per customer.

-- Maintains an exceptionally low average rent cost per customer.



--  Market Volume Leader: Delhi

-- Holds the highest market potential with 7.7 million estimated coffee consumers.

-- Commanding footprint with 68 unique customers.

-- Efficient unit economics with an average rent per customer of 330 (well below the 500 threshold).




--  Customer Efficiency Leader: Jaipur

-- Secures the highest overall customer count at 69.

-- Unbeatable rental efficiency with the lowest average rent per customer at 156.

-- Strong transactional value with average sales per customer at 11.6k.