-- Migration: 004_create_currency_tables.sql
-- Description: Create tables for currencies, cryptocurrencies, and exchange rates

-- Rate Providers (swappable exchange rate data providers)
CREATE TABLE rate_providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'currencyapi', 'exchangerate_api', 'coinmarketcap'
    provider_type provider_type NOT NULL,
    status provider_status NOT NULL DEFAULT 'active',
    
    -- Provider configuration
    api_endpoint VARCHAR(255),
    supports_fiat BOOLEAN DEFAULT true,
    supports_crypto BOOLEAN DEFAULT false,
    update_frequency_seconds INTEGER, -- How often data is refreshed
    
    -- Rate limits
    rate_limit_per_minute INTEGER,
    rate_limit_per_day INTEGER,
    
    -- Metadata
    description TEXT,
    documentation_url VARCHAR(255),
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_rate_provider_type CHECK (provider_type IN ('exchange_rate', 'crypto_exchange'))
);

-- Fiat Currencies
CREATE TABLE currencies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(3) NOT NULL UNIQUE, -- ISO 4217 code (USD, EUR, GBP)
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL, -- $, €, £
    
    -- Currency details
    numeric_code VARCHAR(3), -- ISO 4217 numeric code
    decimal_places INTEGER NOT NULL DEFAULT 2,
    
    -- Status
    is_enabled BOOLEAN DEFAULT true,
    is_base_currency BOOLEAN DEFAULT false, -- Main platform currency
    
    -- Display
    symbol_position VARCHAR(10) DEFAULT 'before', -- 'before' or 'after'
    thousands_separator VARCHAR(1) DEFAULT ',',
    decimal_separator VARCHAR(1) DEFAULT '.',
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_decimal_places CHECK (decimal_places >= 0)
);

-- Cryptocurrencies
CREATE TABLE cryptocurrencies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(10) NOT NULL UNIQUE, -- BTC, ETH, USDT
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    
    -- Crypto details
    currency_class currency_class NOT NULL DEFAULT 'cryptocurrency',
    blockchain VARCHAR(50), -- ethereum, bitcoin, binance_smart_chain
    contract_address VARCHAR(255), -- For tokens
    decimal_places INTEGER NOT NULL DEFAULT 8,
    
    -- Market data
    market_cap_rank INTEGER,
    coingecko_id VARCHAR(100),
    coinmarketcap_id VARCHAR(100),
    
    -- Status
    is_enabled BOOLEAN DEFAULT true,
    supports_deposits BOOLEAN DEFAULT true,
    supports_withdrawals BOOLEAN DEFAULT true,
    
    -- Network fees
    min_withdrawal_amount DECIMAL(30, 18),
    withdrawal_fee DECIMAL(30, 18),
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    website_url VARCHAR(255),
    whitepaper_url VARCHAR(255),
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_crypto_decimal_places CHECK (decimal_places >= 0)
);

-- Exchange Rates (fiat currency pairs)
CREATE TABLE exchange_rates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    provider_id UUID NOT NULL REFERENCES rate_providers(id),
    
    -- Currency pair
    base_currency_code VARCHAR(3) NOT NULL REFERENCES currencies(code),
    quote_currency_code VARCHAR(3) NOT NULL REFERENCES currencies(code),
    
    -- Rate data
    rate DECIMAL(20, 10) NOT NULL,
    inverse_rate DECIMAL(20, 10) NOT NULL,
    
    -- Additional rates
    bid_rate DECIMAL(20, 10),
    ask_rate DECIMAL(20, 10),
    
    -- Metadata
    source VARCHAR(100), -- 'api', 'manual', 'calculated'
    effective_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT valid_rate CHECK (rate > 0),
    CONSTRAINT valid_inverse_rate CHECK (inverse_rate > 0),
    CONSTRAINT different_currencies CHECK (base_currency_code != quote_currency_code)
);

