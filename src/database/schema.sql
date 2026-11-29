
PRAGMA foreign_keys = ON;

-- =====================================
-- DRIPS PAY DATABASE
-- =====================================

-- 1. MERCHANT ACCOUNTS
CREATE TABLE IF NOT EXISTS merchants (
    merchant_id TEXT PRIMARY KEY,
    business_name TEXT NOT NULL,
    owner_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone_number TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    logo_url TEXT,
    account_status TEXT NOT NULL DEFAULT 'pending'
      CHECK(account_status IN ('pending','active','suspended')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. PAYMENT DESTINATIONS
CREATE TABLE IF NOT EXISTS payment_destinations (
    destination_id TEXT PRIMARY KEY,
    merchant_id TEXT NOT NULL,
    payment_method TEXT NOT NULL
      CHECK(payment_method IN ('mpesa','till','paybill','bank')),
    account_name TEXT NOT NULL,
    phone_number TEXT,
    till_number TEXT,
    paybill_number TEXT,
    paybill_account TEXT,
    bank_name TEXT,
    bank_account_encrypted TEXT,
    bank_branch TEXT,
    verification_status TEXT NOT NULL DEFAULT 'unverified'
      CHECK(verification_status IN ('unverified','pending','verified','rejected')),
    is_active INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(merchant_id) REFERENCES merchants(merchant_id)
);

-- 3. CUSTOMER TRANSACTIONS
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id TEXT PRIMARY KEY,
    merchant_id TEXT NOT NULL,
    destination_id TEXT,
    customer_name TEXT,
    customer_phone TEXT,
    amount REAL NOT NULL CHECK(amount > 0),
    currency TEXT NOT NULL DEFAULT 'KES',
    payment_method TEXT NOT NULL,
    provider_reference TEXT UNIQUE,
    internal_reference TEXT NOT NULL UNIQUE,
    payment_status TEXT NOT NULL DEFAULT 'pending'
      CHECK(payment_status IN ('pending','success','failed','cancelled')),
    provider_response TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TEXT,
    FOREIGN KEY(merchant_id) REFERENCES merchants(merchant_id),
    FOREIGN KEY(destination_id) REFERENCES payment_destinations(destination_id)
);

-- 4. SUBSCRIPTION PLANS
CREATE TABLE IF NOT EXISTS subscription_plans (
    plan_id TEXT PRIMARY KEY,
    plan_name TEXT NOT NULL UNIQUE,
    monthly_price REAL NOT NULL,
    yearly_price REAL,
    description TEXT,
    is_active INTEGER NOT NULL DEFAULT 1
);

-- 5. MERCHANT SUBSCRIPTIONS
CREATE TABLE IF NOT EXISTS subscriptions (
    subscription_id TEXT PRIMARY KEY,
    merchant_id TEXT NOT NULL,
    plan_id TEXT NOT NULL,
    subscription_status TEXT NOT NULL DEFAULT 'pending'
      CHECK(subscription_status IN ('pending','active','expired','suspended')),
    start_date TEXT,
    expiry_date TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(merchant_id) REFERENCES merchants(merchant_id),
    FOREIGN KEY(plan_id) REFERENCES subscription_plans(plan_id)
);

-- 6. SUBSCRIPTION PAYMENT RECORDS
CREATE TABLE IF NOT EXISTS subscription_payments (
    payment_id TEXT PRIMARY KEY,
    subscription_id TEXT NOT NULL,
    merchant_id TEXT NOT NULL,
    amount REAL NOT NULL CHECK(amount > 0),
    phone_number TEXT,
    provider_reference TEXT UNIQUE,
    payment_status TEXT NOT NULL DEFAULT 'pending'
      CHECK(payment_status IN ('pending','success','failed')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TEXT,
    FOREIGN KEY(subscription_id) REFERENCES subscriptions(subscription_id),
    FOREIGN KEY(merchant_id) REFERENCES merchants(merchant_id)
);

-- 7. OWNER ADMIN ACCOUNTS
CREATE TABLE IF NOT EXISTS owner_admins (
    admin_id TEXT PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'owner',
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 8. AUDIT LOGS
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id TEXT PRIMARY KEY,
    actor_type TEXT NOT NULL,
    actor_id TEXT,
    action TEXT NOT NULL,
    details TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 9. PERFORMANCE INDEXES
CREATE INDEX IF NOT EXISTS idx_transactions_merchant
ON transactions(merchant_id);

CREATE INDEX IF NOT EXISTS idx_transactions_status
ON transactions(payment_status);

CREATE INDEX IF NOT EXISTS idx_destinations_merchant
ON payment_destinations(merchant_id);

CREATE INDEX IF NOT EXISTS idx_subscriptions_merchant
ON subscriptions(merchant_id);

CREATE INDEX IF NOT EXISTS idx_subscription_payments_merchant
ON subscription_payments(merchant_id);

-- 10. INITIAL SUBSCRIPTION PLANS
INSERT OR IGNORE INTO subscription_plans
(plan_id,plan_name,monthly_price,yearly_price,description)
VALUES
('basic','Basic',500,5000,'Basic merchant payment management'),
('business','Business',1000,10000,'Advanced merchant payment management'),
('premium','Premium',2000,20000,'Premium merchant features');
