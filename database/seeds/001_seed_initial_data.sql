-- Seed: 001_seed_initial_data.sql
-- Description: Initial seed data for roles, permissions, currencies, cryptocurrencies, and feature flags

-- ============================================================================
-- ROLES
-- ============================================================================

INSERT INTO roles (name, code, description, is_system_role) VALUES
('Business Admin', 'business_admin', 'Full administrative access for the business', true),
('Finance Manager', 'finance_manager', 'Manage financial operations and view all transactions', true),
('Approver', 'approver', 'Approve transactions and transfers', true),
('Accountant', 'accountant', 'View transactions and generate financial reports', true),
('Operator', 'operator', 'Initiate transactions and transfers', true),
('Viewer', 'viewer', 'Read-only access to business information', true);

-- ============================================================================
-- PERMISSIONS
-- ============================================================================

INSERT INTO permissions (name, code, resource, action, description) VALUES
-- Business permissions
('View Business', 'view_business', 'business', 'read', 'View business information'),
('Update Business', 'update_business', 'business', 'update', 'Update business information'),

-- User management permissions
('View Users', 'view_users', 'user', 'read', 'View business users'),
('Create Users', 'create_users', 'user', 'create', 'Create new business users'),
('Update Users', 'update_users', 'user', 'update', 'Update user information'),
('Delete Users', 'delete_users', 'user', 'delete', 'Delete business users'),
('Assign Roles', 'assign_roles', 'user', 'assign', 'Assign roles to users'),

-- Wallet permissions
('View Wallets', 'view_wallets', 'wallet', 'read', 'View wallet balances'),
('Create Wallets', 'create_wallets', 'wallet', 'create', 'Create new wallets'),

-- Transaction permissions
('View Transactions', 'view_transactions', 'transaction', 'read', 'View transaction history'),
('Create Transactions', 'create_transactions', 'transaction', 'create', 'Initiate transactions'),
('Approve Transactions', 'approve_transactions', 'transaction', 'approve', 'Approve pending transactions'),
('Cancel Transactions', 'cancel_transactions', 'transaction', 'cancel', 'Cancel transactions'),

-- Transfer permissions
('Initiate Transfers', 'initiate_transfers', 'transfer', 'create', 'Initiate fund transfers'),
('Approve Transfers', 'approve_transfers', 'transfer', 'approve', 'Approve pending transfers'),

-- Exchange permissions
('Initiate Exchanges', 'initiate_exchanges', 'exchange', 'create', 'Initiate currency exchanges'),
('Approve Exchanges', 'approve_exchanges', 'exchange', 'approve', 'Approve pending exchanges'),

-- Report permissions
('View Reports', 'view_reports', 'report', 'read', 'View financial reports'),
('Export Reports', 'export_reports', 'report', 'export', 'Export financial reports');

-- ============================================================================
-- ROLE PERMISSIONS MAPPING
-- ============================================================================

-- Business Admin (full access)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.code = 'business_admin';

-- Finance Manager
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.code = 'finance_manager'
AND p.code IN (
    'view_business', 'view_users', 'view_wallets', 
    'view_transactions', 'create_transactions', 'approve_transactions',
    'initiate_transfers', 'approve_transfers', 'initiate_exchanges', 'approve_exchanges',
    'view_reports', 'export_reports'
);

-- Approver
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.code = 'approver'
AND p.code IN (
    'view_business', 'view_wallets', 'view_transactions',
    'approve_transactions', 'approve_transfers', 'approve_exchanges',
    'view_reports'
);

-- Accountant
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.code = 'accountant'
AND p.code IN (
    'view_business', 'view_users', 'view_wallets', 'view_transactions',
    'view_reports', 'export_reports'
);

-- Operator
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.code = 'operator'
AND p.code IN (
    'view_business', 'view_wallets', 'view_transactions',
    'create_transactions', 'initiate_transfers', 'initiate_exchanges',
    'view_reports'
);

-- Viewer
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r, permissions p
WHERE r.code = 'viewer'
AND p.code IN (
    'view_business', 'view_users', 'view_wallets', 'view_transactions', 'view_reports'
);

-- ============================================================================
-- FIAT CURRENCIES
-- ============================================================================

