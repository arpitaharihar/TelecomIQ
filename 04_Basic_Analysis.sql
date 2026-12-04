#Customer Analysis
USE telecomiq_db;

-- 1. Total number of customers
SELECT 
    COUNT(*) AS total_customers
FROM
    customers;

-- 2. Number of unique cities
SELECT 
    COUNT(DISTINCT city) AS total_cities
FROM
    customers;

-- 3. City-wise customer distribution
SELECT 
    city, COUNT(*) AS total_customers
FROM
    customers
GROUP BY city
ORDER BY total_customers DESC;

-- 4. Customer type distribution
SELECT 
    customer_type, COUNT(*) AS total_customers
FROM
    customers
GROUP BY customer_type
ORDER BY total_customers DESC;

-- 5. Average customer age
SELECT 
    ROUND(AVG(age), 2) AS avg_customer_age
FROM
    customers;

-- 6. Gender-wise customer distribution
SELECT 
    gender, COUNT(*) AS total_customers
FROM
    customers
GROUP BY gender
ORDER BY total_customers DESC;

-- 7. Age group distribution
SELECT 
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        WHEN age > 60 THEN 'Above 60'
        ELSE 'Invalid/Unknown'
    END AS age_group,
    COUNT(*) AS total_customers
FROM
    customers
GROUP BY age_group
ORDER BY total_customers DESC;

-- 8. Year-wise customer joining
SELECT 
    YEAR(join_date) AS joining_year, COUNT(*) AS new_customers
FROM
    customers
WHERE
    join_date IS NOT NULL
GROUP BY YEAR(join_date)
ORDER BY joining_year;

-- 9. Month-wise customer joining
SELECT 
    YEAR(join_date) AS joining_year,
    MONTH(join_date) AS joining_month,
    COUNT(*) AS new_customers
FROM
    customers
WHERE
    join_date IS NOT NULL
GROUP BY YEAR(join_date) , MONTH(join_date)
ORDER BY joining_year , joining_month;

-- 10. Top 5 cities by customer count
SELECT 
    city, COUNT(*) AS total_customers
FROM
    customers
GROUP BY city
ORDER BY total_customers DESC
LIMIT 5;

-- 11. Customer type distribution by city
SELECT 
    city, customer_type, COUNT(*) AS total_customers
FROM
    customers
GROUP BY city , customer_type
ORDER BY city , total_customers DESC;


#Plan Analysis
-- 12. Total number of plans
SELECT 
    COUNT(*) AS total_plans
FROM
    plans;

-- 13. Plan-wise customer subscriptions
SELECT 
    p.plan_name, COUNT(s.subscription_id) AS total_subscriptions
FROM
    plans p
        LEFT JOIN
    subscriptions s ON p.plan_id = s.plan_id
GROUP BY p.plan_id , p.plan_name
ORDER BY total_subscriptions DESC;

-- 14. Plan-wise monthly price
SELECT 
    plan_name, monthly_price
FROM
    plans
ORDER BY monthly_price DESC;

-- 15. Average plan price
SELECT 
    ROUND(AVG(monthly_price), 2) AS avg_plan_price
FROM
    plans;

-- 16. Most expensive and cheapest plans
SELECT 
    MAX(monthly_price) AS highest_plan_price,
    MIN(monthly_price) AS lowest_plan_price
FROM
    plans;

-- 17. Plan-wise data limit
SELECT 
    plan_name, date_limit_gb
FROM
    plans
ORDER BY date_limit_gb DESC;

-- 18. Plan-wise call limit
SELECT 
    plan_name, call_limit_minutes
FROM
    plans
ORDER BY call_limit_minutes DESC;


#Subscription Analysis
-- 19. Total subscriptions
SELECT 
    COUNT(*) AS total_subscriptions
FROM
    subscriptions;

-- 20. Subscription status distribution
SELECT 
    status, COUNT(*) AS total_subscriptions
FROM
    subscriptions
GROUP BY status;

-- 21. Active subscriptions
SELECT 
    COUNT(*) AS active_subscriptions
FROM
    subscriptions
WHERE
    status = 'Active';

-- 22. Churned subscriptions
SELECT 
    COUNT(*) AS churned_subscriptions
FROM
    subscriptions
WHERE
    status = 'Churned';

-- 23. Plan-wise subscription status
SELECT 
    p.plan_name, s.status, COUNT(*) AS total_subscriptions
FROM
    subscriptions s
        JOIN
    plans p ON s.plan_id = p.plan_id
GROUP BY p.plan_name , s.status
ORDER BY p.plan_name;

