package service

import (
	"context"

	"github.com/google/uuid"
	"github.com/vaxenglobal/backend/internal/biz"
	"github.com/vaxenglobal/backend/internal/data"
)

// BusinessService provides business-related services
type BusinessService struct {
	biz *biz.BusinessService
}

// NewBusinessService creates a new BusinessService
func NewBusinessService(biz *biz.BusinessService) *BusinessService {
	return &BusinessService{biz: biz}
}

// GetBusiness retrieves a business by its ID
func (s *BusinessService) GetBusiness(ctx context.Context, id uuid.UUID) (*data.Business, error) {
	return s.biz.GetBusiness(ctx, id)
}

// CreateBusiness creates a new business
func (s *BusinessService) CreateBusiness(ctx context.Context, business *data.Business) error {
	return s.biz.CreateBusiness(ctx, business)
}

// UpdateBusiness updates an existing business
func (s *BusinessService) UpdateBusiness(ctx context.Context, business *data.Business) error {
	return s.biz.UpdateBusiness(ctx, business)
}

// DeleteBusiness deletes a business by its ID
func (s *BusinessService) DeleteBusiness(ctx context.Context, id uuid.UUID) error {
	return s.biz.DeleteBusiness(ctx, id)
}
