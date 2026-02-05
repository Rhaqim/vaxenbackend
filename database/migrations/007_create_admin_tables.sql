-- Migration: 007_create_admin_tables.sql
-- Description: Create tables for platform administration and feature flags

-- Platform Admins (super users managing the platform)
CREATE TABLE platform_admins (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Admin details
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(50),
    
    -- Authentication
    password_hash VARCHAR(255) NOT NULL,
    
    -- Security
    two_factor_enabled BOOLEAN DEFAULT true,
    two_factor_secret VARCHAR(255), -- Encrypted TOTP secret
    last_login_at TIMESTAMP WITH TIME ZONE,
    last_login_ip INET,
    
    -- Status
    is_active BOOLEAN DEFAULT true,
    is_super_admin BOOLEAN DEFAULT false, -- Full access to everything
    
    -- Permissions (JSONB array of permission codes)
    permissions JSONB DEFAULT '[]', -- e.g., ["manage_users", "manage_features", "view_analytics"]
    
    -- Metadata
    notes TEXT,
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_admin_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Feature Flags (control platform features)
CREATE TABLE feature_flags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Feature details
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'crypto_enabled', 'transfers_enabled'
    description TEXT,
    category VARCHAR(50), -- e.g., 'currency', 'transaction', 'security'
    
    -- Status
    status feature_status NOT NULL DEFAULT 'disabled',
    
    -- Rollout configuration
    rollout_percentage INTEGER DEFAULT 0 CHECK (rollout_percentage >= 0 AND rollout_percentage <= 100),
    is_global BOOLEAN DEFAULT true, -- If false, can be controlled per business
    
    -- Targeting (for gradual rollout or A/B testing)
    target_business_tiers TEXT[], -- e.g., ['enterprise', 'professional']
    target_business_ids UUID[], -- Specific businesses to enable/disable
    
    -- Dependencies
    depends_on_features TEXT[], -- Array of feature codes this depends on
    conflicts_with_features TEXT[], -- Array of feature codes that cannot be enabled together
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    notes TEXT,
    
    -- Audit
    last_modified_by UUID REFERENCES platform_admins(id),
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Business Feature Overrides (per-business feature flag overrides)
CREATE TABLE business_feature_overrides (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    feature_flag_id UUID NOT NULL REFERENCES feature_flags(id) ON DELETE CASCADE,
    
    -- Override status
    status feature_status NOT NULL,
    
    -- Reason and approval
    override_reason TEXT,
    approved_by UUID REFERENCES platform_admins(id),
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT unique_business_feature UNIQUE (business_id, feature_flag_id)
);

-- Platform Settings (global configuration)
CREATE TABLE platform_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Setting details
    key VARCHAR(100) NOT NULL UNIQUE,
    value JSONB NOT NULL,
    data_type VARCHAR(20) NOT NULL, -- 'string', 'number', 'boolean', 'json'
    
    -- Setting metadata
    category VARCHAR(50) NOT NULL, -- e.g., 'transaction_limits', 'fees', 'security'
    description TEXT,
    
    -- Validation
    validation_rules JSONB DEFAULT '{}', -- e.g., {"min": 0, "max": 1000000}
    
    -- Status
    is_public BOOLEAN DEFAULT false, -- If true, can be accessed by businesses
    is_sensitive BOOLEAN DEFAULT false, -- If true, encrypt the value
    
    -- Audit
    last_modified_by UUID REFERENCES platform_admins(id),
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Platform Settings History (track changes to settings)
CREATE TABLE platform_settings_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    setting_id UUID NOT NULL REFERENCES platform_settings(id) ON DELETE CASCADE,
    
    -- Old and new values
    old_value JSONB,
    new_value JSONB NOT NULL,
    
    -- Change details
    changed_by UUID REFERENCES platform_admins(id),
    change_reason TEXT,
    
    -- Timestamp
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Data Providers (news, analytics, market data providers)
CREATE TABLE data_providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'newsapi', 'reuters', 'bloomberg'
    provider_type provider_type NOT NULL,
    status provider_status NOT NULL DEFAULT 'active',
    
    -- Provider configuration
    api_endpoint VARCHAR(255),
    
    -- Supported data types
    supports_news BOOLEAN DEFAULT false,
    supports_analysis BOOLEAN DEFAULT false,
    supports_market_data BOOLEAN DEFAULT false,
    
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
    
    CONSTRAINT valid_data_provider_type CHECK (provider_type IN ('news', 'analytics'))
);

