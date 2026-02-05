-- Migration: 006_create_provider_tables.sql
-- Description: Create tables for 3rd party payment and crypto provider integration

-- Payment Providers (fiat payment/transfer services)
CREATE TABLE payment_providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'stripe', 'wise', 'paypal', 'revolut'
    provider_type provider_type NOT NULL DEFAULT 'payment',
    status provider_status NOT NULL DEFAULT 'active',
    
    -- Provider configuration
    api_endpoint VARCHAR(255),
    webhook_url VARCHAR(255),
    
    -- Supported features
    supports_deposits BOOLEAN DEFAULT true,
    supports_withdrawals BOOLEAN DEFAULT true,
    supports_exchanges BOOLEAN DEFAULT false,
    
    -- Supported currencies (array of currency codes)
    supported_currencies TEXT[],
    
    -- Fees
    deposit_fee_percentage DECIMAL(5, 4),
    deposit_fee_fixed DECIMAL(10, 2),
    withdrawal_fee_percentage DECIMAL(5, 4),
    withdrawal_fee_fixed DECIMAL(10, 2),
    
    -- Limits
    min_transaction_amount DECIMAL(20, 2),
    max_transaction_amount DECIMAL(20, 2),
    daily_limit DECIMAL(20, 2),
    
    -- Processing times
    avg_deposit_time_minutes INTEGER,
    avg_withdrawal_time_minutes INTEGER,
    
    -- Metadata
    description TEXT,
    documentation_url VARCHAR(255),
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_payment_provider_type CHECK (provider_type = 'payment')
);

-- Crypto Providers (crypto exchange/transfer services)
CREATE TABLE crypto_providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'coinbase', 'binance', 'kraken', 'fireblocks'
    provider_type provider_type NOT NULL DEFAULT 'crypto_exchange',
    status provider_status NOT NULL DEFAULT 'active',
    
    -- Provider configuration
    api_endpoint VARCHAR(255),
    webhook_url VARCHAR(255),
    
    -- Supported features
    supports_trading BOOLEAN DEFAULT true,
    supports_withdrawals BOOLEAN DEFAULT true,
    supports_deposits BOOLEAN DEFAULT true,
    supports_staking BOOLEAN DEFAULT false,
    
    -- Supported cryptocurrencies (array of crypto codes)
    supported_cryptocurrencies TEXT[],
    
    -- Supported networks (array of blockchain networks)
    supported_networks TEXT[], -- e.g., ['ethereum', 'bitcoin', 'bsc', 'polygon']
    
    -- Fees
    trading_fee_percentage DECIMAL(5, 4),
    withdrawal_fee_crypto DECIMAL(30, 18), -- Variable per crypto
    
    -- Limits
    min_withdrawal_amount DECIMAL(30, 18),
    max_withdrawal_amount DECIMAL(30, 18),
    
    -- Security
    supports_whitelisting BOOLEAN DEFAULT true,
    requires_memo BOOLEAN DEFAULT false,
    
    -- Metadata
    description TEXT,
    documentation_url VARCHAR(255),
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_crypto_provider_type CHECK (provider_type = 'crypto_exchange')
);

-- Provider Credentials (encrypted API keys and secrets per environment)
CREATE TABLE provider_credentials (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Provider reference (polymorphic)
    provider_type provider_type NOT NULL,
    provider_code VARCHAR(50) NOT NULL, -- Reference to provider code
    
    -- Environment
    environment environment_type NOT NULL,
    
    -- Credentials (encrypted)
    api_key TEXT NOT NULL, -- Encrypted
    api_secret TEXT, -- Encrypted
    additional_credentials JSONB DEFAULT '{}', -- Encrypted additional keys (e.g., webhook secrets)
    
    -- Encryption info
    encryption_key_id VARCHAR(100) NOT NULL, -- KMS key ID
    encrypted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Status
    is_active BOOLEAN DEFAULT true,
    
    -- Metadata
    created_by UUID REFERENCES users(id),
    notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    rotated_at TIMESTAMP WITH TIME ZONE,
    expires_at TIMESTAMP WITH TIME ZONE,
    
    -- Constraints
    CONSTRAINT unique_provider_environment UNIQUE (provider_code, environment)
);

