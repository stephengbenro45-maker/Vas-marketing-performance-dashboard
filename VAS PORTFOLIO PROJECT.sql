-- Database: VAS PROJECT 

-- DROP DATABASE IF EXISTS "VAS PROJECT ";


  /*
Project: Marketing Channel Performance & Credit Risk Analysis

Objective:
To identify which marketing channels generate the strongest business performance by analyzing customer
acquisition, loan repayment, profitability, late loans, default rates, and marketing efficiency.

Tools:
PostgreSQL
*/



   

      CREATE TABLE dim_customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    gender VARCHAR(10),
    age INT,
    age_group VARCHAR(20),
    region VARCHAR(50),
    state VARCHAR(50),
    kyc_level VARCHAR(20),
    signup_date DATE,
    campaign_id INT
         );




   CREATE TABLE dim_marketing_channels (
    channel_id SERIAL PRIMARY KEY,
    channel_name VARCHAR(50));




  CREATE TABLE dim_campaigns (
    campaign_id SERIAL PRIMARY KEY,
    campaign_name VARCHAR(100),
    channel_id INT REFERENCES dim_marketing_channels(channel_id),
    start_date DATE,
    end_date DATE,
    marketing_budget NUMERIC(15,2));



   CREATE TABLE fact_loanss (
    loan_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES dim_customers(customer_id),
    loan_date DATE,
    loan_amount NUMERIC(12,2),
    interest_rate NUMERIC(5,2),
    interest_band VARCHAR(20),
    loan_term_months INT,
    due_date DATE,
    repayment_date DATE,
    loan_status VARCHAR(20),
    repayment_amount NUMERIC(12,2),
    days_overdue INT);
  


CREATE TABLE fact_marketing_performance (
performance_id SERIAL PRIMARY KEY,
 campaign_id INT REFERENCES dim_campaigns(campaign_id),
report_date DATE,
impressions INT,
clicks INT,
conversions INT,
marketing_spend NUMERIC(15,2));

    




   CREATE TABLE fact_paymentss (
    payment_id SERIAL PRIMARY KEY,
    loan_id INT NOT NULL REFERENCES fact_loanss(loan_id),
    installment_no INT NOT NULL,
    payment_date DATE,
    payment_amount NUMERIC(12,2),
    payment_method VARCHAR(30),
    payment_status VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);


 

  select * from fact_loanss limit 10;
       select * from dim_campaigns limit 10;
        select * from fact_paymentss limit 10;
		 select * from dim_marketing_channels limit 10;
            select * from dim_customers limit 10;
			 select * from marketing







  
   

    SELECT
l.loan_id,
c.customer_id,
c.kyc_level,
mc.channel_name,
l.interest_band
FROM fact_loanss l
   JOIN dim_customers c
       ON l.customer_id=c.customer_id
         JOIN dim_campaigns cp
           ON c.campaign_id=cp.campaign_id
             JOIN dim_marketing_channels mc
               ON cp.channel_id=mc.channel_id;



  
			  
			    
		   



          SELECT
    COUNT(*) AS total_loans,
SUM(CASE
            WHEN loan_status = 'Defaulted'
            THEN 1
            ELSE 0
        END) AS Defaulted_loans,