INSERT INTO currencies (code, name, symbol, numeric_code, decimal_places, is_enabled, is_base_currency) VALUES
('USD', 'US Dollar', '$', '840', 2, true, true),
('EUR', 'Euro', '€', '978', 2, true, false),
('GBP', 'British Pound', '£', '826', 2, true, false),
('JPY', 'Japanese Yen', '¥', '392', 0, true, false),
('CHF', 'Swiss Franc', 'CHF', '756', 2, true, false),
('CAD', 'Canadian Dollar', 'CA$', '124', 2, true, false),
('AUD', 'Australian Dollar', 'A$', '036', 2, true, false),
('NZD', 'New Zealand Dollar', 'NZ$', '554', 2, true, false),
('SGD', 'Singapore Dollar', 'S$', '702', 2, true, false),
('HKD', 'Hong Kong Dollar', 'HK$', '344', 2, true, false),
('NOK', 'Norwegian Krone', 'kr', '578', 2, true, false),
('SEK', 'Swedish Krona', 'kr', '752', 2, true, false),
('DKK', 'Danish Krone', 'kr', '208', 2, true, false),
('PLN', 'Polish Zloty', 'zł', '985', 2, true, false),
('INR', 'Indian Rupee', '₹', '356', 2, true, false),
('CNY', 'Chinese Yuan', '¥', '156', 2, true, false),
('ZAR', 'South African Rand', 'R', '710', 2, true, false),
('BRL', 'Brazilian Real', 'R$', '986', 2, true, false),
('MXN', 'Mexican Peso', 'MX$', '484', 2, true, false),
('AED', 'UAE Dirham', 'د.إ', '784', 2, true, false);

-- ============================================================================
-- CRYPTOCURRENCIES
-- ============================================================================

INSERT INTO cryptocurrencies (code, name, symbol, currency_class, blockchain, decimal_places, is_enabled) VALUES
-- Major Cryptocurrencies
('BTC', 'Bitcoin', 'BTC', 'cryptocurrency', 'bitcoin', 8, true),
('ETH', 'Ethereum', 'ETH', 'cryptocurrency', 'ethereum', 18, true),
('BNB', 'Binance Coin', 'BNB', 'cryptocurrency', 'binance_smart_chain', 18, true),
('SOL', 'Solana', 'SOL', 'cryptocurrency', 'solana', 9, true),
('ADA', 'Cardano', 'ADA', 'cryptocurrency', 'cardano', 6, true),
('XRP', 'Ripple', 'XRP', 'cryptocurrency', 'ripple', 6, true),
('DOT', 'Polkadot', 'DOT', 'cryptocurrency', 'polkadot', 10, true),
('AVAX', 'Avalanche', 'AVAX', 'cryptocurrency', 'avalanche', 18, true),
('MATIC', 'Polygon', 'MATIC', 'cryptocurrency', 'polygon', 18, true),

-- Stablecoins
('USDT', 'Tether', 'USDT', 'stablecoin', 'ethereum', 6, true),
('USDC', 'USD Coin', 'USDC', 'stablecoin', 'ethereum', 6, true),
('BUSD', 'Binance USD', 'BUSD', 'stablecoin', 'binance_smart_chain', 18, true),
('DAI', 'Dai', 'DAI', 'stablecoin', 'ethereum', 18, true),

-- DeFi Tokens
('UNI', 'Uniswap', 'UNI', 'token', 'ethereum', 18, true),
('LINK', 'Chainlink', 'LINK', 'token', 'ethereum', 18, true),
('AAVE', 'Aave', 'AAVE', 'token', 'ethereum', 18, true);

-- ============================================================================
-- FEATURE FLAGS
-- ============================================================================

INSERT INTO feature_flags (name, code, description, category, status, is_global) VALUES
-- Currency Features
('Crypto Trading', 'crypto_enabled', 'Enable cryptocurrency trading and wallets', 'currency', 'enabled', true),
('Fiat Currencies', 'fiat_enabled', 'Enable fiat currency wallets and transactions', 'currency', 'enabled', true),
('Stablecoins', 'stablecoins_enabled', 'Enable stablecoin trading', 'currency', 'enabled', true),

-- Transaction Features
('Deposits', 'deposits_enabled', 'Enable deposit functionality', 'transaction', 'enabled', true),
('Withdrawals', 'withdrawals_enabled', 'Enable withdrawal functionality', 'transaction', 'enabled', true),
('Exchanges', 'exchanges_enabled', 'Enable currency/crypto exchange functionality', 'transaction', 'enabled', true),
('Transfers', 'transfers_enabled', 'Enable transfer functionality', 'transaction', 'enabled', true),
('Internal Transfers', 'internal_transfers_enabled', 'Enable transfers between platform businesses', 'transaction', 'enabled', true),

-- Security Features
('Two Factor Auth', 'two_factor_auth', 'Require two-factor authentication', 'security', 'enabled', true),
('Transaction Approval', 'transaction_approval_required', 'Require approval for transactions', 'security', 'enabled', false),
('IP Whitelisting', 'ip_whitelisting', 'Enable IP address whitelisting', 'security', 'disabled', false),
('Multi-Level Approvals', 'multi_level_approvals', 'Enable multi-level approval workflow', 'security', 'disabled', false),

