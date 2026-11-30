use telecomiq_db;

#1. Check total records in all tables
SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL SELECT 'plans', COUNT(*) FROM plans
UNION ALL SELECT 'subscriptions', COUNT(*) FROM subscriptions
UNION ALL SELECT 'recharges', COUNT(*) FROM recharges
UNION ALL SELECT 'usage_records', COUNT(*) FROM usage_records
UNION ALL SELECT 'service_incidents', COUNT(*) FROM service_incidents
UNION ALL SELECT 'complaints', COUNT(*) FROM complaints
UNION ALL SELECT 'campaigns', COUNT(*) FROM campaigns
UNION ALL SELECT 'customer_campaigns', COUNT(*) FROM customer_campaigns
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

#2: Check duplicate Records

#find duplicate customer IDs
SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


#Check duplicate recharge records
SELECT 
    customer_id,
    recharge_date,
    recharge_amount,
    COUNT(*) AS duplicate_count
FROM
    recharges
GROUP BY customer_id , recharge_date , recharge_amount
HAVING COUNT(*) > 1;

#3 Check missing value(NULL)
#Find customers with missing information.
SELECT 
    *
FROM
    customers
WHERE
    first_name IS NULL OR last_name IS NULL
        OR age IS NULL
        OR city IS NULL
        OR join_date IS NULL;

#Check missing recharge information
SELECT 
    *
FROM
    recharges
WHERE
    recharge_amount IS NULL
        OR recharge_date IS NULL
        OR recharge_status IS NULL;


#check missing complaint information
SELECT 
    *
FROM
    complaints
WHERE
    complaint_type IS NULL
        OR complaint_date IS NULL
        OR status IS NULL;

#check invalid values
SELECT 
    *
FROM
    customers
WHERE
    age < 18 OR age > 100;

# Check invalid usage records
SELECT 
    *
FROM
    usage_records
WHERE
    data_used_gb < 0 OR call_minute < 0
        OR sms_count < 0;

#check invalid plan prices
select * from plans where monthly_price <= 0;


#5 Check Foreign key relationship 
#check subscription without customers
SELECT 
    s.*
FROM
    subscriptions s
        LEFT JOIN
    customers c ON s.customer_id = c.customer_id
WHERE
    c.customer_id IS NULL;


#check subscription without valid plans
SELECT 
    s.*
FROM
    subscriptions s
        LEFT JOIN
    plans p ON s.plan_id = p.plan_id
WHERE
    p.plan_id IS NULL;


#check recharge without customers
SELECT 
    r.*
FROM
    recharges r
        LEFT JOIN
    customers c ON r.customer_id = c.customer_id
WHERE
    c.customer_id IS NULL;


#check complaints without customers
SELECT 
    co.*
FROM
    complaints co
        LEFT JOIN
    customers c ON co.customer_id = c.customer_id
WHERE
    c.customer_id IS NULL;

#Recharge and payment amount mismatch
SELECT
    r.recharge_id,
    r.recharge_amount,
    p.payment_amount
FROM recharges r
JOIN payments p
    ON r.recharge_id = p.recharge_id
WHERE r.recharge_amount <> p.payment_amount;

#Check duplicate campaign assignments
SELECT
    customer_id,
    campaign_id,
    COUNT(*) AS total_assignments
FROM customer_campaigns
GROUP BY customer_id, campaign_id
HAVING COUNT(*) > 1;

#Resolved complaints without resolution dates
SELECT *
FROM complaints
WHERE status = 'Resolved'
AND resolution_date IS NULL;

#check payments without recharges
SELECT 
    p.*
FROM
    payments p
        LEFT JOIN
    recharges r ON p.recharge_id = r.recharge_id
WHERE
    r.recharge_id IS NULL;



#customers without subscriptions
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customers c
LEFT JOIN subscriptions s
    ON c.customer_id = s.customer_id
WHERE s.subscription_id IS NULL;