ROUND(
        SUM(CASE
                WHEN loan_status = 'Defaulted'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS Defaulted_rate
FROM fact_loanss;


    SELECT
    COUNT(*) AS total_loans,
SUM( CASE
            WHEN loan_status = 'Late'
            THEN 1
            ELSE 0
        END) AS late_loans,
ROUND(
        SUM( CASE
                WHEN loan_status = 'Late'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS late_rate
FROM fact_loanss l;


	     
        

			


       SELECT
   c.region,
    COUNT(DISTINCT c.customer_id) AS customers,
       COUNT(DISTINCT l.loan_id) AS loans,
         SUM(CASE
        WHEN s.payment_status='Successful'
        THEN s.payment_amount
        ELSE 0
    END) AS total_repayment,
	SUM(CASE
            WHEN loan_status = 'Late'
            THEN 1
            ELSE 0
        END) AS Late_loans,
ROUND(SUM(CASE
                WHEN loan_status = 'Late'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS Late_rate
FROM dim_customers c
LEFT JOIN fact_loanss l
ON c.customer_id=l.customer_id
LEFT JOIN fact_paymentss s
ON l.loan_id=s.loan_id
GROUP BY 1
ORDER BY total_repayment DESC;
      
					   
      SELECT
   c.kyc_level,
    COUNT(DISTINCT c.customer_id) AS customers,
       COUNT(DISTINCT l.loan_id) AS loans,
         SUM(CASE
        WHEN s.payment_status='Successful'
        THEN s.payment_amount
        ELSE 0
    END) AS total_repayment,
	SUM(CASE
            WHEN loan_status = 'Late'
            THEN 1
            ELSE 0
        END) AS Late_loans,
ROUND(SUM(CASE
                WHEN loan_status = 'Late'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS Late_rate
FROM dim_customers c
LEFT JOIN fact_loanss l
ON c.customer_id=l.customer_id
LEFT JOIN fact_paymentss s
ON l.loan_id=s.loan_id
GROUP BY 1
ORDER BY total_repayment DESC;
    
		   
				    
				select 
				   interest_band,
				    COUNT(*) AS total_loans,
SUM(CASE
            WHEN loan_status = 'Late'
            THEN 1
            ELSE 0
        END) AS late_loans,
ROUND(
        SUM(CASE
                WHEN loan_status = 'Late'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS late_rate
FROM fact_loanss
group by 1;
				   
				      
         SELECT
    CASE
        WHEN l.loan_amount < 50000 THEN 'Below ₦50k'
        WHEN l.loan_amount BETWEEN 50000 AND 99999 THEN '₦50k - ₦99k'
        WHEN l.loan_amount BETWEEN 100000 AND 199999 THEN '₦100k - ₦199k'
        WHEN l.loan_amount BETWEEN 200000 AND 499999 THEN '₦200k - ₦499k'
        ELSE '₦500k+'
    END AS loan_band,
 COUNT(*) AS total_loans,
SUM(CASE
            WHEN s.payment_status='Late'
            THEN 1 ELSE 0
        END) AS late_loans,
 ROUND(
        SUM(CASE
                WHEN s.payment_status='Late'
                THEN 1 ELSE 0
            END)*100.0
        /COUNT(*),2) AS late_rate
FROM fact_loanss l
JOIN fact_paymentss s
ON l.loan_id=s.loan_id
GROUP BY 1
ORDER BY 4 DESC;



 SELECT
    p.campaign_name,
    COUNT(*) AS successful_payments,
    SUM(s.payment_amount) AS repayment
   FROM fact_paymentss s
       JOIN fact_loanss l
    ON s.loan_id = l.loan_id
        JOIN dim_customers c
    ON l.customer_id = c.customer_id
        JOIN dim_campaigns p
    ON c.campaign_id = p.campaign_id
      WHERE s.payment_status = 'Successful'
         GROUP BY p.campaign_name
           ORDER BY repayment DESC;






    SELECT 
	    p.campaign_name,
		COUNT(*) AS total_loans,
        SUM(CASE
            WHEN loan_status = 'Defaulted'
            THEN 1
            ELSE 0
        END) AS Defaulted_loans,
ROUND(
        SUM(CASE
                WHEN loan_status = 'Defaulted'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS Defaulted_rate,
COUNT(
        DISTINCT CASE
            WHEN l.loan_status='Late'
            THEN l.loan_id
        END
    ) AS late_loans,
ROUND(
        COUNT(
            DISTINCT CASE
                WHEN l.loan_status='Late'
                THEN l.loan_id
            END
        )*100.0
        /
        COUNT(DISTINCT l.loan_id),
        2
    ) from dim_campaigns p
		 join dim_customers c
		 on p.campaign_id = c.campaign_id
		  left join fact_loanss l
		   on c.customer_id = l.customer_id
			  group by 1 ;




    SELECT
  p.campaign_name,
COUNT(DISTINCT c.customer_id) AS customers,
COUNT(DISTINCT l.loan_id) AS loans,
sum(l.loan_amount) as total_amount,
round(sum(l.loan_amount * l.interest_rate/100),2) as interest_revenue,
round(count(*)  / COUNT(DISTINCT c.customer_id),2) as loan_per_customer,
round(avg(loan_amount),2) as avg_loan,
  round(avg(days_overdue),2) as days_overdue,
  SUM(CASE
            WHEN loan_status = 'Defaulted'
            THEN 1
            ELSE 0
        END) AS Defaulted_loans,
ROUND(
        SUM(CASE
                WHEN loan_status = 'Defaulted'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS Defaulted_rate,
SUM(
        CASE
            WHEN s.payment_status='Successful'
            THEN s.payment_amount
            ELSE 0
        END
    ) AS total_repayment,
COUNT(
        DISTINCT CASE
            WHEN l.loan_status='Late'
            THEN l.loan_id
        END
    ) AS late_loans,
ROUND(
        COUNT(
            DISTINCT CASE
                WHEN l.loan_status='Late'
                THEN l.loan_id
            END
        )*100.0
        /
        COUNT(DISTINCT l.loan_id),
        2
    ) AS late_rate
FROM dim_campaigns p
JOIN dim_customers c
ON p.campaign_id=c.campaign_id
LEFT JOIN fact_loanss l
ON c.customer_id=l.customer_id
LEFT JOIN fact_paymentss s
ON l.loan_id=s.loan_id
GROUP BY 1
 having count(l.loan_id) >1
ORDER BY total_repayment DESC;




      

     SELECT
campaign_name,
AVG(interest_rate) AS current_interest_rate,
SUM(repayment_amount) AS current_repayment
FROM fact_loanss l
JOIN dim_customers c
ON l.customer_id = c.customer_id
JOIN dim_campaigns p
ON c.campaign_id = p.campaign_id
GROUP BY campaign_name
ORDER BY campaign_name;





  
  





   SELECT 
	      p.campaign_id,
		     SUM(CASE
            WHEN loan_status = 'Late'
            THEN 1
            ELSE 0
        END) AS Late_loans,
ROUND(SUM(CASE
                WHEN loan_status = 'Late'
                THEN 1
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS Late_rate
	    from dim_campaigns p
		 join dim_customers c
		 on p.campaign_id = c.campaign_id
		  left join fact_loanss l
		   on c.customer_id = l.customer_id
		    where p.campaign_id = 3
			  group by 1 ;


         

    




      select 
	     channel_name,
		     sum(marketing_budget) as marketing_spend
			  from dim_marketing_channels m
			    join dim_campaigns p
				 on m.channel_id = p.channel_id
				      group by 1
					   order by 2 desc;
	       


  


             
       SELECT
    m.channel_name,
    max(p.marketing_budget) AS marketing_spend,
    COUNT(DISTINCT c.customer_id) AS customers_acquired,
    ROUND(
        max(p.marketing_budget) / COUNT(DISTINCT c.customer_id),
        2
    ) AS cost_per_acquisition
FROM dim_marketing_channels m
JOIN dim_campaigns p
    ON m.channel_id = p.channel_id
JOIN dim_customers c
    ON p.campaign_id = c.campaign_id
GROUP BY m.channel_name
ORDER BY cost_per_acquisition DESC;









         SELECT
    m.channel_name,
ROUND(SUM(p.marketing_budget),2) AS marketing_spend,
COUNT (DISTINCT c.customer_id) AS customers_acquired,
ROUND(
        SUM(p.marketing_budget) /
        COUNT(DISTINCT c.customer_id),2
    ) AS cost_per_acquisition,
ROUND(SUM(l.loan_amount),2) AS total_loans,
round(sum(l.loan_amount * l.interest_rate/100),2) as interest_revenue, 
ROUND(SUM(s.payment_amount),2) AS total_repayment,
COUNT(DISTINCT
CASE
        WHEN l.loan_status='Late'
        THEN l.loan_id
    END) AS late_loans,
COUNT(DISTINCT CASE
        WHEN l.loan_status='Defaulted'
        THEN l.loan_id
    END) AS defaulted_loans,
  COUNT(DISTINCT CASE
            WHEN l.loan_status='Late'
            THEN l.loan_id
        END)
        /
        COUNT(DISTINCT l.loan_id),2
    ) AS late_rate,
ROUND(
       
        COUNT(DISTINCT CASE
            WHEN l.loan_status='Defaulted'
            THEN l.loan_id
        END)
        /
        COUNT(DISTINCT l.loan_id),2
    ) AS default_rate,
ROUND(
      (sum(l.loan_amount * l.interest_rate/100),2),
        SUM(p.marketing_budget),2
    ) AS net_interest_profit
	FROM dim_marketing_channels m
JOIN dim_campaigns p
    ON m.channel_id = p.channel_id
JOIN dim_customers c
    ON p.campaign_id = c.campaign_id
JOIN fact_loanss l
    ON c.customer_id = l.customer_id
LEFT JOIN fact_payments s
    ON l.loan_id = s.loan_id
   AND s.payment_status='Successful'
GROUP BY m.channel_name
ORDER BY net_interest_profit DESC;





	  SELECT
    m.channel_name,
ROUND(max(p.marketing_budget),2) AS marketing_spend,
COUNT(DISTINCT c.customer_id) AS customers_acquired,
ROUND(
        max(p.marketing_budget) /
        COUNT(DISTINCT c.customer_id),
    2) AS cost_per_acquisition,
ROUND(SUM(l.loan_amount),2) AS total_loans,
ROUND(
        SUM(l.loan_amount * l.interest_rate / 100),
    2) AS estimated_interest_revenue,
ROUND(
        SUM(l.loan_amount * l.interest_rate / 100)
        - SUM(p.marketing_budget),
    2) AS net_marketing_return
FROM dim_marketing_channels m
JOIN dim_campaigns p
    ON m.channel_id = p.channel_id
JOIN dim_customers c
    ON p.campaign_id = c.campaign_id
JOIN fact_loanss l
    ON c.customer_id = l.customer_id
GROUP BY m.channel_name
ORDER BY net_marketing_return DESC;




     

SELECT
    m.channel_name,
   SUM(DISTINCT p.marketing_budget) AS marketing_spend,
  COUNT(DISTINCT c.customer_id) AS customers_acquired,
  ROUND(
        SUM(DISTINCT p.marketing_budget)
        / COUNT(DISTINCT c.customer_id),2
    ) AS cost_per_acquisition,
   COUNT(DISTINCT l.loan_id) AS total_loans,
  ROUND(
        SUM(l.loan_amount),2
    ) AS total_loan_amount,
  ROUND(
        SUM(l.loan_amount * l.interest_rate / 100),2
    ) AS estimated_interest_revenue,
  ROUND(
        SUM(s.payment_amount),2
    ) AS total_repayment,
 count(distinct CASE
            WHEN loan_status = 'Late'
            THEN l.loan_id
            ELSE 0
        END) AS late_loans,
ROUND(
        count(distinct CASE
                WHEN loan_status = 'Late'
                THEN l.loan_id
                ELSE 0
            END) * 100.0
        / COUNT(*),2
    ) AS late_rate,
	round(avg(days_overdue),2) as avg_due,
 COUNT( distinct 
        CASE
            WHEN l.loan_status='Defaulted' THEN l.loan_id
        END
    ) AS defaulted_loans,
ROUND(
        COUNT( distinct 
        CASE
            WHEN l.loan_status='Defaulted' THEN l.loan_id
        END
        )*100.0/
        COUNT(l.loan_id),2
    ) AS default_rate,
ROUND(
        SUM(s.payment_amount) /
        NULLIF(SUM(DISTINCT p.marketing_budget),0),2
    ) AS repayment_roi,
 ROUND(
        SUM(l.loan_amount*l.interest_rate/100) /
        NULLIF(SUM(DISTINCT p.marketing_budget),0),2
    ) AS interest_roi,
	CASE
    WHEN
        ROUND(
            SUM(s.payment_amount) /
            NULLIF(SUM(DISTINCT p.marketing_budget),0),2
        ) >= 25
    AND
     ROUND(
            COUNT(DISTINCT CASE
                WHEN l.loan_status = 'Late'
                THEN l.loan_id
            END) * 100.0 /
            COUNT(DISTINCT l.loan_id),2
        ) < 15
   THEN 'Increase Budget'
   WHEN
        ROUND(
            COUNT(DISTINCT CASE
                WHEN l.loan_status = 'Late'
                THEN l.loan_id
            END) * 100.0 /
            COUNT(DISTINCT l.loan_id),2
        ) > 30
    THEN 'Reduce Budget'
   ELSE 'Monitor'
END AS recommendation
FROM dim_marketing_channels m
JOIN dim_campaigns p
ON m.channel_id = p.channel_id
JOIN dim_customers c
ON p.campaign_id = c.campaign_id
LEFT JOIN fact_loanss l
ON c.customer_id = l.customer_id
LEFT JOIN fact_paymentss s
ON l.loan_id = s.loan_id
AND s.payment_status = 'Successful'
GROUP BY m.channel_name
ORDER BY repayment_roi DESC;


