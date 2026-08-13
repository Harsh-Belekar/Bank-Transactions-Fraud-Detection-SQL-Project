--🔹 Customer Insights

--1.Find the top 10 customers with the highest total account balance across all accounts.
SELECT c.customer_id,c.first_name,c.last_name,
	SUM(a.balance) AS total_balance
FROM customers c
JOIN accounts a ON a.customer_id=c.customer_id
GROUP BY c.customer_id
ORDER BY total_balance DESC
LIMIT 10;

--2.Identify customers who have more than 3 accounts in the bank.
SELECT a.customer_id,COUNT(a.customer_id) AS account_count
FROM accounts a 
GROUP BY a.customer_id
HAVING COUNT(a.customer_id)>3
ORDER BY account_count DESC; 

--3.Find customers who opened an account in the last 6 months.
SELECT DISTINCT c.customer_id, c.first_name, c.last_name
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.open_date >= CURRENT_DATE - INTERVAL '6 months';

--4.Segment customers by average balance range (e.g., <10k, 10k–50k, >50k).
SELECT c.customer_id,c.first_name,c.last_name,
	SUM(a.balance) AS total_balance,
	CASE
		WHEN SUM(a.balance) > 50000 THEN 'HIGH'
		WHEN SUM(a.balance) BETWEEN 10000 AND 50000 THEN 'MEDIUM'
		ELSE 'LOW'
	END AS balance_segment
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id;

--5.Identify dormant customers (no transactions in the last 1 year).
SELECT DISTINCT c.customer_id, c.first_name, c.last_name,t.transaction_date
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
WHERE (t.transaction_date IS NULL OR t.transaction_date < CURRENT_DATE - INTERVAL '1 year');


--🔹 Transaction Analytics

--6.Find the most common transaction type per branch.
WITH ranked AS(
	SELECT branch_id,transaction_type,
		COUNT(transaction_type) AS txn_count,
		 RANK() OVER (PARTITION BY branch_id 
		 	ORDER BY COUNT(transaction_type) DESC) AS rnk
	FROM transactions 
	GROUP BY branch_id,transaction_type
)
SELECT branch_id,transaction_type,txn_count 
FROM ranked
WHERE rnk = 1;

--7.Calculate the monthly transaction volume (number & total value) for the last 2 years.
SELECT DATE_TRUNC('month', transaction_date) AS month,
	COUNT(*) AS txn_count,
   	SUM(amount) AS total_amount
FROM transactions
WHERE transaction_date >= CURRENT_DATE - INTERVAL '2 year'
GROUP BY month
ORDER BY month;

--8.Find accounts with suspicious activity (e.g., >10 transactions in one day).
SELECT account_id, transaction_date::date, COUNT(*) AS txn_count
FROM transactions
GROUP BY account_id, transaction_date::date
HAVING COUNT(*) > 10;

--9.Detect customers who withdraw more than they deposit in the last year.
SELECT c.customer_id, c.first_name, c.last_name,
       SUM(CASE WHEN t.transaction_type='Deposit' THEN t.amount ELSE 0 END) AS total_deposit,
       SUM(CASE WHEN t.transaction_type='Withdrawal' THEN t.amount ELSE 0 END) AS total_withdrawal
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '1 year'
GROUP BY c.customer_id
HAVING SUM(CASE WHEN t.transaction_type='Withdrawal' THEN t.amount ELSE 0 END) >
       SUM(CASE WHEN t.transaction_type='Deposit' THEN t.amount ELSE 0 END);

--10.Find the largest single transaction per account.
SELECT account_id, MAX(amount) AS largest_txn
FROM transactions
GROUP BY account_id
ORDER BY account_id ;


--🔹 Fraud Detection & Risk

--11.Identify fraudulent transactions and their percentage per branch.
SELECT branch_id,
	COUNT(*) FILTER (WHERE is_fraudulent = TRUE) AS fraud_count,
	ROUND(
		(COUNT(*) FILTER (WHERE is_fraudulent = TRUE)::decimal / COUNT(*) * 100),2
    ) AS fraud_percentage
FROM transactions
GROUP BY branch_id
ORDER BY fraud_percentage DESC;

--12.Find customers with repeated fraudulent transactions (more than 2 flagged).
SELECT c.customer_id, c.first_name, c.last_name, 
	COUNT(*) AS fraud_count
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.is_fraudulent=TRUE
GROUP BY c.customer_id
HAVING COUNT(*) > 2;