-- Crypto Rates (cryptocurrency prices in fiat)
CREATE TABLE crypto_rates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    provider_id UUID NOT NULL REFERENCES rate_providers(id),
    
    -- Crypto and fiat pair
    crypto_code VARCHAR(10) NOT NULL REFERENCES cryptocurrencies(code),
    fiat_code VARCHAR(3) NOT NULL REFERENCES currencies(code),
    
    -- Price data
    price DECIMAL(30, 10) NOT NULL,
    
    -- Market data
    market_cap DECIMAL(30, 2),
    volume_24h DECIMAL(30, 2),
    percent_change_1h DECIMAL(10, 4),
    percent_change_24h DECIMAL(10, 4),
    percent_change_7d DECIMAL(10, 4),
    
    -- Trading data
    high_24h DECIMAL(30, 10),
    low_24h DECIMAL(30, 10),
    
    -- Metadata
    source VARCHAR(100), -- 'api', 'manual', 'calculated'
    effective_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT valid_crypto_price CHECK (price > 0)
);

-- Create indexes for currency tables
CREATE INDEX idx_rate_providers_code ON rate_providers(code);
CREATE INDEX idx_rate_providers_status ON rate_providers(status);
CREATE INDEX idx_rate_providers_provider_type ON rate_providers(provider_type);
CREATE INDEX idx_rate_providers_deleted_at ON rate_providers(deleted_at);

CREATE INDEX idx_currencies_code ON currencies(code);
CREATE INDEX idx_currencies_is_enabled ON currencies(is_enabled);
CREATE INDEX idx_currencies_is_base_currency ON currencies(is_base_currency) WHERE is_base_currency = true;
CREATE INDEX idx_currencies_deleted_at ON currencies(deleted_at);

CREATE INDEX idx_cryptocurrencies_code ON cryptocurrencies(code);
CREATE INDEX idx_cryptocurrencies_is_enabled ON cryptocurrencies(is_enabled);
CREATE INDEX idx_cryptocurrencies_currency_class ON cryptocurrencies(currency_class);
CREATE INDEX idx_cryptocurrencies_blockchain ON cryptocurrencies(blockchain);
CREATE INDEX idx_cryptocurrencies_deleted_at ON cryptocurrencies(deleted_at);

CREATE INDEX idx_exchange_rates_provider_id ON exchange_rates(provider_id);
CREATE INDEX idx_exchange_rates_base_currency ON exchange_rates(base_currency_code);
CREATE INDEX idx_exchange_rates_quote_currency ON exchange_rates(quote_currency_code);
CREATE INDEX idx_exchange_rates_currency_pair ON exchange_rates(base_currency_code, quote_currency_code);
CREATE INDEX idx_exchange_rates_effective_at ON exchange_rates(effective_at DESC);

CREATE INDEX idx_crypto_rates_provider_id ON crypto_rates(provider_id);
CREATE INDEX idx_crypto_rates_crypto_code ON crypto_rates(crypto_code);
CREATE INDEX idx_crypto_rates_fiat_code ON crypto_rates(fiat_code);
CREATE INDEX idx_crypto_rates_crypto_fiat_pair ON crypto_rates(crypto_code, fiat_code);
CREATE INDEX idx_crypto_rates_effective_at ON crypto_rates(effective_at DESC);

-- Apply updated_at triggers
CREATE TRIGGER update_rate_providers_updated_at BEFORE UPDATE ON rate_providers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_currencies_updated_at BEFORE UPDATE ON currencies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_cryptocurrencies_updated_at BEFORE UPDATE ON cryptocurrencies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Comments for documentation
COMMENT ON TABLE rate_providers IS 'Swappable exchange rate and crypto price data providers';
COMMENT ON TABLE currencies IS 'Fiat currencies supported by the platform';
COMMENT ON TABLE cryptocurrencies IS 'Cryptocurrencies and tokens supported by the platform';
COMMENT ON TABLE exchange_rates IS 'Historical fiat currency exchange rates';
COMMENT ON TABLE crypto_rates IS 'Historical cryptocurrency prices in fiat currencies';