-- 24. Churn reason distribution
SELECT 
    churn_reason, COUNT(*) AS total_customers
FROM
    subscriptions
WHERE
    churn_reason IS NOT NULL
GROUP BY churn_reason
ORDER BY total_customers DESC;

-- 25. City-wise subscription distribution
SELECT 
    c.city, COUNT(*) AS total_subscriptions
FROM
    subscriptions s
        JOIN
    customers c ON s.customer_id = c.customer_id
GROUP BY c.city
ORDER BY total_subscriptions DESC;

-- 26. Customers with multiple subscriptions
SELECT 
    customer_id, COUNT(*) AS total_subscriptions
FROM
    subscriptions
GROUP BY customer_id
HAVING COUNT(*) > 1;


#Recharge Analysis
-- 27. Total recharge transactions
SELECT COUNT(*) AS total_recharges
FROM recharges;

-- 28. Total recharge amount
SELECT 
    SUM(recharge_amount) AS total_recharge_amount
FROM
    recharges;

-- 29. Average recharge amount
SELECT 
    ROUND(AVG(recharge_amount), 2) AS avg_recharge_amount
FROM
    recharges;

-- 30. Recharge status distribution
SELECT 
    recharge_status, COUNT(*) AS total_recharges
FROM
    recharges
GROUP BY recharge_status;

-- 31. Payment method used for recharges
SELECT 
    payment_method, COUNT(*) AS total_transactions
FROM
    recharges
GROUP BY payment_method
ORDER BY total_transactions DESC;

-- 32. Customer-wise recharge amount
SELECT 
    customer_id, SUM(recharge_amount) AS total_recharge_amount
FROM
    recharges
GROUP BY customer_id
ORDER BY total_recharge_amount DESC;

-- 33. Monthly recharge amount
SELECT 
    YEAR(recharge_date) AS recharge_year,
    MONTH(recharge_date) AS recharge_month,
    SUM(recharge_amount) AS total_recharge_amount
FROM
    recharges
WHERE
    recharge_date IS NOT NULL
GROUP BY YEAR(recharge_date) , MONTH(recharge_date)
ORDER BY recharge_year , recharge_month;

-- 34. Top 5 customers by recharge amount
SELECT 
    customer_id, SUM(recharge_amount) AS total_recharge_amount
FROM
    recharges
GROUP BY customer_id
ORDER BY total_recharge_amount DESC
LIMIT 5;

