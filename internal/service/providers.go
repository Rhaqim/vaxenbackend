package service

// RateProvider defines the interface for exchange rate providers
type RateProvider interface {
	FetchCryptoRates() (map[string]float64, error)
	FetchExchangeRates() (map[string]float64, error)
}

// KYBProvider defines the interface for KYB verification providers
type KYBProvider interface {
	GetVerificationStatus(referenceID string) (string, error)
	VerifyBusiness(businessID string, data map[string]interface{}) (string, error)
}
