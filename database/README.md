# Vaxen Finance Platform - Database Schema

Comprehensive PostgreSQL database schema for a B2B finance platform with KYB verification, multi-currency support, cryptocurrency trading, and swappable 3rd party integrations.

## Overview

This database schema is designed for a secure, scalable B2B finance platform with the following key features:

- **KYB (Know Your Business)** identity verification
- **Role-Based Access Control (RBAC)** with granular permissions
- **Multi-currency support** (fiat and cryptocurrency)
- **Real-time exchange rates** from swappable providers
- **Transaction management** with approval workflows
- **Swappable 3rd party integrations** (KYB, payment, crypto, data providers)
- **Platform admin controls** with feature flags
- **Comprehensive audit logging** and analytics

## Directory Structure

```
database/
├── migrations/          # SQL migration files (run in order)
│   ├── 001_create_types.sql
│   ├── 002_create_identity_tables.sql
│   ├── 003_create_kyb_tables.sql
│   ├── 004_create_currency_tables.sql
│   ├── 005_create_transaction_tables.sql
│   ├── 006_create_provider_tables.sql
│   ├── 007_create_admin_tables.sql
│   └── 008_create_audit_tables.sql
├── seeds/               # Initial seed data
│   └── 001_seed_initial_data.sql
└── README.md           # This file
```

## Database Tables

### Identity & Access Management (IAM)

#### businesses
KYB-verified business entities with registration details, address, verification status, and tier classification.

#### directors
Business directors/owners with personal information, ownership percentage, and verification status.

#### users
Business staff members with authentication, 2FA support, role assignments, and security features.

#### roles
Predefined system roles (Business Admin, Finance Manager, Approver, etc.).

#### permissions
Granular permissions for RBAC (transfer_funds, approve_transfer, view_balance, etc.).

#### role_permissions
Many-to-many mapping between roles and permissions.

#### user_roles
Assignment of roles to users with audit tracking.

### KYB & Verification

#### kyb_providers
Swappable KYB service providers (Sumsub, Onfido, Veriff, etc.) with configuration and status.

#### kyb_verifications
KYB verification checks with status tracking, risk assessment, and AML results.

#### kyb_documents
Encrypted supporting documents (incorporation certificates, proof of address, etc.).

### Currencies & Exchange Rates

#### currencies
Fiat currencies (USD, EUR, GBP, etc.) with ISO codes, symbols, and display configuration.

#### cryptocurrencies
Digital assets (BTC, ETH, USDT, etc.) with blockchain details, contract addresses, and network fees.

#### rate_providers
Swappable exchange rate data providers with API configuration and rate limits.

#### exchange_rates
Historical fiat currency exchange rates with bid/ask spreads.

#### crypto_rates
Historical cryptocurrency prices with market data (volume, market cap, 24h change).

### Transactions & Wallets

#### wallets
Business balances for fiat and crypto with available/pending/reserved balance tracking.

#### transactions
All financial movements (deposits, withdrawals, exchanges, transfers) with comprehensive status tracking.

#### transaction_statuses
Automatic historical tracking of all transaction status changes.

#### transaction_approvals
Multi-level approval workflow with expiration and IP tracking.

#### exchanges
Currency/crypto exchange operations with rate tracking and provider reference.

#### transfers
Send operations between businesses or to external addresses (crypto/bank accounts).

### 3rd Party Providers

#### payment_providers
Fiat payment/transfer services (Stripe, Wise, PayPal, Revolut) with fee structures.

#### crypto_providers
Cryptocurrency exchange/transfer services (Coinbase, Binance, Kraken, Fireblocks).

#### provider_credentials
Encrypted API keys and secrets per environment (development, staging, production).

#### provider_transactions
Links platform transactions to external provider operations with request/response logging.

#### provider_health_checks
Monitors availability and response times of external providers.

### Platform Administration

#### platform_admins
Super users with elevated privileges and granular permission management.

#### feature_flags
Feature toggles with gradual rollout support, business targeting, and dependency management.

#### business_feature_overrides
Per-business overrides for feature flags.

#### platform_settings
Global configuration (transaction limits, fees, security settings) with change history.

#### data_providers
News, analytics, and market data providers (NewsAPI, Reuters, Bloomberg).

### Audit & Analytics

#### audit_logs
Comprehensive activity logging with actor tracking, IP addresses, and change history.

#### financial_news
Cached financial news articles with sentiment analysis and relevance scoring.

#### financial_analyses
Market analyses, forecasts, and recommendations with accuracy tracking.

#### business_analytics
Per-business usage metrics (transactions, volume, fees, active users).

#### platform_analytics
Platform-wide metrics and statistics for business intelligence.

## Key Features

### Security
- **Password hashing** support (bcrypt/argon2)
- **2FA support** for users and admins
- **Encrypted credentials** for 3rd party APIs
- **IP whitelisting** per business
- **Audit logging** for all sensitive operations
- **Failed login tracking** with account lockout

### Swappable Providers
Each provider type (KYB, exchange rates, payment, crypto, news) is:
- Stored in a registry table with configuration
- Selected per environment or per business
- Tracked in provider_transactions for full audit trail
- Monitored via health checks

### Transaction Lifecycle
1. **Initiated** - Transaction created
2. **Pending Approval** - Awaiting approval (if required)
3. **Approved** - Approved by required number of approvers
4. **Processing** - Sent to 3rd party provider
5. **Completed** - Successfully processed
6. **Failed/Cancelled** - Error or cancellation

