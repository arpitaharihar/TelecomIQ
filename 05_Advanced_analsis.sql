-- Part 1: Revenue Analysis
-- 1. Monthly revenue analysis
SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS revenue_month,
    SUM(p.payment_amount) AS total_revenue
FROM
    payments p
WHERE
    p.payment_status = 'Success'
GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m')
ORDER BY revenue_month


-- 2. Month-over-month revenue growth using CTE and LAG()-- 
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(payment_date, '%Y-%m') AS revenue_month,
        SUM(payment_amount) AS total_revenue
    FROM payments
    WHERE payment_status = 'Success'
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
),
revenue_growth AS (
    SELECT
        revenue_month,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY revenue_month) AS previous_revenue
    FROM monthly_revenue
)
SELECT
    revenue_month,
    total_revenue,
    previous_revenue,
    total_revenue - previous_revenue AS revenue_change,
    ROUND(
        (total_revenue - previous_revenue) * 100.0 /
        NULLIF(previous_revenue, 0), 2
    ) AS growth_percentage
FROM revenue_growth
ORDER BY revenue_month;


-- 3. Top 3 revenue-generating customers in each city
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.city,
        SUM(p.payment_amount) AS total_revenue
    FROM customers c
    JOIN recharges r
        ON c.customer_id = r.customer_id
    JOIN payments p
        ON r.recharge_id = p.recharge_id
    WHERE p.payment_status = 'Success'
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name,
        c.city
),
ranked_customers AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY city
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM customer_revenue
)
SELECT *
FROM ranked_customers
WHERE revenue_rank <= 3
ORDER BY city, revenue_rank;


#City-wise revenue analysis
SELECT 
    c.city,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    SUM(p.payment_amount) AS total_revenue,
    ROUND(AVG(p.payment_amount), 2) AS average_payment
FROM
    customers c
        JOIN
    recharges r ON c.customer_id = r.customer_id
        JOIN
    payments p ON r.recharge_id = p.recharge_id
WHERE
    p.payment_status = 'Success'
GROUP BY c.city
ORDER BY total_revenue DESC;


#5. Customers spending above the average customer revenue
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(p.payment_amount) AS total_revenue
    FROM customers c
    JOIN recharges r
        ON c.customer_id = r.customer_id
    JOIN payments p
        ON r.recharge_id = p.recharge_id
    WHERE p.payment_status = 'Success'
    GROUP BY c.customer_id, c.first_name, c.last_name
)
SELECT *
FROM customer_revenue
WHERE total_revenue > (
    SELECT AVG(total_revenue)
    FROM customer_revenue
)
ORDER BY total_revenue DESC;


-- Part 2: Plan Analysis
-- 6. Most popular mobile plans
SELECT 
    p.plan_id,
    p.plan_name,
    p.monthly_price,
    COUNT(DISTINCT s.customer_id) AS total_customers
FROM
    plans p
        JOIN
    subscriptions s ON p.plan_id = s.plan_id
GROUP BY p.plan_id , p.plan_name , p.monthly_price
ORDER BY total_customers DESC;



-- 7. Rank plans based on subscription count
WITH plan_summary AS (
    SELECT
        p.plan_id,
        p.plan_name,
        COUNT(DISTINCT s.customer_id) AS total_customers
    FROM plans p
    LEFT JOIN subscriptions s
        ON p.plan_id = s.plan_id
    GROUP BY p.plan_id, p.plan_name
)
SELECT
    *,
    DENSE_RANK() OVER (
        ORDER BY total_customers DESC
    ) AS plan_rank
FROM plan_summary;

-- 8. Plan-wise churn analysis
SELECT 
    p.plan_name,
    COUNT(DISTINCT s.customer_id) AS total_customers,
    COUNT(DISTINCT CASE
            WHEN s.status = 'Churned' THEN s.customer_id
        END) AS churned_customers,
    ROUND(COUNT(DISTINCT CASE
                    WHEN s.status = 'Churned' THEN s.customer_id
                END) * 100.0 / NULLIF(COUNT(DISTINCT s.customer_id), 0),
            2) AS churn_percentage
FROM
    plans p
        JOIN
    subscriptions s ON p.plan_id = s.plan_id
GROUP BY p.plan_id , p.plan_name
ORDER BY churn_percentage DESC;



-- Part 3: Customer Behaviour Analysis
-- 9. Customers with declining monthly recharge amounts
WITH monthly_recharges AS (
    SELECT
        customer_id,
        DATE_FORMAT(recharge_date, '%Y-%m') AS recharge_month,
        SUM(recharge_amount) AS total_recharge
    FROM recharges
    WHERE recharge_status = 'Success'
    GROUP BY customer_id, DATE_FORMAT(recharge_date, '%Y-%m')
),
recharge_trends AS (
    SELECT
        customer_id,
        recharge_month,
        total_recharge,
        LAG(total_recharge) OVER (
            PARTITION BY customer_id
            ORDER BY recharge_month
        ) AS previous_recharge
    FROM monthly_recharges
)
SELECT
    customer_id,
    recharge_month,
    total_recharge,
    previous_recharge,
    ROUND(
        (previous_recharge - total_recharge) * 100.0 /
        NULLIF(previous_recharge, 0), 2
    ) AS decline_percentage