-- Provider Transactions (link transactions to provider operations)
CREATE TABLE provider_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    
    -- Provider details (polymorphic)
    provider_type provider_type NOT NULL,
    provider_code VARCHAR(50) NOT NULL,
    
    -- External references
    provider_transaction_id VARCHAR(255) NOT NULL,
    provider_reference VARCHAR(255),
    
    -- Request/Response tracking
    request_payload JSONB,
    response_payload JSONB,
    
    -- Status from provider
    provider_status VARCHAR(100),
    provider_status_message TEXT,
    
    -- Fees charged by provider
    provider_fee DECIMAL(30, 18),
    provider_fee_currency VARCHAR(10),
    
    -- Processing details
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    failed_at TIMESTAMP WITH TIME ZONE,
    
    -- Error handling
    error_code VARCHAR(100),
    error_message TEXT,
    retry_count INTEGER DEFAULT 0,
    
    -- Webhook data
    webhook_received_at TIMESTAMP WITH TIME ZONE,
    webhook_payload JSONB,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT valid_provider_transaction_type CHECK (provider_type IN ('payment', 'crypto_exchange'))
);

-- Provider Health Checks (monitor provider availability)
CREATE TABLE provider_health_checks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Provider details
    provider_type provider_type NOT NULL,
    provider_code VARCHAR(50) NOT NULL,
    
    -- Health status
    is_healthy BOOLEAN NOT NULL,
    response_time_ms INTEGER,
    
    -- Error details
    error_message TEXT,
    
    -- Timestamp
    checked_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Index for querying recent health
    CONSTRAINT idx_provider_health_check UNIQUE (provider_code, checked_at)
);

-- Create indexes for provider tables
CREATE INDEX idx_payment_providers_code ON payment_providers(code);
CREATE INDEX idx_payment_providers_status ON payment_providers(status);
CREATE INDEX idx_payment_providers_deleted_at ON payment_providers(deleted_at);

CREATE INDEX idx_crypto_providers_code ON crypto_providers(code);
CREATE INDEX idx_crypto_providers_status ON crypto_providers(status);
CREATE INDEX idx_crypto_providers_deleted_at ON crypto_providers(deleted_at);

CREATE INDEX idx_provider_credentials_provider_code ON provider_credentials(provider_code);
CREATE INDEX idx_provider_credentials_environment ON provider_credentials(environment);
CREATE INDEX idx_provider_credentials_is_active ON provider_credentials(is_active);
CREATE INDEX idx_provider_credentials_expires_at ON provider_credentials(expires_at);

CREATE INDEX idx_provider_transactions_transaction_id ON provider_transactions(transaction_id);
CREATE INDEX idx_provider_transactions_provider_code ON provider_transactions(provider_code);
CREATE INDEX idx_provider_transactions_provider_transaction_id ON provider_transactions(provider_transaction_id);
CREATE INDEX idx_provider_transactions_provider_status ON provider_transactions(provider_status);
CREATE INDEX idx_provider_transactions_submitted_at ON provider_transactions(submitted_at DESC);
CREATE INDEX idx_provider_transactions_completed_at ON provider_transactions(completed_at DESC);

CREATE INDEX idx_provider_health_checks_provider_code ON provider_health_checks(provider_code);
CREATE INDEX idx_provider_health_checks_checked_at ON provider_health_checks(checked_at DESC);
CREATE INDEX idx_provider_health_checks_is_healthy ON provider_health_checks(is_healthy);

-- Apply updated_at triggers
CREATE TRIGGER update_payment_providers_updated_at BEFORE UPDATE ON payment_providers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_crypto_providers_updated_at BEFORE UPDATE ON crypto_providers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_provider_credentials_updated_at BEFORE UPDATE ON provider_credentials
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_provider_transactions_updated_at BEFORE UPDATE ON provider_transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Comments for documentation
COMMENT ON TABLE payment_providers IS 'Fiat payment and transfer service providers (Stripe, Wise, etc.)';
COMMENT ON TABLE crypto_providers IS 'Cryptocurrency exchange and transfer service providers (Coinbase, Binance, etc.)';
COMMENT ON TABLE provider_credentials IS 'Encrypted API credentials for providers per environment';
COMMENT ON TABLE provider_transactions IS 'Links platform transactions to external provider operations';
COMMENT ON TABLE provider_health_checks IS 'Monitors availability and health of external providers';
