-- 1. Customers
CREATE TABLE IF NOT EXISTS Customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    dob DATE,
    gender CHAR(1),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) UNIQUE,
    address TEXT,
    city VARCHAR(50),
    state VARCHAR(50),
    join_date DATE DEFAULT CURRENT_DATE
);

-- 2. Branches
CREATE TABLE IF NOT EXISTS Branches (
    branch_id INT PRIMARY KEY,
    branch_name VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(50),
    manager_name VARCHAR(100)
);

-- 3. Employees
CREATE TABLE IF NOT EXISTS Employees (
    employee_id INT PRIMARY KEY,
    branch_id INT REFERENCES Branches(branch_id) ON DELETE CASCADE,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    role VARCHAR(50),
    hire_date DATE,
    salary DECIMAL(12,2)
);

-- 4. Accounts
CREATE TABLE IF NOT EXISTS Accounts (
    account_id INT PRIMARY KEY,
    customer_id INT REFERENCES Customers(customer_id) ON DELETE CASCADE,
    branch_id INT REFERENCES Branches(branch_id) ON DELETE CASCADE,
    account_type VARCHAR(20) CHECK (account_type IN ('Savings', 'Current', 'Loan', 'Credit')),
    open_date DATE DEFAULT CURRENT_DATE,
    balance DECIMAL(15,2) DEFAULT 0.0,
    status VARCHAR(20) CHECK (status IN ('Active', 'Closed', 'Frozen'))
);

-- 5. Transactions
CREATE TABLE IF NOT EXISTS Transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT REFERENCES Accounts(account_id) ON DELETE CASCADE,
    branch_id INT REFERENCES Branches(branch_id) ON DELETE CASCADE,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    transaction_type VARCHAR(30) CHECK (transaction_type IN ('Deposit', 'Withdrawal', 'Transfer', 'Loan Payment', 'Bill Payment')),
    transaction_mode VARCHAR(20) CHECK (transaction_mode IN ('Cash', 'Cheque', 'Online', 'ATM', 'Card')),
    amount DECIMAL(15,2),
    description TEXT,
    is_fraudulent BOOLEAN DEFAULT FALSE
);

-- 6. Cards
CREATE TABLE IF NOT EXISTS Cards (
    card_id INT PRIMARY KEY,
    account_id INT REFERENCES Accounts(account_id) ON DELETE CASCADE,
    card_type VARCHAR(20) CHECK (card_type IN ('Debit', 'Credit')),
    card_number VARCHAR(20) UNIQUE NOT NULL,
    expiry_date DATE,
    credit_limit DECIMAL(12,2)
);

-- 7. ATMs
CREATE TABLE IF NOT EXISTS ATMs (
    atm_id INT PRIMARY KEY,
    branch_id INT REFERENCES Branches(branch_id) ON DELETE CASCADE,
    location VARCHAR(100),
    status VARCHAR(20) CHECK (status IN ('Active', 'Inactive'))
);

-- 8. ATM_Transactions
CREATE TABLE IF NOT EXISTS ATM_Transactions (
    atm_transaction_id INT PRIMARY KEY,
    atm_id INT REFERENCES ATMs(atm_id) ON DELETE CASCADE,
    account_id INT REFERENCES Accounts(account_id) ON DELETE CASCADE,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    transaction_type VARCHAR(20) CHECK (transaction_type IN ('Withdrawal', 'Deposit', 'Balance Inquiry')),
    amount DECIMAL(15,2),
    is_fraudulent BOOLEAN DEFAULT FALSE
);