-- Reporting Features
('Financial Reports', 'financial_reports', 'Enable financial reporting', 'reporting', 'enabled', true),
('Analytics Dashboard', 'analytics_dashboard', 'Enable analytics dashboard', 'reporting', 'enabled', true),
('Export Data', 'export_data', 'Enable data export functionality', 'reporting', 'enabled', true),

-- Content Features
('Financial News', 'financial_news', 'Display financial news', 'content', 'enabled', true),
('Market Analysis', 'market_analysis', 'Display market analyses', 'content', 'enabled', true),

-- API Features
('REST API', 'rest_api', 'Enable REST API access', 'api', 'enabled', true),
('Webhooks', 'webhooks', 'Enable webhook notifications', 'api', 'enabled', true);

-- ============================================================================
-- PLATFORM SETTINGS
-- ============================================================================

INSERT INTO platform_settings (key, value, data_type, category, description, is_public) VALUES
-- Transaction Limits
('max_transaction_amount', '1000000', 'number', 'transaction_limits', 'Maximum transaction amount in USD', false),
('min_transaction_amount', '1', 'number', 'transaction_limits', 'Minimum transaction amount in USD', false),
('daily_withdrawal_limit', '100000', 'number', 'transaction_limits', 'Daily withdrawal limit per business in USD', false),
('max_approval_time_hours', '24', 'number', 'transaction_limits', 'Maximum time for transaction approval in hours', false),

-- Fees
('platform_fee_percentage', '0.5', 'number', 'fees', 'Platform fee percentage', false),
('withdrawal_fee_fixed', '5', 'number', 'fees', 'Fixed withdrawal fee in USD', false),
('crypto_withdrawal_fee_percentage', '0.1', 'number', 'fees', 'Cryptocurrency withdrawal fee percentage', false),

-- Security
('session_timeout_minutes', '30', 'number', 'security', 'Session timeout in minutes', false),
('max_login_attempts', '5', 'number', 'security', 'Maximum failed login attempts before lockout', false),
('lockout_duration_minutes', '30', 'number', 'security', 'Account lockout duration after max failed attempts', false),
('password_min_length', '12', 'number', 'security', 'Minimum password length', false),

-- KYB
('kyb_verification_required', 'true', 'boolean', 'kyb', 'KYB verification required for all businesses', false),
('kyb_refresh_interval_days', '365', 'number', 'kyb', 'KYB verification refresh interval in days', false),

-- General
('platform_name', '"Vaxen Finance"', 'string', 'general', 'Platform display name', true),
('support_email', '"support@vaxen.finance"', 'string', 'general', 'Support email address', true),
('base_currency', '"USD"', 'string', 'general', 'Platform base currency', true);

-- ============================================================================
-- PLACEHOLDER DATA PROVIDERS (for development/testing)
-- ============================================================================

-- KYB Providers
INSERT INTO kyb_providers (name, code, status, description, api_endpoint) VALUES
('Mock KYB Service', 'mock_kyb', 'active', 'Mock KYB provider for development', 'https://mock-kyb.example.com/api');

-- Rate Providers
INSERT INTO rate_providers (name, code, provider_type, status, description, api_endpoint, supports_fiat, supports_crypto) VALUES
('Mock Exchange Rates', 'mock_rates', 'exchange_rate', 'active', 'Mock exchange rate provider for development', 'https://mock-rates.example.com/api', true, false),
('Mock Crypto Prices', 'mock_crypto_rates', 'crypto_exchange', 'active', 'Mock crypto price provider for development', 'https://mock-crypto.example.com/api', false, true);

-- Payment Providers
INSERT INTO payment_providers (name, code, status, description, api_endpoint, supported_currencies) VALUES
('Mock Payment Gateway', 'mock_payment', 'active', 'Mock payment provider for development', 'https://mock-payment.example.com/api', ARRAY['USD', 'EUR', 'GBP']);

-- Crypto Providers
INSERT INTO crypto_providers (name, code, status, description, api_endpoint, supported_cryptocurrencies) VALUES
('Mock Crypto Exchange', 'mock_crypto', 'active', 'Mock crypto exchange provider for development', 'https://mock-crypto-exchange.example.com/api', ARRAY['BTC', 'ETH', 'USDT', 'USDC']);

-- Data Providers
INSERT INTO data_providers (name, code, provider_type, status, description, api_endpoint, supports_news, supports_analysis) VALUES
('Mock News Service', 'mock_news', 'news', 'active', 'Mock news provider for development', 'https://mock-news.example.com/api', true, false),
('Mock Analytics', 'mock_analytics', 'analytics', 'active', 'Mock analytics provider for development', 'https://mock-analytics.example.com/api', false, true);
