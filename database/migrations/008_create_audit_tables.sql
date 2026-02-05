-- Migration: 008_create_audit_tables.sql
-- Description: Create tables for audit logging, financial news, and analytics

-- Audit Logs (comprehensive activity logging)
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Actor information
    actor_type VARCHAR(50) NOT NULL, -- 'user', 'platform_admin', 'system'
    actor_id UUID, -- References users.id or platform_admins.id
    business_id UUID REFERENCES businesses(id) ON DELETE SET NULL,
    
    -- Action details
    action audit_action NOT NULL,
    resource_type VARCHAR(100) NOT NULL, -- 'transaction', 'user', 'business', 'wallet', etc.
    resource_id UUID,
    
    -- Request context
    endpoint VARCHAR(255), -- API endpoint called
    http_method VARCHAR(10), -- GET, POST, PUT, DELETE, etc.
    
    -- Network information
    ip_address INET,
    user_agent TEXT,
    
    -- Change tracking
    old_values JSONB, -- State before the change
    new_values JSONB, -- State after the change
    
    -- Additional context
    description TEXT,
    metadata JSONB DEFAULT '{}',
    
    -- Status
    success BOOLEAN NOT NULL DEFAULT true,
    error_message TEXT,
    
    -- Timestamp
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Partitioning hint: This table should be partitioned by created_at for better performance
    CONSTRAINT valid_actor CHECK (
        (actor_type = 'system' AND actor_id IS NULL) OR
        (actor_type IN ('user', 'platform_admin') AND actor_id IS NOT NULL)
    )
);

-- Financial News (cached news articles)
CREATE TABLE financial_news (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    provider_id UUID REFERENCES data_providers(id),
    
    -- Article details
    title VARCHAR(500) NOT NULL,
    summary TEXT,
    content TEXT,
    
    -- Source information
    source_name VARCHAR(200),
    source_url VARCHAR(500),
    author VARCHAR(200),
    
    -- External reference
    external_id VARCHAR(255), -- Provider's article ID
    
    -- Categorization
    categories TEXT[], -- e.g., ['crypto', 'forex', 'stocks']
    tags TEXT[],
    
    -- Relevance
    relevance_score DECIMAL(5, 2) CHECK (relevance_score >= 0 AND relevance_score <= 100),
    
    -- Related entities
    mentioned_currencies TEXT[], -- Currency codes mentioned in article
    mentioned_cryptocurrencies TEXT[], -- Crypto codes mentioned in article
    
    -- Sentiment analysis
    sentiment VARCHAR(20), -- 'positive', 'negative', 'neutral'
    sentiment_score DECIMAL(5, 2) CHECK (sentiment_score >= -1 AND sentiment_score <= 1),
    
    -- Media
    image_url VARCHAR(500),
    video_url VARCHAR(500),
    
    -- Publishing
    published_at TIMESTAMP WITH TIME ZONE NOT NULL,
    is_featured BOOLEAN DEFAULT false,
    
    -- Status
    is_active BOOLEAN DEFAULT true,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Financial Analyses (market analyses and reports)
CREATE TABLE financial_analyses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    provider_id UUID REFERENCES data_providers(id),
    
    -- Analysis details
    title VARCHAR(500) NOT NULL,
    summary TEXT,
    content TEXT NOT NULL,
    analysis_type VARCHAR(100) NOT NULL, -- 'technical', 'fundamental', 'market_overview', 'forecast'
    
    -- Source information
    analyst_name VARCHAR(200),
    source_url VARCHAR(500),
    
    -- External reference
    external_id VARCHAR(255),
    
    -- Scope
    time_horizon VARCHAR(50), -- 'short_term', 'medium_term', 'long_term'
    target_audience VARCHAR(50), -- 'beginner', 'intermediate', 'advanced', 'professional'
    
    -- Related entities
    currencies TEXT[], -- Currencies analyzed
    cryptocurrencies TEXT[], -- Cryptocurrencies analyzed
    asset_classes TEXT[], -- e.g., ['forex', 'crypto', 'commodities']
    
    -- Predictions/Recommendations
    recommendations JSONB DEFAULT '{}', -- Structured recommendations
    price_targets JSONB DEFAULT '{}', -- Price predictions
    risk_level VARCHAR(50), -- 'low', 'medium', 'high'
    
    -- Accuracy tracking (for future reference)
    accuracy_score DECIMAL(5, 2) CHECK (accuracy_score >= 0 AND accuracy_score <= 100),
    
    -- Publishing
    published_at TIMESTAMP WITH TIME ZONE NOT NULL,
    is_premium BOOLEAN DEFAULT false,
    
    -- Status
    is_active BOOLEAN DEFAULT true,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Business Analytics (per-business usage and activity metrics)
CREATE TABLE business_analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    
    -- Time period
    period_start TIMESTAMP WITH TIME ZONE NOT NULL,
    period_end TIMESTAMP WITH TIME ZONE NOT NULL,
    period_type VARCHAR(20) NOT NULL, -- 'daily', 'weekly', 'monthly', 'yearly'
    
    -- Transaction metrics
    total_transactions INTEGER DEFAULT 0,
    total_volume DECIMAL(30, 2) DEFAULT 0,
    total_fees DECIMAL(30, 2) DEFAULT 0,
    
    -- Transaction breakdown
    deposits_count INTEGER DEFAULT 0,
    deposits_volume DECIMAL(30, 2) DEFAULT 0,
    withdrawals_count INTEGER DEFAULT 0,
    withdrawals_volume DECIMAL(30, 2) DEFAULT 0,
    exchanges_count INTEGER DEFAULT 0,
    exchanges_volume DECIMAL(30, 2) DEFAULT 0,
    transfers_count INTEGER DEFAULT 0,
    transfers_volume DECIMAL(30, 2) DEFAULT 0,
    
    -- User activity
    active_users_count INTEGER DEFAULT 0,
    new_users_count INTEGER DEFAULT 0,
    
    -- Wallet metrics
    total_wallets INTEGER DEFAULT 0,
    total_balance DECIMAL(30, 2) DEFAULT 0,
    
    -- API usage
    api_calls_count INTEGER DEFAULT 0,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamp
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_business_period UNIQUE (business_id, period_start, period_end, period_type),
    CONSTRAINT valid_period CHECK (period_end > period_start)
);

