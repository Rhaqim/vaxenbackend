package data

import (
	"time"

	"github.com/google/uuid"
)

// Wallet represents the wallets table
type Wallet struct {
	ID                   uuid.UUID              `db:"id" json:"id"`
	BusinessID           uuid.UUID              `db:"business_id" json:"business_id"`
	WalletType           string                 `db:"wallet_type" json:"wallet_type"`
	CurrencyCode         *string                `db:"currency_code" json:"currency_code,omitempty"`
	AvailableBalance     float64                `db:"available_balance" json:"available_balance"`
	PendingBalance       float64                `db:"pending_balance" json:"pending_balance"`
	ReservedBalance      float64                `db:"reserved_balance" json:"reserved_balance"`
	TotalBalance         float64                `db:"total_balance" json:"total_balance"`
	WalletAddress        *string                `db:"wallet_address" json:"wallet_address,omitempty"`
	WalletTag            *string                `db:"wallet_tag" json:"wallet_tag,omitempty"`
	IsActive             bool                   `db:"is_active" json:"is_active"`
	DailyWithdrawalLimit *float64               `db:"daily_withdrawal_limit" json:"daily_withdrawal_limit,omitempty"`
	DailyWithdrawalUsed  *float64               `db:"daily_withdrawal_used" json:"daily_withdrawal_used,omitempty"`
	LimitResetAt         *time.Time             `db:"limit_reset_at" json:"limit_reset_at,omitempty"`
	Metadata             map[string]interface{} `db:"metadata" json:"metadata"`
	CreatedAt            time.Time              `db:"created_at" json:"created_at"`
	UpdatedAt            time.Time              `db:"updated_at" json:"updated_at"`
	DeletedAt            *time.Time             `db:"deleted_at" json:"deleted_at,omitempty"`
}

// Currency represents the currencies table
type Currency struct {
	ID                  uuid.UUID              `db:"id" json:"id"`
	Code                string                 `db:"code" json:"code"`
	Name                string                 `db:"name" json:"name"`
	Symbol              string                 `db:"symbol" json:"symbol"`
	SupportsFiat        bool                   `db:"supports_fiat" json:"supports_fiat"`
	SupportsCrypto      bool                   `db:"supports_crypto" json:"supports_crypto"`
	UpdateFrequencySecs *int                   `db:"update_frequency_seconds" json:"update_frequency_seconds,omitempty"`
	RateLimitPerMinute  *int                   `db:"rate_limit_per_minute" json:"rate_limit_per_minute,omitempty"`
	RateLimitPerDay     *int                   `db:"rate_limit_per_day" json:"rate_limit_per_day,omitempty"`
	Description         *string                `db:"description" json:"description,omitempty"`
	DocumentationURL    *string                `db:"documentation_url" json:"documentation_url,omitempty"`
	Metadata            map[string]interface{} `db:"metadata" json:"metadata"`
	CreatedAt           time.Time              `db:"created_at" json:"created_at"`
	UpdatedAt           time.Time              `db:"updated_at" json:"updated_at"`
	DeletedAt           *time.Time             `db:"deleted_at" json:"deleted_at,omitempty"`
}

// RateProvider represents the rate_providers table
type RateProvider struct {
	ID                  uuid.UUID  `db:"id" json:"id"`
	BusinessID          uuid.UUID  `db:"business_id" json:"business_id"`
	ProviderID          uuid.UUID  `db:"provider_id" json:"provider_id"`
	ExternalReferenceID *string    `db:"external_reference_id" json:"external_reference_id,omitempty"`
	VerificationType    string     `db:"verification_type" json:"verification_type"`
	Status              string     `db:"status" json:"status"`
	CreatedAt           time.Time  `db:"created_at" json:"created_at"`
	UpdatedAt           time.Time  `db:"updated_at" json:"updated_at"`
	DeletedAt           *time.Time `db:"deleted_at" json:"deleted_at,omitempty"`
}

// KYBVerification represents the kyb_verifications table
type KYBVerification struct {
	ID                uuid.UUID              `db:"id" json:"id"`
	Name              string                 `db:"name" json:"name"`
	Code              string                 `db:"code" json:"code"`
	ProviderType      string                 `db:"provider_type" json:"provider_type"`
	Status            string                 `db:"status" json:"status"`
	APIEndpoint       *string                `db:"api_endpoint" json:"api_endpoint,omitempty"`
	WebhookURL        *string                `db:"webhook_url" json:"webhook_url,omitempty"`
	SupportsDocuments bool                   `db:"supports_documents" json:"supports_documents"`
	SupportsAML       bool                   `db:"supports_aml" json:"supports_aml"`
	Description       *string                `db:"description" json:"description,omitempty"`
	DocumentationURL  *string                `db:"documentation_url" json:"documentation_url,omitempty"`
	Metadata          map[string]interface{} `db:"metadata" json:"metadata"`
	CreatedAt         time.Time              `db:"created_at" json:"created_at"`
	UpdatedAt         time.Time              `db:"updated_at" json:"updated_at"`
	DeletedAt         *time.Time             `db:"deleted_at" json:"deleted_at,omitempty"`
}

