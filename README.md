# Vaxen Backend

## Overview
Vaxen Backend is a secure and scalable backend application for a finance company. It supports identity management, KYB (Know Your Business) verification, fiat and cryptocurrency exchange rates, and transaction tracking. The backend is designed to be modular, allowing for swappable third-party APIs and providers.

## Features
- Identity and role-based access control (RBAC)
- KYB (Know Your Business) verification
- Fiat and cryptocurrency exchange rate management
- Transaction tracking and logging
- Platform admin controls for enabling/disabling features
- Extensible logging with Sentry integration

## Project Structure
```
backend/
├── api/                # API definitions
├── cmd/
│   └── server/         # HTTP server setup
├── configs/            # Configuration files
├── database/           # Database migrations and seeds
├── internal/
│   ├── biz/            # Business logic layer
│   ├── data/           # Database models and repository layer
│   ├── middleware/     # Middleware for authentication and logging
│   └── service/        # Service layer and provider interfaces
├── pkg/
│   ├── auth/           # Authentication package
│   ├── crypto/         # Cryptographic utilities
│   ├── errors/         # Error handling utilities
│   ├── logger/         # Logging package with Sentry integration
│   └── validator/      # Validation utilities
└── main.go             # Main application entry point
```

## Prerequisites
- Go 1.25.4 or later
- PostgreSQL database

## Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/vaxenglobal/backend.git
   cd backend
   ```

2. Install dependencies:
   ```bash
   go mod tidy
   ```

3. Set up the database:
   - Create a PostgreSQL database.
   - Run the migrations in the `database/migrations` folder:
     ```bash
     psql -U <username> -d <database> -f database/migrations/001_create_types.sql
     psql -U <username> -d <database> -f database/migrations/002_create_identity_tables.sql
     psql -U <username> -d <database> -f database/migrations/003_create_kyb_tables.sql
     psql -U <username> -d <database> -f database/migrations/004_create_currency_tables.sql
     psql -U <username> -d <database> -f database/migrations/005_create_transaction_tables.sql
     ```
   - Seed the database with initial data:
     ```bash
     psql -U <username> -d <database> -f database/seeds/001_seed_initial_data.sql
     ```

4. Configure the application:
   - Update the `configs/config.dev.yaml` file with your environment-specific settings.

5. Run the application:
   ```bash
   go run main.go
   ```

## Environment Variables
- `JWT_SECRET`: Secret key for JWT token generation and validation.
- `SENTRY_DSN`: Sentry DSN for error tracking.
- `DATABASE_URL`: PostgreSQL connection string.

## API Endpoints
### Businesses
- `GET /api/businesses/:id`: Retrieve a business by ID.

## Logging
The application uses `zap` for logging and integrates with Sentry for error tracking. Configure the logging level, format, and output in the `configs/config.dev.yaml` file.

## Testing
Run tests using the following command:
```bash
go test ./...
```

## Contributing
Contributions are welcome! Please submit a pull request or open an issue for any bugs or feature requests.

## License
This project is licensed under the MIT License.

