package biz

type PublicService struct{}

func NewPublicService() *PublicService {
	return &PublicService{}
}

// Hello returns a greeting message
func (s *PublicService) Hello(name string) (string, error) {
	return "Hello, " + name + "!", nil
}