-- Platform Analytics (overall platform metrics)
CREATE TABLE platform_analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Time period
    period_start TIMESTAMP WITH TIME ZONE NOT NULL,
    period_end TIMESTAMP WITH TIME ZONE NOT NULL,
    period_type VARCHAR(20) NOT NULL, -- 'daily', 'weekly', 'monthly', 'yearly'
    
    -- Business metrics
    total_businesses INTEGER DEFAULT 0,
    active_businesses INTEGER DEFAULT 0,
    new_businesses INTEGER DEFAULT 0,
    
    -- User metrics
    total_users INTEGER DEFAULT 0,
    active_users INTEGER DEFAULT 0,
    new_users INTEGER DEFAULT 0,
    
    -- Transaction metrics
    total_transactions INTEGER DEFAULT 0,
    total_volume DECIMAL(30, 2) DEFAULT 0,
    total_fees DECIMAL(30, 2) DEFAULT 0,
    
    -- Transaction breakdown
    deposits_count INTEGER DEFAULT 0,
    deposits_volume DECIMAL(30, 2) DEFAULT 0,
    withdrawals_count INTEGER DEFAULT 0,
    withdrawals_volume DECIMAL(30, 2) DEFAULT 0,
    exchanges_count INTEGER DEFAULT 0,
    exchanges_volume DECIMAL(30, 2) DEFAULT 0,
    transfers_count INTEGER DEFAULT 0,
    transfers_volume DECIMAL(30, 2) DEFAULT 0,
    
    -- Currency metrics
    total_currencies INTEGER DEFAULT 0,
    total_cryptocurrencies INTEGER DEFAULT 0,
    
    -- Provider metrics
    provider_uptime_percentage DECIMAL(5, 2),
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamp
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_platform_period UNIQUE (period_start, period_end, period_type),
    CONSTRAINT valid_platform_period CHECK (period_end > period_start)
);

-- Create indexes for audit tables
CREATE INDEX idx_audit_logs_actor_type ON audit_logs(actor_type);
CREATE INDEX idx_audit_logs_actor_id ON audit_logs(actor_id);
CREATE INDEX idx_audit_logs_business_id ON audit_logs(business_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_resource_type ON audit_logs(resource_type);
CREATE INDEX idx_audit_logs_resource_id ON audit_logs(resource_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at DESC);
CREATE INDEX idx_audit_logs_success ON audit_logs(success);
CREATE INDEX idx_audit_logs_ip_address ON audit_logs(ip_address);

CREATE INDEX idx_financial_news_provider_id ON financial_news(provider_id);
CREATE INDEX idx_financial_news_published_at ON financial_news(published_at DESC);
CREATE INDEX idx_financial_news_is_featured ON financial_news(is_featured) WHERE is_featured = true;
CREATE INDEX idx_financial_news_is_active ON financial_news(is_active);
CREATE INDEX idx_financial_news_categories ON financial_news USING GIN(categories);
CREATE INDEX idx_financial_news_deleted_at ON financial_news(deleted_at);

CREATE INDEX idx_financial_analyses_provider_id ON financial_analyses(provider_id);
CREATE INDEX idx_financial_analyses_analysis_type ON financial_analyses(analysis_type);
CREATE INDEX idx_financial_analyses_published_at ON financial_analyses(published_at DESC);
CREATE INDEX idx_financial_analyses_is_premium ON financial_analyses(is_premium);
CREATE INDEX idx_financial_analyses_is_active ON financial_analyses(is_active);
CREATE INDEX idx_financial_analyses_deleted_at ON financial_analyses(deleted_at);

CREATE INDEX idx_business_analytics_business_id ON business_analytics(business_id);
CREATE INDEX idx_business_analytics_period_start ON business_analytics(period_start DESC);
CREATE INDEX idx_business_analytics_period_type ON business_analytics(period_type);

CREATE INDEX idx_platform_analytics_period_start ON platform_analytics(period_start DESC);
CREATE INDEX idx_platform_analytics_period_type ON platform_analytics(period_type);

-- Apply updated_at triggers
CREATE TRIGGER update_financial_news_updated_at BEFORE UPDATE ON financial_news
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_financial_analyses_updated_at BEFORE UPDATE ON financial_analyses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Comments for documentation
COMMENT ON TABLE audit_logs IS 'Comprehensive audit log of all system activities';
COMMENT ON TABLE financial_news IS 'Cached financial news articles from various providers';
COMMENT ON TABLE financial_analyses IS 'Market analyses, reports, and forecasts';
COMMENT ON TABLE business_analytics IS 'Per-business usage and activity metrics';
COMMENT ON TABLE platform_analytics IS 'Platform-wide metrics and statistics';