-- 35. Successful and failed recharge counts
SELECT 
    SUM(CASE
        WHEN recharge_status = 'Success' THEN 1
        ELSE 0
    END) AS successful_recharges,
    SUM(CASE
        WHEN recharge_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_recharges
FROM
    recharges;


#Revenue and Payment Analysis
-- 36. Total payment amount
SELECT 
    SUM(payment_amount) AS total_payment_amount
FROM
    payments;

-- 37. Payment status distribution
SELECT 
    payment_status, COUNT(*) AS total_payments
FROM
    payments
GROUP BY payment_status;

-- 38. Payment method distribution
SELECT 
    payment_method, COUNT(*) AS total_transactions
FROM
    payments
GROUP BY payment_method;

-- 39. Successful payment amount
SELECT 
    SUM(payment_amount) AS successful_payment_amount
FROM
    payments
WHERE
    payment_status = 'Success';

-- 40. Failed payment amount
SELECT 
    SUM(payment_amount) AS failed_payment_amount
FROM
    payments
WHERE
    payment_status = 'Failed';

-- 41. Monthly successful payment amount
SELECT 
    YEAR(payment_date) AS payment_year,
    MONTH(payment_date) AS payment_month,
    SUM(payment_amount) AS monthly_revenue
FROM
    payments
WHERE
    payment_status = 'Success'
        AND payment_date IS NOT NULL
GROUP BY YEAR(payment_date) , MONTH(payment_date)
ORDER BY payment_year , payment_month;

-- 42. Payment status by payment method
SELECT 
    payment_method,
    payment_status,
    COUNT(*) AS total_transactions
FROM
    payments
GROUP BY payment_method , payment_status
ORDER BY payment_method;

#Usage Analysis
-- 43. Total usage records
SELECT 
    COUNT(*) AS total_usage_records
FROM
    usage_records;

-- 44. Total data usage
SELECT 
    ROUND(SUM(data_used_gb), 2) AS total_data_used_gb
FROM
    usage_records;

-- 45. Average data usage
SELECT 
    ROUND(AVG(data_used_gb), 2) AS avg_data_usage_gb
FROM
    usage_records;

-- 46. Total call minutes
SELECT 
    SUM(call_minute) AS total_call_minutes
FROM
    usage_records;

-- 47. Average call minutes
SELECT 
    ROUND(AVG(call_minute), 2) AS avg_call_minutes
FROM
    usage_records;

-- 48. Total SMS count
SELECT 
    SUM(sms_count) AS total_sms
FROM
    usage_records;

-- 49. Customer-wise data usage
SELECT 
    customer_id,
    ROUND(SUM(data_used_gb), 2) AS total_data_used_gb
FROM
    usage_records
GROUP BY customer_id
ORDER BY total_data_used_gb DESC;

-- 50. Top 5 customers by data usage
SELECT 
    customer_id,
    ROUND(SUM(data_used_gb), 2) AS total_data_used_gb
FROM
    usage_records
GROUP BY customer_id
ORDER BY total_data_used_gb DESC
LIMIT 5;

-- 51. Monthly data usage
SELECT 
    YEAR(usage_date) AS usage_year,
    MONTH(usage_date) AS usage_month,
    ROUND(SUM(data_used_gb), 2) AS monthly_data_usage
FROM
    usage_records
WHERE
    usage_date IS NOT NULL
GROUP BY YEAR(usage_date) , MONTH(usage_date)
ORDER BY usage_year , usage_month;


#Complaint Analysis
-- 52. Total complaints
SELECT 
    COUNT(*) AS total_complaints
FROM
    complaints;

-- 53. Complaint status distribution
SELECT 
    status, COUNT(*) AS total_complaints
FROM
    complaints
GROUP BY status;

-- 54. Complaint priority distribution
SELECT 
    priority, COUNT(*) AS total_complaints
FROM
    complaints
GROUP BY priority;

-- 55. Complaint type distribution
SELECT 
    complaint_type, COUNT(*) AS total_complaints
FROM
    complaints
GROUP BY complaint_type
ORDER BY total_complaints DESC;

-- 56. Customer-wise complaint count
SELECT 
    customer_id, COUNT(*) AS total_complaints
FROM
    complaints
GROUP BY customer_id
ORDER BY total_complaints DESC;

-- 57. Customers with 3 or more complaints
SELECT 
    customer_id, COUNT(*) AS total_complaints
FROM
    complaints
GROUP BY customer_id
HAVING COUNT(*) >= 3;

-- 58. Monthly complaint trend
SELECT 
    YEAR(complaint_date) AS complaint_year,
    MONTH(complaint_date) AS complaint_month,
    COUNT(*) AS total_complaints
FROM
    complaints
WHERE
    complaint_date IS NOT NULL
GROUP BY YEAR(complaint_date) , MONTH(complaint_date)
ORDER BY complaint_year , complaint_month;


#Service Incident Analysis
-- 59. Total service incidents
SELECT 
    COUNT(*) AS total_incidents
FROM
    service_incidents;

-- 60. Incident type distribution
SELECT 
    incident_type, COUNT(*) AS total_incidents
FROM
    service_incidents
GROUP BY incident_type;

-- 61. Incident severity distribution
SELECT 
    severity, COUNT(*) AS total_incidents
FROM
    service_incidents
GROUP BY severity;

-- 62. City-wise incidents
SELECT 
    affected_city, COUNT(*) AS total_incidents
FROM
    service_incidents
GROUP BY affected_city
ORDER BY total_incidents DESC;

-- 63. Incident status distribution
SELECT 
    incident_status, COUNT(*) AS total_incidents
FROM
    service_incidents
GROUP BY incident_status;


#Campaign Analysis
-- 64. Total campaigns
SELECT 
    COUNT(*) AS total_campaigns
FROM
    campaigns;

-- 65. Campaign-wise customer participation
SELECT 
    c.campaign_id, COUNT(cc.customer_id) AS total_customers
FROM
    campaigns c
        LEFT JOIN
    customer_campaigns cc ON c.campaign_id = cc.campaign_id
GROUP BY c.campaign_id;

-- 66. Campaign response distribution
SELECT 
    response_status, COUNT(*) AS total_responses
FROM
    customer_campaigns
GROUP BY response_status;

-- 67. Offer acceptance distribution
SELECT 
    offer_accepted, COUNT(*) AS total_customers
FROM
    customer_campaigns
GROUP BY offer_accepted;

-- 68. Campaign-wise accepted offers
SELECT 
    campaign_id, COUNT(*) AS accepted_offers
FROM
    customer_campaigns
WHERE
    offer_accepted = 1
GROUP BY campaign_id
ORDER BY accepted_offers DESC;