// KYBProvider represents the kyb_providers table
type KYBProvider struct {
	ID                     uuid.UUID              `db:"id" json:"id"`
	LegalName              string                 `db:"legal_name" json:"legal_name"`
	TradingName            *string                `db:"trading_name" json:"trading_name,omitempty"`
	RegistrationNumber     string                 `db:"registration_number" json:"registration_number"`
	TaxID                  *string                `db:"tax_id" json:"tax_id,omitempty"`
	CountryOfIncorporation string                 `db:"country_of_incorporation" json:"country_of_incorporation"`
	IncorporationDate      *time.Time             `db:"incorporation_date" json:"incorporation_date,omitempty"`
	BusinessType           *string                `db:"business_type" json:"business_type,omitempty"`
	Industry               *string                `db:"industry" json:"industry,omitempty"`
	Website                *string                `db:"website" json:"website,omitempty"`
	Phone                  *string                `db:"phone" json:"phone,omitempty"`
	Email                  string                 `db:"email" json:"email"`
	RegisteredAddressLine1 string                 `db:"registered_address_line1" json:"registered_address_line1"`
	RegisteredAddressLine2 *string                `db:"registered_address_line2" json:"registered_address_line2,omitempty"`
	RegisteredCity         string                 `db:"registered_city" json:"registered_city"`
	RegisteredState        *string                `db:"registered_state" json:"registered_state,omitempty"`
	RegisteredPostalCode   string                 `db:"registered_postal_code" json:"registered_postal_code"`
	RegisteredCountry      string                 `db:"registered_country" json:"registered_country"`
	KYBStatus              string                 `db:"kyb_status" json:"kyb_status"`
	Tier                   string                 `db:"tier" json:"tier"`
	IPWhitelist            []string               `db:"ip_whitelist" json:"ip_whitelist"`
	TwoFactorRequired      bool                   `db:"two_factor_required" json:"two_factor_required"`
	Metadata               map[string]interface{} `db:"metadata" json:"metadata"`
	Notes                  *string                `db:"notes" json:"notes,omitempty"`
	CreatedAt              time.Time              `db:"created_at" json:"created_at"`
	UpdatedAt              time.Time              `db:"updated_at" json:"updated_at"`
	DeletedAt              *time.Time             `db:"deleted_at" json:"deleted_at,omitempty"`
}

// Business represents the businesses table
type Business struct {
	ID                     uuid.UUID              `db:"id" json:"id"`
	LegalName              string                 `db:"legal_name" json:"legal_name"`
	TradingName            string                 `db:"trading_name" json:"trading_name"`
	RegistrationNumber     string                 `db:"registration_number" json:"registration_number"`
	TaxID                  string                 `db:"tax_id" json:"tax_id"`
	CountryOfIncorporation string                 `db:"country_of_incorporation" json:"country_of_incorporation"`
	IncorporationDate      time.Time              `db:"incorporation_date" json:"incorporation_date"`
	BusinessType           string                 `db:"business_type" json:"business_type"`
	Industry               string                 `db:"industry" json:"industry"`
	Website                string                 `db:"website" json:"website"`
	Phone                  string                 `db:"phone" json:"phone"`
	Email                  string                 `db:"email" json:"email"`
	RegisteredAddressLine1 string                 `db:"registered_address_line1" json:"registered_address_line1"`
	RegisteredAddressLine2 string                 `db:"registered_address_line2" json:"registered_address_line2"`
	RegisteredCity         string                 `db:"registered_city" json:"registered_city"`
	RegisteredState        string                 `db:"registered_state" json:"registered_state"`
	RegisteredPostalCode   string                 `db:"registered_postal_code" json:"registered_postal_code"`
	RegisteredCountry      string                 `db:"registered_country" json:"registered_country"`
	KYBStatus              string                 `db:"kyb_status" json:"kyb_status"`
	Tier                   string                 `db:"tier" json:"tier"`
	IPWhitelist            []string               `db:"ip_whitelist" json:"ip_whitelist"`
	TwoFactorRequired      bool                   `db:"two_factor_required" json:"two_factor_required"`
	Metadata               map[string]interface{} `db:"metadata" json:"metadata"`
	Notes                  string                 `db:"notes" json:"notes"`
	CreatedAt              time.Time              `db:"created_at" json:"created_at"`
	UpdatedAt              time.Time              `db:"updated_at" json:"updated_at"`
	DeletedAt              *time.Time             `db:"deleted_at" json:"deleted_at,omitempty"`
}