### Role-Based Access Control (RBAC)
Pre-configured roles:
- **Business Admin** - Full access to business operations
- **Finance Manager** - Manage financials, approve transactions
- **Approver** - Approve transactions and transfers
- **Accountant** - View-only access to financials
- **Operator** - Initiate transactions
- **Viewer** - Read-only access

### Feature Flags
Control platform features at multiple levels:
- **Global** - Enabled/disabled for all businesses
- **Tier-based** - Target specific business tiers
- **Per-business** - Individual business overrides
- **Gradual rollout** - Percentage-based feature release
- **Dependencies** - Ensure required features are enabled

## Running Migrations

### Prerequisites
- PostgreSQL 12+ (14+ recommended)
- Database created: `CREATE DATABASE vaxen_finance;`

### Apply Migrations
Run migrations in order:

```bash
psql -U postgres -d vaxen_finance -f database/migrations/001_create_types.sql
psql -U postgres -d vaxen_finance -f database/migrations/002_create_identity_tables.sql
psql -U postgres -d vaxen_finance -f database/migrations/003_create_kyb_tables.sql
psql -U postgres -d vaxen_finance -f database/migrations/004_create_currency_tables.sql
psql -U postgres -d vaxen_finance -f database/migrations/005_create_transaction_tables.sql
psql -U postgres -d vaxen_finance -f database/migrations/006_create_provider_tables.sql
psql -U postgres -d vaxen_finance -f database/migrations/007_create_admin_tables.sql
psql -U postgres -d vaxen_finance -f database/migrations/008_create_audit_tables.sql
```

Or use a single command:
```bash
for file in database/migrations/*.sql; do
  psql -U postgres -d vaxen_finance -f "$file"
done
```

### Apply Seeds
Load initial data:

```bash
psql -U postgres -d vaxen_finance -f database/seeds/001_seed_initial_data.sql
```

## Environment-Specific Configuration

### Development
- Mock providers configured in seed data
- All feature flags enabled
- Relaxed security settings

### Staging
- Real provider credentials (test/sandbox mode)
- Feature flags match production
- Production-like security settings

### Production
- Real provider credentials (live mode)
- Feature flags controlled by platform admins
- Strict security settings
- Consider implementing row-level security (RLS)

## Performance Optimization

### Indexes
All necessary indexes are created within each migration file, covering:
- Foreign keys
- Frequently queried columns
- Status fields
- Timestamp fields (for time-based queries)
- GIN indexes for array columns

### Partitioning
Consider partitioning these tables for high-volume scenarios:
- **audit_logs** - Partition by created_at (monthly)
- **transactions** - Partition by created_at (monthly)
- **exchange_rates** - Partition by effective_at (monthly)
- **crypto_rates** - Partition by effective_at (monthly)

### Recommended Extensions
Already enabled:
- `uuid-ossp` - UUID generation
- `pgcrypto` - Encryption functions

Consider adding:
- `pg_stat_statements` - Query performance monitoring
- `timescaledb` - Time-series optimization for rates and analytics

## Swapping Providers

### Adding a New Provider

1. **Insert provider record:**
```sql
INSERT INTO kyb_providers (name, code, status, api_endpoint)
VALUES ('Sumsub', 'sumsub', 'active', 'https://api.sumsub.com');
```

2. **Add encrypted credentials:**
```sql
INSERT INTO provider_credentials (
  provider_type, provider_code, environment, 
  api_key, api_secret, encryption_key_id
)
VALUES (
  'kyb', 'sumsub', 'production',
  pgp_sym_encrypt('your-api-key', 'encryption-key'),
  pgp_sym_encrypt('your-api-secret', 'encryption-key'),
  'kms-key-id'
);
```

3. **Update application configuration** to use the new provider

### Switching Providers
Update the provider_code in your application configuration. All historical data remains linked to the original provider via provider_transactions table.

## Security Best Practices

1. **Credentials**
   - Always encrypt provider credentials
   - Rotate credentials regularly (use rotated_at field)
   - Use different credentials per environment

2. **Access Control**
   - Implement row-level security (RLS) in production
   - Restrict direct database access
   - Use service accounts with minimal permissions

3. **Audit Logging**
   - Log all sensitive operations
   - Include IP addresses and user agents
   - Regularly review audit logs

4. **Data Retention**
   - Implement soft deletes (deleted_at)
   - Archive old audit logs
   - Comply with data retention regulations

## Monitoring & Maintenance

### Regular Tasks
- Monitor provider_health_checks for API availability
- Review audit_logs for suspicious activity
- Check provider_credentials for expiring keys
- Archive old transaction_statuses records
- Generate business_analytics and platform_analytics regularly

### Database Maintenance
```sql
-- Vacuum and analyze regularly
VACUUM ANALYZE;

-- Check table sizes
SELECT 
  schemaname, tablename, 
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Check index usage
SELECT * FROM pg_stat_user_indexes WHERE schemaname = 'public';
```

## Next Steps

1. **Backend Application**
   - Implement Go services for each domain
   - Create repository layer matching this schema
   - Implement provider abstraction interfaces
   - Add API endpoints for business operations

2. **Security Layer**
   - Implement JWT authentication
   - Add middleware for RBAC enforcement
   - Implement rate limiting
   - Add API key management

3. **Integration Layer**
   - Implement KYB provider integrations
   - Implement payment provider integrations
   - Implement crypto exchange integrations
   - Add webhook handling for provider callbacks

4. **Monitoring**
   - Set up database monitoring
   - Implement provider health checks
   - Add transaction monitoring
   - Create alerting for failed transactions

## Support

For issues or questions about the database schema, please contact the development team.

## License

Proprietary - Vaxen Finance Platform
