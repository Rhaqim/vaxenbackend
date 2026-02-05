package crypto

import (
	"crypto/hmac"
	"crypto/sha256"
	"crypto/sha512"
	"encoding/hex"
	"errors"
)

// HashSHA256 generates a SHA-256 hash of the input string
func HashSHA256(input string) string {
	hash := sha256.New()
	hash.Write([]byte(input))
	return hex.EncodeToString(hash.Sum(nil))
}

// HashSHA512 generates a SHA-512 hash of the input string
func HashSHA512(input string) string {
	hash := sha512.New()
	hash.Write([]byte(input))
	return hex.EncodeToString(hash.Sum(nil))
}

// GenerateHMAC generates an HMAC using SHA-256
func GenerateHMAC(secret, message string) (string, error) {
	if secret == "" || message == "" {
		return "", errors.New("secret and message cannot be empty")
	}
	h := hmac.New(sha256.New, []byte(secret))
	h.Write([]byte(message))
	return hex.EncodeToString(h.Sum(nil)), nil
}