--13.Find ATMs with the highest fraud rate.
SELECT at.atm_id,
	ROUND(
		COUNT(*) FILTER (WHERE t.is_fraudulent=TRUE)::decimal 
		/ COUNT(*) * 100,2
		)  AS fraud_rate
FROM atm_transactions at
JOIN accounts a ON at.account_id = a.account_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY at.atm_id
ORDER BY fraud_rate DESC;

--14.Detect suspicious transfers (same amount transferred multiple times in a short window).
SELECT account_id, amount, COUNT(*) AS repeats
FROM transactions
WHERE transaction_type='Transfer'
GROUP BY account_id, amount, DATE_TRUNC('hour', transaction_date)
HAVING COUNT(*) > 3;

--15.Find high-risk customers (fraud + unusual activity patterns).
SELECT c.customer_id, c.first_name, c.last_name,
   	COUNT(*) FILTER (WHERE t.is_fraudulent=TRUE) AS fraud_txns,
   	COUNT(*) FILTER (WHERE t.transaction_type='Transfer' AND amount > 10000) AS high_value_txns
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id
HAVING COUNT(*) FILTER (WHERE t.is_fraudulent=TRUE) > 1
   OR COUNT(*) FILTER (WHERE t.transaction_type='Transfer' AND amount > 10000) > 2;


--🔹 ATM Usage

--16.Find the top 5 busiest ATMs (by number of transactions).
SELECT atm_id, COUNT(*) AS txn_count
FROM atm_transactions
GROUP BY atm_id
ORDER BY txn_count DESC
LIMIT 10;

--17.Calculate the average withdrawal amount per ATM.
SELECT atm_id, ROUND(AVG(amount),2) AS avg_withdrawal
FROM atm_transactions
WHERE transaction_type='Withdrawal'
GROUP BY atm_id
ORDER BY atm_id ;

--18.Identify ATMs with low usage (<10 transactions per week).
SELECT atm_id, 
	COUNT(*) / COUNT(DISTINCT DATE_TRUNC('week', transaction_date))
		AS avg_weekly_txns
FROM atm_transactions
GROUP BY atm_id
HAVING COUNT(*) / COUNT(DISTINCT DATE_TRUNC('week', transaction_date)) < 10;

--19.Find peak hours of ATM usage (hourly distribution).
SELECT EXTRACT(HOUR FROM transaction_date) AS hour, 
	COUNT(*) AS txn_count
FROM atm_transactions
GROUP BY hour
ORDER BY txn_count DESC;

--20.Compare ATM vs. Online vs. Cash transactions percentage.
SELECT transaction_mode, COUNT(*) AS txn_count,
	ROUND(
		COUNT(*)::decimal / (SELECT COUNT(*) FROM Transactions) * 100,2
    ) AS percentage
FROM transactions
GROUP BY transaction_mode
ORDER BY percentage DESC;

--🔹 Branch & Employee Performance

--21.Rank branches by total deposits and total withdrawals.
SELECT branch_id,
   	SUM(CASE WHEN transaction_type='Deposit' THEN amount ELSE 0 END) AS total_deposits,
   	SUM(CASE WHEN transaction_type='Withdrawal' THEN amount ELSE 0 END) AS total_withdrawals
FROM transactions
GROUP BY branch_id
ORDER BY total_deposits DESC; --total_withdrawals

--22.Find the branch with the highest number of active accounts.
SELECT branch_id, COUNT(*) AS active_accounts
FROM accounts
WHERE status='Active'
GROUP BY branch_id
ORDER BY active_accounts DESC;

--23.Identify employees who manage customers with the highest total balances.
SELECT e.employee_id, e.first_name, e.last_name,
       SUM(a.balance) AS total_balance
FROM employees e
JOIN accounts a ON a.branch_id = e.branch_id
GROUP BY e.employee_id
ORDER BY total_balance DESC;

--24.Compare average transaction amount across branches.
SELECT branch_id, 
	ROUND(AVG(amount),2) AS avg_txn_amount
FROM transactions
GROUP BY branch_id
ORDER BY avg_txn_amount DESC;

/*25.Find the top-performing branch (highest revenue from transaction fees, 
e.g., assume 0.2% fee per transaction).*/
SELECT branch_id, 
	ROUND(SUM(amount * 0.002),2) AS revenue
FROM transactions
GROUP BY branch_id
ORDER BY revenue DESC
LIMIT 5;
