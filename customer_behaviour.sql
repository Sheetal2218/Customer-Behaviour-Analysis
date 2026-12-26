USE customer_behaviour;

-- Columns ke naam dekho
SELECT TOP 5 * FROM customer;

-- Gender wise total revenue
SELECT gender, SUM(purchase_amount) AS revenue
FROM customer
GROUP BY gender;

-- Category wise orders aur average rating
SELECT category, COUNT(*) AS orders, AVG(review_rating) AS avg_rating
FROM customer
GROUP BY category
ORDER BY orders DESC;

--1. Which customers used a discount but still spent more than average?
SELECT customer_id, purchase_amount
FROM customer
WHERE discount_applied ='Yes'
  AND purchase_amount > (SELECT AVG(CAST(purchase_amount AS FLOAT)) FROM customer);

--2. How does average purchase differ between Standard and Express shipping?
SELECT shipping_type,
       ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS avg_amount
FROM customer
WHERE shipping_type IN ('Standard', 'Express')
GROUP BY shipping_type;

--3. Do subscribers spend more than non-subscribers?
SELECT subscription_status,
       COUNT(*) AS customers,
       ROUND(AVG(CAST(purchase_amount AS FLOAT)), 2) AS avg_spend,
       SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY subscription_status;

-- Insight (Q1): Some customers spend above average even with a discount.
-- Insight (Q2): Express shipping users spend slightly more (60.48 vs 58.46).
-- Insight (Q3): Subscribers and non-subscribers spend almost the same (59.49 vs 59.87).
--               Only 27% of customers are subscribers.

--4. Which are the top 5 products by average review rating?
SELECT TOP 5 item_purchased,
       ROUND(AVG(review_rating), 2) AS avg_rating
FROM customer
GROUP BY item_purchased
ORDER BY avg_rating DESC;

--5. Which 5 products have the highest share of discounted purchases?
SELECT TOP 5 item_purchased,
       ROUND(100.0 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)
             / COUNT(*), 2) AS discount_rate
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate DESC;

--6 How many customers are New, Returning and Loyal?
SELECT segment, COUNT(*) AS customers
FROM (
    SELECT CASE
             WHEN previous_purchases = 1 THEN 'New'
             WHEN previous_purchases <= 10 THEN 'Returning'
             ELSE 'Loyal'
           END AS segment
    FROM customer
) AS t
GROUP BY segment;

--7. What are the top 3 most purchased products in each category?
SELECT category, item_purchased, orders
FROM (
    SELECT category, item_purchased, COUNT(*) AS orders,
           ROW_NUMBER() OVER (PARTITION BY category
                              ORDER BY COUNT(*) DESC) AS rn
    FROM customer
    GROUP BY category, item_purchased
) AS t
WHERE rn <= 3
ORDER BY category, rn;

-- Insight: Gloves have the highest average rating (3.86).
-- Insight: Hats have the highest discount rate (50%).
-- Insight: About 80% of customers are Loyal; only 2% are New.
-- Insight: Jewelry, Blouse and Pants are top sellers (171 orders each).

-- Q: What is the revenue contribution of each age group?
SELECT age_band, SUM(purchase_amount) AS total_revenue
FROM (
    SELECT purchase_amount,
           CASE
             WHEN age <= 25 THEN '18-25'
             WHEN age <= 40 THEN '26-40'
             WHEN age <= 55 THEN '41-55'
             ELSE '56+'
           END AS age_band
    FROM customer
) AS t
GROUP BY age_band
ORDER BY total_revenue DESC;