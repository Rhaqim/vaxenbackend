package data

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
)

// BusinessRepository handles database operations for businesses
type BusinessRepository struct {
	db *sqlx.DB
}

// NewBusinessRepository creates a new instance of BusinessRepository
func NewBusinessRepository(db *sqlx.DB) *BusinessRepository {
	return &BusinessRepository{db: db}
}

// GetBusinessByID retrieves a business by its ID
func (r *BusinessRepository) GetBusinessByID(ctx context.Context, id uuid.UUID) (*Business, error) {
	var business Business
	err := r.db.GetContext(ctx, &business, "SELECT * FROM businesses WHERE id = $1", id)
	if err != nil {
		return nil, err
	}
	return &business, nil
}

// CreateBusiness inserts a new business into the database
func (r *BusinessRepository) CreateBusiness(ctx context.Context, business *Business) error {
	query := `
		INSERT INTO businesses (
			id, legal_name, trading_name, registration_number, tax_id, country_of_incorporation,
			incorporation_date, business_type, industry, website, phone, email,
			registered_address_line1, registered_address_line2, registered_city, registered_state,
			registered_postal_code, registered_country, kyb_status, tier, ip_whitelist,
			two_factor_required, metadata, notes, created_at, updated_at
		) VALUES (
			:id, :legal_name, :trading_name, :registration_number, :tax_id, :country_of_incorporation,
			:incorporation_date, :business_type, :industry, :website, :phone, :email,
			:registered_address_line1, :registered_address_line2, :registered_city, :registered_state,
			:registered_postal_code, :registered_country, :kyb_status, :tier, :ip_whitelist,
			:two_factor_required, :metadata, :notes, :created_at, :updated_at
		)
	`
	_, err := r.db.NamedExecContext(ctx, query, business)
	if err != nil {
		return err
	}
	return nil
}

// UpdateBusiness updates an existing business in the database
func (r *BusinessRepository) UpdateBusiness(ctx context.Context, business *Business) error {
	query := `
		UPDATE businesses
		SET
			legal_name = :legal_name,
			trading_name = :trading_name,
			registration_number = :registration_number,
			tax_id = :tax_id,
			country_of_incorporation = :country_of_incorporation,
			incorporation_date = :incorporation_date,
			business_type = :business_type,
			industry = :industry,
			website = :website,
			phone = :phone,
			email = :email,
			registered_address_line1 = :registered_address_line1,
			registered_address_line2 = :registered_address_line2,
			registered_city = :registered_city,
			registered_state = :registered_state,
			registered_postal_code = :registered_postal_code,
			registered_country = :registered_country,
			kyb_status = :kyb_status,
			tier = :tier,
			ip_whitelist = :ip_whitelist,
			two_factor_required = :two_factor_required,
			metadata = :metadata,
			notes = :notes,
			updated_at = :updated_at
		WHERE id = :id
	`
	_, err := r.db.NamedExecContext(ctx, query, business)
	if err != nil {
		return err
	}
	return nil
}

// DeleteBusiness deletes a business by its ID
func (r *BusinessRepository) DeleteBusiness(ctx context.Context, id uuid.UUID) error {
	query := "DELETE FROM businesses WHERE id = $1"
	result, err := r.db.ExecContext(ctx, query, id)
	if err != nil {
		return err
	}

	numRows, err := result.RowsAffected()
	if err != nil {
		return err
	}

	if numRows == 0 {
		return errors.New("no rows affected")
	}

	return nil
}
