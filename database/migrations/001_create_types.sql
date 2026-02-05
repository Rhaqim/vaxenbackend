-- Migration: 001_create_types.sql
-- Description: Create custom ENUM types for the finance platform

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- KYB and Business Verification Status
CREATE TYPE kyb_status AS ENUM (
    'pending',
    'under_review',
    'approved',
    'rejected',
    'suspended',
    'requires_update'
);

-- Business Tier (for different service levels)
CREATE TYPE business_tier AS ENUM (
    'starter',
    'professional',
    'enterprise',
    'custom'
);

-- Document Types for KYB
CREATE TYPE document_type AS ENUM (
    'certificate_of_incorporation',
    'proof_of_address',
    'memorandum_of_association',
    'tax_registration',
    'bank_statement',
    'directors_id',
    'shareholder_registry',
    'other'
);

-- Document Verification Status
CREATE TYPE verification_status AS ENUM (
    'pending',
    'verified',
    'rejected',
    'expired'
);

-- Transaction Types
CREATE TYPE transaction_type AS ENUM (
    'deposit',
    'withdrawal',
    'exchange',
    'transfer_out',
    'transfer_in',
    'fee',
    'refund',
    'reversal'
);

-- Transaction Status
CREATE TYPE transaction_status AS ENUM (
    'initiated',
    'pending_approval',
    'approved',
    'rejected',
    'processing',
    'completed',
    'failed',
    'cancelled',
    'reversed'
);

-- Wallet Type
CREATE TYPE wallet_type AS ENUM (
    'fiat',
    'crypto'
);

-- Currency Type for generic classification
CREATE TYPE currency_class AS ENUM (
    'fiat',
    'cryptocurrency',
    'stablecoin',
    'token'
);

-- Provider Type
CREATE TYPE provider_type AS ENUM (
    'kyb',
    'exchange_rate',
    'payment',
    'crypto_exchange',
    'news',
    'analytics'
);

-- Provider Status
CREATE TYPE provider_status AS ENUM (
    'active',
    'inactive',
    'maintenance',
    'deprecated'
);

-- Environment Type
CREATE TYPE environment_type AS ENUM (
    'development',
    'staging',
    'production'
);

-- Approval Status
CREATE TYPE approval_status AS ENUM (
    'pending',
    'approved',
    'rejected'
);

-- Audit Action Types
CREATE TYPE audit_action AS ENUM (
    'create',
    'read',
    'update',
    'delete',
    'login',
    'logout',
    'approve',
    'reject',
    'enable',
    'disable',
    'transfer',
    'exchange',
    'withdrawal',
    'deposit'
);

-- User Status
CREATE TYPE user_status AS ENUM (
    'active',
    'inactive',
    'suspended',
    'pending_verification'
);

-- Feature Flag Status
CREATE TYPE feature_status AS ENUM (
    'enabled',
    'disabled',
    'beta',
    'deprecated'
);

-- Transfer Direction (for tracking)
CREATE TYPE transfer_direction AS ENUM (
    'incoming',
    'outgoing',
    'internal'
);
