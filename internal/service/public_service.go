package service

import (
	"context"

	"github.com/vaxenglobal/backend/internal/biz"
)

type PublicService struct {
	biz *biz.PublicService
}

func NewPublicService(biz *biz.PublicService) *PublicService {
	return &PublicService{biz: biz}
}

// Hello returns a greeting message
func (s *PublicService) Hello(ctx context.Context, name string) (string, error) {
	return s.biz.Hello(name)
}
