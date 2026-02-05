-- Migration: 005_create_transaction_tables.sql
-- Description: Create tables for wallets, transactions, approvals, exchanges, and transfers

-- Wallets (business balances for currencies and crypto)
CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    
    -- Wallet type and currency
    wallet_type wallet_type NOT NULL,
    currency_code VARCHAR(10), -- References either currencies.code or cryptocurrencies.code
    
    -- Balance
    available_balance DECIMAL(30, 18) NOT NULL DEFAULT 0,
    pending_balance DECIMAL(30, 18) NOT NULL DEFAULT 0, -- In-flight transactions
    reserved_balance DECIMAL(30, 18) NOT NULL DEFAULT 0, -- Reserved for specific purposes
    total_balance DECIMAL(30, 18) GENERATED ALWAYS AS (available_balance + pending_balance + reserved_balance) STORED,
    
    -- Wallet details
    wallet_address VARCHAR(255), -- For crypto wallets
    wallet_tag VARCHAR(100), -- Memo/tag for certain cryptos
    is_active BOOLEAN DEFAULT true,
    
    -- Limits
    daily_withdrawal_limit DECIMAL(30, 18),
    daily_withdrawal_used DECIMAL(30, 18) DEFAULT 0,
    limit_reset_at TIMESTAMP WITH TIME ZONE,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    -- Constraints
    CONSTRAINT valid_balances CHECK (
        available_balance >= 0 AND 
        pending_balance >= 0 AND 
        reserved_balance >= 0
    ),
    CONSTRAINT unique_business_wallet UNIQUE (business_id, wallet_type, currency_code)
);

-- Transactions (all financial movements)
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    wallet_id UUID NOT NULL REFERENCES wallets(id),
    
    -- Transaction details
    transaction_type transaction_type NOT NULL,
    status transaction_status NOT NULL DEFAULT 'initiated',
    
    -- Amounts
    amount DECIMAL(30, 18) NOT NULL,
    fee DECIMAL(30, 18) DEFAULT 0,
    net_amount DECIMAL(30, 18) GENERATED ALWAYS AS (amount - fee) STORED,
    
    -- Currency
    currency_code VARCHAR(10) NOT NULL,
    
    -- References
    reference_id VARCHAR(100) UNIQUE, -- Internal reference
    external_reference_id VARCHAR(255), -- Provider's transaction ID
    parent_transaction_id UUID REFERENCES transactions(id), -- For refunds/reversals
    
    -- Parties involved
    initiated_by UUID REFERENCES users(id),
    
    -- Destination (for transfers)
    destination_business_id UUID REFERENCES businesses(id),
    destination_wallet_id UUID REFERENCES wallets(id),
    destination_address VARCHAR(255), -- External address for crypto
    
    -- Exchange details (for exchange transactions)
    from_currency_code VARCHAR(10),
    to_currency_code VARCHAR(10),
    exchange_rate DECIMAL(30, 10),
    
    -- Status tracking
    requires_approval BOOLEAN DEFAULT false,
    approval_count INTEGER DEFAULT 0,
    required_approval_count INTEGER DEFAULT 0,
    
    -- Failure handling
    failure_reason TEXT,
    failure_code VARCHAR(50),
    retry_count INTEGER DEFAULT 0,
    max_retries INTEGER DEFAULT 3,
    
    -- Timing
    scheduled_at TIMESTAMP WITH TIME ZONE,
    approved_at TIMESTAMP WITH TIME ZONE,
    processing_started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    failed_at TIMESTAMP WITH TIME ZONE,
    
    -- Additional information
    description TEXT,
    metadata JSONB DEFAULT '{}',
    notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    -- Constraints
    CONSTRAINT valid_transaction_amount CHECK (amount > 0),
    CONSTRAINT valid_fee CHECK (fee >= 0),
    CONSTRAINT valid_approval_count CHECK (approval_count >= 0 AND approval_count <= required_approval_count)
);