#Complaints without valid service incidents
SELECT co.*

FROM complaints co
LEFT JOIN service_incidents si
    ON co.incident_id = si.incident_id
WHERE co.incident_id IS NOT NULL
  AND si.incident_id IS NULL;

#Check Data Inconsistencies 
#Check subscription and dates
SELECT 
    *
FROM
    subscriptions
WHERE
    end_date < start_date;
    
#check complaints resolution dates
SELECT 
    *
FROM
    complaints
WHERE
    resolution_date < complaint_date;
    
#Check campaign dates
SELECT 
    *
FROM
    campaigns
WHERE
    end_date < start_date;
    
    
#check categorical values
#check customer type
SELECT 
    customer_type, COUNT(*) AS total
FROM
    customers
GROUP BY customer_type;

#check customer status
SELECT 
    status, COUNT(*) AS total
FROM
    subscriptions
GROUP BY status;

#check recharge status
SELECT 
    recharge_status, COUNT(*) AS total
FROM
    recharges
GROUP BY recharge_status;

#check payment status
SELECT 
    payment_status, COUNT(*) AS total
FROM
    payments
GROUP BY payment_status;

#check complaint priorities
SELECT 
    priority, COUNT(*) AS total
FROM
    complaints
GROUP BY priority ;

#check business specific data quanlity
#customer with multiple subscriptions
SELECT 
    customer_id, COUNT(*) AS total_subscriptions
FROM
    subscriptions
GROUP BY customer_id
HAVING COUNT(*) > 1;

#customers with repeated complaints
SELECT 
    customer_id, COUNT(*) AS total_complaints
FROM
    complaints
GROUP BY customer_id
HAVING COUNT(*) >= 3;

#failed payment transactions
SELECT 
    *
FROM
    payments
WHERE
    payment_status = 'Failed';

#customers without any recharge
SELECT 
    c.customer_id, c.first_name, c.last_name
FROM
    customers c
        LEFT JOIN
    recharges r ON c.customer_id = r.customer_id
WHERE
    r.recharge_id IS NULL;
    
    
#check missing payment information
SELECT 
    *
FROM
    payments
WHERE
    payment_amount IS NULL
        OR payment_status IS NULL;
    
#check invalid payment amounts
SELECT 
    *
FROM
    payments
WHERE
    payment_amount <= 0;
    

#check invalid service incident dates
SELECT 
    *
FROM
    service_incidents
WHERE
    end_time < start_time;
    
    
#Check customers with recharge dates before joining
SELECT
    r.recharge_id,
    r.customer_id,
    r.recharge_date,
    c.join_date
FROM recharges r
JOIN customers c
    ON r.customer_id = c.customer_id
WHERE r.recharge_date < c.join_date;


#Check missing usage information
SELECT *
FROM usage_records
WHERE usage_date IS NULL
   OR call_minute IS NULL
   OR data_used_gb IS NULL
   OR sms_count IS NULL;
   
#Check missing subscription information
SELECT *
FROM subscriptions
WHERE start_date IS NULL
   OR status IS NULL
   OR customer_id IS NULL
   OR plan_id IS NULL;
   
#Check missing service incident information
SELECT *
FROM service_incidents
WHERE incident_type IS NULL
   OR start_time IS NULL
   OR incident_status IS NULL;
   
#check missing customer IDs in recharges
SELECT 
    *
FROM
    recharges
WHERE
    customer_id IS NULL;

#check invalid recharge amounts
SELECT 
    *
FROM
    recharges
WHERE
    recharge_amount <= 0;
    
#Check invalid campaign budgets and discounts
SELECT *
FROM campaigns
WHERE campaign_budget < 0
   OR discount_amount < 0;
   
#Check invalid complaint dates
SELECT *
FROM complaints
WHERE complaint_date IS NULL
   OR (resolution_date IS NOT NULL
       AND resolution_date < complaint_date);