FROM recharge_trends
WHERE total_recharge < previous_recharge
ORDER BY customer_id, recharge_month;



-- 10. Customers with a data usage drop of 60% or more
WITH monthly_usage AS (
    SELECT
        customer_id,
        DATE_FORMAT(usage_date, '%Y-%m') AS usage_month,
        SUM(data_used_gb) AS total_usage
    FROM usage_records
    GROUP BY customer_id, DATE_FORMAT(usage_date, '%Y-%m')
),
usage_trends AS (
    SELECT
        customer_id,
        usage_month,
        total_usage,
        LAG(total_usage) OVER (
            PARTITION BY customer_id
            ORDER BY usage_month
        ) AS previous_usage
    FROM monthly_usage
)
SELECT
    customer_id,
    usage_month,
    total_usage,
    previous_usage,
    ROUND(
        (previous_usage - total_usage) * 100.0 /
        NULLIF(previous_usage, 0), 2
    ) AS usage_drop_percentage
FROM usage_trends
WHERE previous_usage > 0
  AND total_usage <= previous_usage * 0.40
ORDER BY usage_drop_percentage DESC;


-- 11. Customers with 4 or more complaints in the latest 30 days of available data
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(co.complaint_id) AS total_complaints
FROM
    customers c
        JOIN
    complaints co ON c.customer_id = co.customer_id
WHERE
    co.complaint_date >= (SELECT 
            DATE_SUB(MAX(complaint_date),
                    INTERVAL 30 DAY)
        FROM
            complaints)
GROUP BY c.customer_id , c.first_name , c.last_name
HAVING COUNT(co.complaint_id) >= 4
ORDER BY total_complaints DESC;


-- 12. Customers with unresolved complaints
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(co.complaint_id) AS unresolved_complaints
FROM
    customers c
        JOIN
    complaints co ON c.customer_id = co.customer_id
WHERE
    co.status <> 'Resolved'
GROUP BY c.customer_id , c.first_name , c.last_name
ORDER BY unresolved_complaints DESC;


-- 13. Average complaint resolution time by complaint type
SELECT 
    complaint_type,
    COUNT(*) AS total_complaints,
    ROUND(AVG(DATEDIFF(resolution_date, complaint_date)),
            2) AS average_resolution_days
FROM
    complaints
WHERE
    resolution_date IS NOT NULL
GROUP BY complaint_type
ORDER BY average_resolution_days DESC;


-- Part 4: Churn Analysis
-- 14. Overall customer churn rate
SELECT 
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT CASE
            WHEN status = 'Churned' THEN customer_id
        END) AS churned_customers,
    ROUND(COUNT(DISTINCT CASE
                    WHEN status = 'Churned' THEN customer_id
                END) * 100.0 / NULLIF(COUNT(DISTINCT customer_id), 0),
            2) AS churn_rate_percentage
FROM
    subscriptions;



-- 15. Most common churn reasons
SELECT 
    churn_reason, COUNT(*) AS total_churned_subscriptions
FROM
    subscriptions
WHERE
    status = 'Churned'
        AND churn_reason IS NOT NULL
GROUP BY churn_reason
ORDER BY total_churned_subscriptions DESC;


-- 16. Monthly churn trend
SELECT 
    DATE_FORMAT(end_date, '%Y-%m') AS churn_month,
    COUNT(*) AS churned_subscriptions
FROM
    subscriptions
WHERE
    status = 'Churned'
        AND end_date IS NOT NULL
GROUP BY DATE_FORMAT(end_date, '%Y-%m')
ORDER BY churn_month;