-- Transaction Status History (detailed tracking of status changes)
CREATE TABLE transaction_statuses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    
    -- Status change
    from_status transaction_status,
    to_status transaction_status NOT NULL,
    
    -- Change details
    changed_by UUID REFERENCES users(id),
    reason TEXT,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamp
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Transaction Approvals (multi-level approval workflow)
CREATE TABLE transaction_approvals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    
    -- Approver details
    approver_id UUID NOT NULL REFERENCES users(id),
    approval_level INTEGER NOT NULL DEFAULT 1, -- Support multi-level approvals
    
    -- Approval decision
    status approval_status NOT NULL DEFAULT 'pending',
    decision_notes TEXT,
    
    -- IP and device tracking
    ip_address INET,
    user_agent TEXT,
    
    -- Timestamps
    requested_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    responded_at TIMESTAMP WITH TIME ZONE,
    expires_at TIMESTAMP WITH TIME ZONE,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    CONSTRAINT unique_transaction_approver UNIQUE (transaction_id, approver_id, approval_level)
);

-- Exchanges (currency and crypto exchange operations)
CREATE TABLE exchanges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    
    -- Source
    from_wallet_id UUID NOT NULL REFERENCES wallets(id),
    from_currency_code VARCHAR(10) NOT NULL,
    from_amount DECIMAL(30, 18) NOT NULL,
    
    -- Destination
    to_wallet_id UUID NOT NULL REFERENCES wallets(id),
    to_currency_code VARCHAR(10) NOT NULL,
    to_amount DECIMAL(30, 18) NOT NULL,
    
    -- Exchange details
    exchange_rate DECIMAL(30, 10) NOT NULL,
    rate_provider_id UUID REFERENCES rate_providers(id),
    spread DECIMAL(10, 4), -- Provider markup
    
    -- Provider handling
    provider_exchange_id VARCHAR(255), -- External provider's exchange ID
    
    -- Status
    status transaction_status NOT NULL DEFAULT 'initiated',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    
    -- Constraints
    CONSTRAINT valid_exchange_amounts CHECK (from_amount > 0 AND to_amount > 0),
    CONSTRAINT valid_exchange_rate CHECK (exchange_rate > 0),
    CONSTRAINT different_currencies_exchange CHECK (from_currency_code != to_currency_code)
);

-- Transfers (send operations between businesses or to external addresses)
CREATE TABLE transfers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    
    -- Source
    source_business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    source_wallet_id UUID NOT NULL REFERENCES wallets(id),
    
    -- Destination
    destination_business_id UUID REFERENCES businesses(id), -- NULL for external transfers
    destination_wallet_id UUID REFERENCES wallets(id), -- NULL for external transfers
    destination_address VARCHAR(255), -- For external transfers (crypto address, bank account)
    destination_network VARCHAR(50), -- For crypto (ethereum, bitcoin, etc.)
    
    -- Transfer details
    amount DECIMAL(30, 18) NOT NULL,
    currency_code VARCHAR(10) NOT NULL,
    direction transfer_direction NOT NULL,
    
    -- Fees
    network_fee DECIMAL(30, 18) DEFAULT 0, -- Blockchain/network fee
    platform_fee DECIMAL(30, 18) DEFAULT 0, -- Platform service fee
    
    -- Transfer type
    is_internal BOOLEAN DEFAULT false, -- Within platform
    
    -- Provider handling
    provider_transfer_id VARCHAR(255), -- External provider's transfer ID
    
    -- Status
    status transaction_status NOT NULL DEFAULT 'initiated',
    
    -- Additional info
    description TEXT,
    reference VARCHAR(100),
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    
    -- Constraints
    CONSTRAINT valid_transfer_amount CHECK (amount > 0),
    CONSTRAINT valid_fees CHECK (network_fee >= 0 AND platform_fee >= 0),
    CONSTRAINT valid_destination CHECK (
        (destination_business_id IS NOT NULL AND destination_wallet_id IS NOT NULL AND is_internal = true) OR
        (destination_address IS NOT NULL AND is_internal = false)
    )
);

-- Create indexes for transaction tables
CREATE INDEX idx_wallets_business_id ON wallets(business_id);
CREATE INDEX idx_wallets_wallet_type ON wallets(wallet_type);
CREATE INDEX idx_wallets_currency_code ON wallets(currency_code);
CREATE INDEX idx_wallets_is_active ON wallets(is_active);
CREATE INDEX idx_wallets_deleted_at ON wallets(deleted_at);

