-- Migration: 003_create_kyb_tables.sql
-- Description: Create tables for KYB (Know Your Business) verification

-- KYB Providers (swappable verification providers)
CREATE TABLE kyb_providers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL UNIQUE,
    code VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'sumsub', 'onfido', 'veriff'
    provider_type provider_type NOT NULL DEFAULT 'kyb',
    status provider_status NOT NULL DEFAULT 'active',
    
    -- Provider configuration
    api_endpoint VARCHAR(255),
    webhook_url VARCHAR(255),
    supports_documents BOOLEAN DEFAULT true,
    supports_aml BOOLEAN DEFAULT false,
    
    -- Metadata
    description TEXT,
    documentation_url VARCHAR(255),
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT valid_provider_type CHECK (provider_type = 'kyb')
);

-- KYB Verifications (verification checks for businesses)
CREATE TABLE kyb_verifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    provider_id UUID NOT NULL REFERENCES kyb_providers(id),
    
    -- Verification details
    external_reference_id VARCHAR(255), -- Provider's reference ID
    verification_type VARCHAR(100) NOT NULL, -- e.g., 'full_kyb', 'directors_verification', 'aml_check'
    status kyb_status NOT NULL DEFAULT 'pending',
    
    -- Results
    risk_level VARCHAR(50), -- e.g., 'low', 'medium', 'high'
    risk_score DECIMAL(5, 2) CHECK (risk_score >= 0 AND risk_score <= 100),
    rejection_reason TEXT,
    
    -- Verification data from provider
    verification_data JSONB DEFAULT '{}',
    aml_results JSONB DEFAULT '{}',
    sanctions_results JSONB DEFAULT '{}',
    
    -- Timing
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE,
    expires_at TIMESTAMP WITH TIME ZONE,
    
    -- Audit
    initiated_by UUID REFERENCES users(id),
    reviewed_by UUID REFERENCES users(id),
    reviewer_notes TEXT,
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- KYB Documents (supporting documents for verification)
CREATE TABLE kyb_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    verification_id UUID REFERENCES kyb_verifications(id) ON DELETE SET NULL,
    
    -- Document details
    document_type document_type NOT NULL,
    document_number VARCHAR(100),
    document_name VARCHAR(255) NOT NULL,
    
    -- File information
    file_path VARCHAR(500) NOT NULL, -- S3/storage path
    file_name VARCHAR(255) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    file_hash VARCHAR(255), -- SHA-256 hash for integrity
    
    -- Verification
    verification_status verification_status NOT NULL DEFAULT 'pending',
    verified_at TIMESTAMP WITH TIME ZONE,
    verified_by UUID REFERENCES users(id),
    rejection_reason TEXT,
    
    -- Document validity
    issue_date DATE,
    expiry_date DATE,
    issuing_authority VARCHAR(255),
    issuing_country VARCHAR(3), -- ISO 3166-1 alpha-3
    
    -- Security
    is_encrypted BOOLEAN DEFAULT true,
    encryption_key_id VARCHAR(100), -- Reference to key management system
    
    -- Metadata
    metadata JSONB DEFAULT '{}',
    notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    
    -- Constraints
    CONSTRAINT valid_file_size CHECK (file_size_bytes > 0),
    CONSTRAINT valid_expiry_date CHECK (expiry_date IS NULL OR expiry_date > issue_date)
);

-- Create indexes for KYB tables
CREATE INDEX idx_kyb_providers_code ON kyb_providers(code);
CREATE INDEX idx_kyb_providers_status ON kyb_providers(status);
CREATE INDEX idx_kyb_providers_deleted_at ON kyb_providers(deleted_at);

CREATE INDEX idx_kyb_verifications_business_id ON kyb_verifications(business_id);
CREATE INDEX idx_kyb_verifications_provider_id ON kyb_verifications(provider_id);
CREATE INDEX idx_kyb_verifications_status ON kyb_verifications(status);
CREATE INDEX idx_kyb_verifications_external_reference_id ON kyb_verifications(external_reference_id);
CREATE INDEX idx_kyb_verifications_submitted_at ON kyb_verifications(submitted_at);
CREATE INDEX idx_kyb_verifications_expires_at ON kyb_verifications(expires_at);
CREATE INDEX idx_kyb_verifications_deleted_at ON kyb_verifications(deleted_at);

CREATE INDEX idx_kyb_documents_business_id ON kyb_documents(business_id);
CREATE INDEX idx_kyb_documents_verification_id ON kyb_documents(verification_id);
CREATE INDEX idx_kyb_documents_document_type ON kyb_documents(document_type);
CREATE INDEX idx_kyb_documents_verification_status ON kyb_documents(verification_status);
CREATE INDEX idx_kyb_documents_expiry_date ON kyb_documents(expiry_date);
CREATE INDEX idx_kyb_documents_deleted_at ON kyb_documents(deleted_at);

-- Apply updated_at triggers
CREATE TRIGGER update_kyb_providers_updated_at BEFORE UPDATE ON kyb_providers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_kyb_verifications_updated_at BEFORE UPDATE ON kyb_verifications
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_kyb_documents_updated_at BEFORE UPDATE ON kyb_documents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Comments for documentation
COMMENT ON TABLE kyb_providers IS 'Swappable KYB verification service providers';
COMMENT ON TABLE kyb_verifications IS 'KYB verification checks performed on businesses';
COMMENT ON TABLE kyb_documents IS 'Supporting documents uploaded for KYB verification';
