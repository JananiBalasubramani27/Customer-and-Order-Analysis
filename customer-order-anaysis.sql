-- Clean January sales data
WITH jan_sales_clean AS (
    SELECT *
    FROM BIT_DB.JanSales
    WHERE LENGTH(orderid) = 6
      AND orderid <> 'Order ID'
)

-- Order summary (total + iPhone orders)
SELECT 
    COUNT(DISTINCT orderid) AS total_orders,
    COUNT(DISTINCT CASE WHEN product = 'iPhone' THEN orderid END) AS iphone_orders
FROM jan_sales_clean;


-- Product revenue performance (January)
SELECT 
    product,
    SUM(quantity) AS units_sold,
    SUM(quantity * price) AS total_revenue
FROM BIT_DB.JanSales
WHERE LENGTH(orderid) = 6
  AND orderid <> 'Order ID'
GROUP BY product
ORDER BY total_revenue DESC;


-- Top revenue-generating product
SELECT product, total_revenue
FROM (
    SELECT 
        product,
        SUM(quantity * price) AS total_revenue,
        RANK() OVER (ORDER BY SUM(quantity * price) DESC) AS revenue_rank
    FROM BIT_DB.JanSales
    WHERE LENGTH(orderid) = 6
      AND orderid <> 'Order ID'
    GROUP BY product
) ranked_products
WHERE revenue_rank = 1;


-- Lowest priced product
SELECT product, price
FROM BIT_DB.JanSales
WHERE LENGTH(orderid) = 6
  AND orderid <> 'Order ID'
ORDER BY price ASC
LIMIT 1;


-- Customers with February purchases
SELECT DISTINCT c.acctnum
FROM BIT_DB.customers c
JOIN BIT_DB.FebSales f
  ON c.order_id = f.orderID
WHERE LENGTH(f.orderid) = 6
  AND f.orderid <> 'Order ID';


-- High-quantity purchases analysis
SELECT 
    COUNT(DISTINCT c.acctnum) AS customers_with_large_orders,
    AVG(f.quantity * f.price) AS avg_order_value
FROM BIT_DB.FebSales f
LEFT JOIN BIT_DB.customers c
  ON f.orderID = c.order_id
WHERE f.quantity > 2
  AND LENGTH(f.orderid) = 6
  AND f.orderid <> 'Order ID';


-- Average customer spend per order
SELECT 
    AVG(order_total) AS avg_customer_spend
FROM (
    SELECT 
        f.orderID,
        SUM(f.quantity * f.price) AS order_total
    FROM BIT_DB.FebSales f
    WHERE LENGTH(f.orderid) = 6
      AND f.orderid <> 'Order ID'
    GROUP BY f.orderID
) order_summary;


-- Headphone sales (February)
SELECT 
    product,
    SUM(quantity) AS total_units_sold
FROM BIT_DB.FebSales
WHERE product ILIKE '%headphones%'
  AND LENGTH(orderid) = 6
  AND orderid <> 'Order ID'
GROUP BY product
ORDER BY total_units_sold DESC;


-- Location-based sales (Seattle)
SELECT 
    product,
    SUM(quantity) AS units_sold,
    SUM(quantity * price) AS revenue
FROM BIT_DB.FebSales
WHERE location = '548 Lincoln St, Seattle, WA 98101'
GROUP BY product
ORDER BY revenue DESC;


-- Sales on a specific date
SELECT 
    SUM(quantity) AS total_units_sold
FROM BIT_DB.FebSales
WHERE orderdate LIKE '02/18/19%';


-- Sales trend across date range
SELECT 
    orderdate,
    SUM(quantity) AS daily_units_sold
FROM BIT_DB.FebSales
WHERE orderdate BETWEEN '02/13/19' AND '02/18/19'
GROUP BY orderdate
ORDER BY orderdate;


-- High-value orders (Georgia, April)
SELECT 
    orderID,
    AVG(price) AS avg_item_price
FROM BIT_DB.AprSales
WHERE orderdate LIKE '04/1%'
  AND location LIKE '%GA%'
  AND LENGTH(orderid) = 6
  AND orderid <> 'Order ID'
GROUP BY orderID
HAVING AVG(price) > 1000
ORDER BY avg_item_price DESC;


-- Pattern-based order filtering (May)
SELECT 
    orderID,
    location
FROM BIT_DB.MaySales
WHERE orderID LIKE '%1943_5'
  AND LENGTH(orderid) = 6
  AND orderid <> 'Order ID'
ORDER BY orderID;