CREATE INDEX idx_transactions_business_id ON transactions(business_id);
CREATE INDEX idx_transactions_wallet_id ON transactions(wallet_id);
CREATE INDEX idx_transactions_transaction_type ON transactions(transaction_type);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_reference_id ON transactions(reference_id);
CREATE INDEX idx_transactions_external_reference_id ON transactions(external_reference_id);
CREATE INDEX idx_transactions_initiated_by ON transactions(initiated_by);
CREATE INDEX idx_transactions_destination_business_id ON transactions(destination_business_id);
CREATE INDEX idx_transactions_created_at ON transactions(created_at DESC);
CREATE INDEX idx_transactions_completed_at ON transactions(completed_at DESC);
CREATE INDEX idx_transactions_deleted_at ON transactions(deleted_at);
CREATE INDEX idx_transactions_pending_approval ON transactions(status, requires_approval) 
    WHERE requires_approval = true AND status = 'pending_approval';

CREATE INDEX idx_transaction_statuses_transaction_id ON transaction_statuses(transaction_id);
CREATE INDEX idx_transaction_statuses_to_status ON transaction_statuses(to_status);
CREATE INDEX idx_transaction_statuses_changed_at ON transaction_statuses(changed_at DESC);

CREATE INDEX idx_transaction_approvals_transaction_id ON transaction_approvals(transaction_id);
CREATE INDEX idx_transaction_approvals_approver_id ON transaction_approvals(approver_id);
CREATE INDEX idx_transaction_approvals_status ON transaction_approvals(status);
CREATE INDEX idx_transaction_approvals_pending ON transaction_approvals(status, expires_at) 
    WHERE status = 'pending';

CREATE INDEX idx_exchanges_transaction_id ON exchanges(transaction_id);
CREATE INDEX idx_exchanges_business_id ON exchanges(business_id);
CREATE INDEX idx_exchanges_from_wallet_id ON exchanges(from_wallet_id);
CREATE INDEX idx_exchanges_to_wallet_id ON exchanges(to_wallet_id);
CREATE INDEX idx_exchanges_status ON exchanges(status);
CREATE INDEX idx_exchanges_created_at ON exchanges(created_at DESC);

CREATE INDEX idx_transfers_transaction_id ON transfers(transaction_id);
CREATE INDEX idx_transfers_source_business_id ON transfers(source_business_id);
CREATE INDEX idx_transfers_destination_business_id ON transfers(destination_business_id);
CREATE INDEX idx_transfers_source_wallet_id ON transfers(source_wallet_id);
CREATE INDEX idx_transfers_destination_wallet_id ON transfers(destination_wallet_id);
CREATE INDEX idx_transfers_status ON transfers(status);
CREATE INDEX idx_transfers_is_internal ON transfers(is_internal);
CREATE INDEX idx_transfers_created_at ON transfers(created_at DESC);

-- Apply updated_at triggers
CREATE TRIGGER update_wallets_updated_at BEFORE UPDATE ON wallets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_exchanges_updated_at BEFORE UPDATE ON exchanges
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transfers_updated_at BEFORE UPDATE ON transfers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create function to automatically log transaction status changes
CREATE OR REPLACE FUNCTION log_transaction_status_change()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'UPDATE' AND OLD.status IS DISTINCT FROM NEW.status) THEN
        INSERT INTO transaction_statuses (transaction_id, from_status, to_status)
        VALUES (NEW.id, OLD.status, NEW.status);
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO transaction_statuses (transaction_id, from_status, to_status)
        VALUES (NEW.id, NULL, NEW.status);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply status tracking trigger
CREATE TRIGGER track_transaction_status AFTER INSERT OR UPDATE OF status ON transactions
    FOR EACH ROW EXECUTE FUNCTION log_transaction_status_change();

-- Comments for documentation
COMMENT ON TABLE wallets IS 'Business wallets holding fiat and cryptocurrency balances';
COMMENT ON TABLE transactions IS 'All financial transactions (deposits, withdrawals, exchanges, transfers)';
COMMENT ON TABLE transaction_statuses IS 'Historical tracking of transaction status changes';
COMMENT ON TABLE transaction_approvals IS 'Multi-level approval workflow for transactions';
COMMENT ON TABLE exchanges IS 'Currency and cryptocurrency exchange operations';
COMMENT ON TABLE transfers IS 'Transfer operations between businesses or to external addresses';