-- Create indexes for admin tables
CREATE INDEX idx_platform_admins_email ON platform_admins(email);
CREATE INDEX idx_platform_admins_is_active ON platform_admins(is_active);
CREATE INDEX idx_platform_admins_deleted_at ON platform_admins(deleted_at);

CREATE INDEX idx_feature_flags_code ON feature_flags(code);
CREATE INDEX idx_feature_flags_status ON feature_flags(status);
CREATE INDEX idx_feature_flags_category ON feature_flags(category);
CREATE INDEX idx_feature_flags_is_global ON feature_flags(is_global);
CREATE INDEX idx_feature_flags_deleted_at ON feature_flags(deleted_at);

CREATE INDEX idx_business_feature_overrides_business_id ON business_feature_overrides(business_id);
CREATE INDEX idx_business_feature_overrides_feature_flag_id ON business_feature_overrides(feature_flag_id);
CREATE INDEX idx_business_feature_overrides_status ON business_feature_overrides(status);
CREATE INDEX idx_business_feature_overrides_expires_at ON business_feature_overrides(expires_at);

CREATE INDEX idx_platform_settings_key ON platform_settings(key);
CREATE INDEX idx_platform_settings_category ON platform_settings(category);
CREATE INDEX idx_platform_settings_is_public ON platform_settings(is_public);

CREATE INDEX idx_platform_settings_history_setting_id ON platform_settings_history(setting_id);
CREATE INDEX idx_platform_settings_history_changed_at ON platform_settings_history(changed_at DESC);

CREATE INDEX idx_data_providers_code ON data_providers(code);
CREATE INDEX idx_data_providers_provider_type ON data_providers(provider_type);
CREATE INDEX idx_data_providers_status ON data_providers(status);
CREATE INDEX idx_data_providers_deleted_at ON data_providers(deleted_at);

-- Apply updated_at triggers
CREATE TRIGGER update_platform_admins_updated_at BEFORE UPDATE ON platform_admins
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_feature_flags_updated_at BEFORE UPDATE ON feature_flags
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_business_feature_overrides_updated_at BEFORE UPDATE ON business_feature_overrides
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_platform_settings_updated_at BEFORE UPDATE ON platform_settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_data_providers_updated_at BEFORE UPDATE ON data_providers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create function to automatically log platform settings changes
CREATE OR REPLACE FUNCTION log_platform_settings_change()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'UPDATE' AND OLD.value IS DISTINCT FROM NEW.value) THEN
        INSERT INTO platform_settings_history (setting_id, old_value, new_value, changed_by)
        VALUES (NEW.id, OLD.value, NEW.value, NEW.last_modified_by);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply settings tracking trigger
CREATE TRIGGER track_platform_settings_changes AFTER UPDATE OF value ON platform_settings
    FOR EACH ROW EXECUTE FUNCTION log_platform_settings_change();

-- Comments for documentation
COMMENT ON TABLE platform_admins IS 'Platform administrators with elevated privileges';
COMMENT ON TABLE feature_flags IS 'Feature toggles for controlling platform functionality';
COMMENT ON TABLE business_feature_overrides IS 'Per-business overrides for feature flags';
COMMENT ON TABLE platform_settings IS 'Global platform configuration settings';
COMMENT ON TABLE platform_settings_history IS 'Audit trail of platform settings changes';
COMMENT ON TABLE data_providers IS 'News, analytics, and market data providers';
