# 🏦 Bank Transactions SQL Analysis  

A **real-world inspired SQL case study** showcasing my ability to **analyze financial data, detect fraud, and generate business insights** — directly relevant to **Data Analyst roles**.  

🔹 Designed & implemented a **banking database (8 tables, 80K+ records)**  
🔹 Solved **25+ advanced SQL problems** (ETL, reporting, fraud detection, optimization)  
🔹 Delivered **business insights** on customer segmentation, fraud %, branch performance, and channel usage  

![SQL](https://img.shields.io/badge/Language-SQL-blue) ![Database](https://img.shields.io/badge/Database-PostgreSQL-green) ![Focus](https://img.shields.io/badge/Focus-Data_Analysis-orange) ![Feature](https://img.shields.io/badge/Feature-Fraud_Detection-red) ![ETL](https://img.shields.io/badge/Process-ETL-yellow) ![Queries](https://img.shields.io/badge/Queries-Advanced_SQL-purple) ![Tool](https://img.shields.io/badge/Tool-dbdiagram.io-lightgrey)

---

## 🎯 Project Objectives
 - Design a **normalized relational database** simulating a bank’s core operations.
 - Import and clean large datasets (80K+ rows) into PostgreSQL. 
 - Solve **25+ advanced SQL problems** covering: 
 - Customer segmentation & high-value client analysis 
 - Transaction trend reporting (volume, value, growth) 
 - Fraud detection & anomaly tracking 
 - Branch & employee performance evaluation 
 - ATM vs. Online vs. Cash channel usage 
 - Apply **advanced SQL concepts**: joins, window functions, CTEs, indexing, optimization.

---

## 🏗️ Database Design
- **Core Tables**: Customers, Accounts, Transactions, Cards, Employees, Branches, ATMs, ATM_Transactions  
- **ERD:**  
![Database Schema](images/ER_Diagram.png)

---

## 📂 Project Structure
```
├── README.md                      → Project documentation
│
├── Data/ 
│    └── Bank_data.zip             → Contains 8 CSV datasets (80K+ records)
│
├── Docs/ 
│    └── problems.txt              → List of analysis questions
│
├── SQL/
│    ├── Create_table_query.sql    → SQL schema for creating tables  
│    └── solutions.sql             → All SQL analysis queries
│
└── images/
    ├── ER_Diagram.png             → Schema diagram
    └── Output.png                 → Query Output example
```

---

## 📊 Example Business Problems Solved
Some of the **25 SQL challenges** I solved:  

1. **Top 10 customers by balance** → Identify high-value clients.  
2. **Monthly transaction volume & value** → Track business growth trends.  
3. **Fraud detection per branch** → Branch-wise anomaly detection.  
4. **Channel usage breakdown (ATM vs Online vs Cash)** → Customer preference analysis.  
5. **Employee performance via managed accounts** → Data-driven HR insights.  

👉 Full problems list → `problems.txt`  
👉 SQL solutions + explanations → `solutions.txt` 

---

## 📝 Query Showcase (Example)

**Problem:** Detect customers who withdraw more than they deposit in the last year. 

```sql
SELECT c.customer_id, c.first_name, c.last_name,
    SUM(CASE WHEN t.transaction_type='Deposit' THEN t.amount ELSE 0 END) AS total_deposit,
    SUM(CASE WHEN t.transaction_type='Withdrawal' THEN t.amount ELSE 0 END) AS total_withdrawal
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN transactions t ON t.account_id = a.account_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '1 year'
GROUP BY c.customer_id
HAVING SUM(CASE WHEN t.transaction_type='Withdrawal' THEN t.amount ELSE 0 END) >
       SUM(CASE WHEN t.transaction_type='Deposit' THEN t.amount ELSE 0 END);
```
#### Output :
![Output Screenshot](images/output.png)

---

## ⚙️ How to Run

1. Create a new PostgreSQL database:  
   ```sql
   CREATE DATABASE bank_db;
   ```
2. Run schema file to create tables:
    ```sql
    psql -d bank_db -f create_table_query.sql
    ```
3. Import CSVs from `Bank_data.zip` into respective tables.
4. Run queries from `solutions.txt` to reproduce analysis.

---

## 🛠️ Tools & Technologies
- **SQL (PostgreSQL)** → Core analysis & queries  
- **CSV Data Import** → Simulated real-world datasets  
- **ERD Tools** → Schema design (dbdiagram.io / draw.io)  

---

## 🚀 Key Skills Demonstrated
✔️ **ETL & Data Cleaning** – Imported & cleaned 80K+ records from CSVs
✔️ **Database Design** – Built normalized schema with 8 interrelated tables
✔️ **Advanced SQL Queries** – Joins, aggregations, window functions, CTEs, indexes
✔️ **Fraud & Risk Analysis** – Detected anomalies and calculated fraud % per branch
✔️ **Business Reporting** – Generated trend reports & performance insights

---

## 📊 Project Impact
- Detected fraudulent transactions with clear branch-wise percentages.  
- Identified top customers and profitable branches for better business strategy.  
- Highlighted customer channel preferences (ATM vs Online vs Cash).  
- Built SQL reports that can directly support decision-making for banking operations.  

---

## 📈 Project Relevance for Data Analyst Roles
This project mirrors **real-world financial data analysis tasks** such as:  
- Understanding customer behavior  
- Detecting fraudulent activities  
- Monitoring employee & branch performance  
- Preparing data-driven reports  

It demonstrates my ability to **turn raw banking data into actionable insights** using SQL — a key skill for **Data Analyst and Business Intelligence roles**.  

---

## 🧑‍💻 Author

**👤 Harsh Belekar**  
📍 Data Analyst | Python | SQL | Power BI | Excel | Data Visualization  
📬 [LinkedIn](https://www.linkedin.com/in/harshbelekar) | 🔗[GitHub](https://github.com/Harsh-Belekar)

📧 [harshbelekar74@gmail.com](mailto:harshbelekar74@gmail.com)

---

⭐ *If you found this project helpful, feel free to star the repo and connect with me for collaboration!*