-- Part 5: Payment Analysis
-- 17. Payment failure analysis by payment method
SELECT 
    payment_method,
    COUNT(*) AS total_payments,
    SUM(CASE
        WHEN payment_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_payments,
    ROUND(SUM(CASE
                WHEN payment_status = 'Failed' THEN 1
                ELSE 0
            END) * 100.0 / COUNT(*),
            2) AS failure_percentage
FROM
    payments
GROUP BY payment_method
ORDER BY failure_percentage DESC;


-- 18. Overall payment success 
SELECT 
    COUNT(*) AS total_payments,
    SUM(CASE
        WHEN payment_status = 'Success' THEN 1
        ELSE 0
    END) AS successful_payments,
    SUM(CASE
        WHEN payment_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_payments,
    ROUND(SUM(CASE
                WHEN payment_status = 'Success' THEN 1
                ELSE 0
            END) * 100.0 / COUNT(*),
            2) AS success_percentage
FROM
    payments;


--  19. Recharge success rate by recharge status
SELECT 
    recharge_status,
    COUNT(*) AS total_recharges,
    ROUND(COUNT(*) * 100.0 / (SELECT 
                    COUNT(*)
                FROM
                    recharges),
            2) AS percentage
FROM
    recharges
GROUP BY recharge_status;


-- Part 6: Advanced – Early Customer Warning System
--  20. Complete Early Customer Warning System
WITH monthly_recharges AS (
    SELECT
        customer_id,
        DATE_FORMAT(recharge_date, '%Y%m') AS recharge_month,
        SUM(recharge_amount) AS total_recharge
    FROM recharges
    WHERE recharge_status = 'Success'
    GROUP BY customer_id, DATE_FORMAT(recharge_date, '%Y%m')
),

recharge_lags AS (
    SELECT
        customer_id,
        recharge_month,
        total_recharge,

        LAG(total_recharge, 1) OVER (
            PARTITION BY customer_id
            ORDER BY recharge_month
        ) AS previous_recharge,

        LAG(total_recharge, 2) OVER (
            PARTITION BY customer_id
            ORDER BY recharge_month
        ) AS two_months_ago,

        LAG(recharge_month, 1) OVER (
            PARTITION BY customer_id
            ORDER BY recharge_month
        ) AS previous_month,

        LAG(recharge_month, 2) OVER (
            PARTITION BY customer_id
            ORDER BY recharge_month
        ) AS two_months_before,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY recharge_month DESC
        ) AS rn
    FROM monthly_recharges
),

recharge_warning AS (
    SELECT
        customer_id,
        CASE
            WHEN total_recharge < previous_recharge
             AND previous_recharge < two_months_ago
             AND PERIOD_DIFF(recharge_month, previous_month) = 1
             AND PERIOD_DIFF(previous_month, two_months_before) = 1
            THEN 1
            ELSE 0
        END AS recharge_decline_flag
    FROM recharge_lags
    WHERE rn = 1
),

monthly_usage AS (
    SELECT
        customer_id,
        DATE_FORMAT(usage_date, '%Y%m') AS usage_month,
        SUM(data_used_gb) AS total_usage
    FROM usage_records
    GROUP BY customer_id, DATE_FORMAT(usage_date, '%Y%m')
),

usage_lags AS (
    SELECT
        customer_id,
        usage_month,
        total_usage,

        LAG(total_usage) OVER (
            PARTITION BY customer_id
            ORDER BY usage_month
        ) AS previous_usage,

        LAG(usage_month) OVER (
            PARTITION BY customer_id
            ORDER BY usage_month
        ) AS previous_usage_month,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY usage_month DESC
        ) AS rn
    FROM monthly_usage
),

usage_warning AS (
    SELECT
        customer_id,
        CASE
            WHEN previous_usage > 0
             AND total_usage <= previous_usage * 0.40
             AND PERIOD_DIFF(usage_month, previous_usage_month) = 1
            THEN 1
            ELSE 0
        END AS usage_drop_flag
    FROM usage_lags
    WHERE rn = 1
),

complaint_warning AS (
    SELECT
        c.customer_id,
        COUNT(co.complaint_id) AS complaint_count,
        CASE
            WHEN COUNT(co.complaint_id) >= 4 THEN 1
            ELSE 0
        END AS complaint_flag
    FROM customers c
    LEFT JOIN complaints co
        ON c.customer_id = co.customer_id
       AND co.complaint_date >= (
            SELECT DATE_SUB(MAX(complaint_date), INTERVAL 30 DAY)
            FROM complaints
       )
    GROUP BY c.customer_id
),

customer_risk AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.city,

        COALESCE(rw.recharge_decline_flag, 0) AS recharge_decline_flag,
        COALESCE(uw.usage_drop_flag, 0) AS usage_drop_flag,
        COALESCE(cw.complaint_flag, 0) AS complaint_flag,
        COALESCE(cw.complaint_count, 0) AS complaint_count,

        COALESCE(rw.recharge_decline_flag, 0)
        + COALESCE(uw.usage_drop_flag, 0)
        + COALESCE(cw.complaint_flag, 0) AS risk_score

    FROM customers c

    LEFT JOIN recharge_warning rw
        ON c.customer_id = rw.customer_id

    LEFT JOIN usage_warning uw
        ON c.customer_id = uw.customer_id

    LEFT JOIN complaint_warning cw
        ON c.customer_id = cw.customer_id
)

SELECT
    *,
    CASE
        WHEN risk_score = 3 THEN 'High Risk'
        WHEN risk_score = 2 THEN 'Medium Risk'
        WHEN risk_score = 1 THEN 'Low Risk'
        ELSE 'No Warning'
    END AS risk_level
FROM customer_risk
ORDER BY risk_score DESC, complaint_count DESC;