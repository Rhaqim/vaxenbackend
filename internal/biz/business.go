package biz

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/vaxenglobal/backend/internal/data"
)

// BusinessService handles business logic for businesses
type BusinessService struct {
	repo *data.BusinessRepository
}

// NewBusinessService creates a new instance of BusinessService
func NewBusinessService(repo *data.BusinessRepository) *BusinessService {
	return &BusinessService{repo: repo}
}

// GetBusiness retrieves a business by its ID
func (s *BusinessService) GetBusiness(ctx context.Context, id uuid.UUID) (*data.Business, error) {
	return s.repo.GetBusinessByID(ctx, id)
}

// CreateBusiness creates a new business
func (s *BusinessService) CreateBusiness(ctx context.Context, business *data.Business) error {
	// Add any business logic here (e.g., validation, default values)
	if business.LegalName == "" {
		return errors.New("legal name is required")
	}
	return s.repo.CreateBusiness(ctx, business)
}

// UpdateBusiness updates an existing business
func (s *BusinessService) UpdateBusiness(ctx context.Context, business *data.Business) error {
	// Add any business logic here (e.g., validation, permissions)
	if business.ID == uuid.Nil {
		return errors.New("business ID is required")
	}
	return s.repo.UpdateBusiness(ctx, business)
}

// DeleteBusiness deletes a business by its ID
func (s *BusinessService) DeleteBusiness(ctx context.Context, id uuid.UUID) error {
	// Add any business logic here (e.g., check dependencies, permissions)
	return s.repo.DeleteBusiness(ctx, id)
}
