create database cutomer_behavior;
use cutomer_behavior;

show tables;

select *from customer;

-- what is the total revenue genrated by male and female?
select gender,sum(purchase_amount) as revenue
from customer
group by gender;

-- which cutomer use discount but still spend more then average purchase amount?
select * from customer
where discount_applied='yes' and purchase_amount > (select avg(purchase_amount) from customer);

-- which are the top 5 product with the highest average review rating?
select item_purchased as product,avg(review_rating)as 'average_review_rating' from customer
group by product
order by average_review_rating desc
limit 5;

-- capture the average purchas amount between standard and express shipping?
select shipping_type,avg(purchase_amount) from customer
where shipping_type in ('Express','Standard')
group by shipping_type;

-- Do subscribed cutomer spend more? compare average spend and total revenue
-- between subsribers and non subscribes?
select subscription_status,avg(purchase_amount) as 'avg_spend',sum(purchase_amount) as 'total_revenue' from customer
group by subscription_status 
order by total_revenue,avg_spend desc;

-- which 5 products have highest percentage of purchase with discount applied?
select item_purchased,
round(100 * sum(case when discount_applied ='yes' then 1 else 0 end)/count(*),2) as 'discount_type'
from customer
group by item_purchased
order by discount_type desc
limit 5;

-- segment customers into new,returning and loyal customers based on their total
-- number of pervious purchase ,and count of each segment.
with customer_type as(
select customer_id,previous_purchases,
case
	when previous_purchases =1 then 'New'
    when previous_purchases between 2 and 10 then 'Returning'
    else 'loyal'
    end as customer_segment
from customer
)

select customer_segment,count(*) as 'number_of_cutomers'
from customer_type
group by customer_segment;


-- what are the top 3 most purchased prodect within each category?
WITH item_counts AS (
    SELECT category,
           item_purchased,
           COUNT(customer_id) AS total_orders,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(customer_id) DESC) AS item_rank
    FROM customer
    GROUP BY category, item_purchased
)
SELECT item_rank,category, item_purchased, total_orders
FROM item_counts
WHERE item_rank <=3;

-- Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
SELECT subscription_status,
       COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

-- What is the revenue contribution of each age group? 
select age_group, sum(purchase_amount) as "Total_Revenue"from customer
group by age_group
order by Total_Revenue desc;	