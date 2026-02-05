package middleware

import (
	"context"
	"errors"
	"net/http"

	"github.com/vaxenglobal/backend/pkg/auth"
	"github.com/vaxenglobal/backend/pkg/logger"

	"github.com/go-kratos/kratos/v2/middleware"
)

// LoggingMiddleware logs incoming requests and responses
func LoggingMiddleware() middleware.Middleware {
	return func(handler middleware.Handler) middleware.Handler {
		return func(ctx context.Context, req interface{}) (interface{}, error) {
			httpCtx, ok := ctx.Value(http.ServerContextKey).(*http.Request)
			if ok {
				logger.Info("Incoming request", logger.Fields{
					"method": httpCtx.Method,
					"path":   httpCtx.URL.Path,
					"ip":     httpCtx.RemoteAddr,
				})
			}

			resp, err := handler(ctx, req)

			if ok {
				logger.Info("Response sent", logger.Fields{
					"status": httpCtx.Response.Status,
					"path":   httpCtx.URL.Path,
				})
			}

			return resp, err
		}
	}
}

// AuthMiddleware validates the JWT token and sets the user context
func AuthMiddleware(secretKey string) middleware.Middleware {
	return func(handler middleware.Handler) middleware.Handler {
		return func(ctx context.Context, req interface{}) (interface{}, error) {
			httpCtx, ok := ctx.Value(http.ServerContextKey).(*http.Request)
			if !ok {
				return nil, errors.New("missing request")
			}

			w, ok := ctx.Value("responseWriter").(http.ResponseWriter)
			if !ok {
				return nil, errors.New("missing response writer")
			}

			tokenString := httpCtx.Header.Get("Authorization")
			if tokenString == "" {
				w.WriteHeader(http.StatusUnauthorized)
				w.Write([]byte(`{"error": "missing token"}`))
				return nil, nil
			}

			tokenString = tokenString[len("Bearer "):] // Remove "Bearer " prefix
			claims, err := auth.ValidateToken(secretKey, tokenString)
			if err != nil {
				w.WriteHeader(http.StatusUnauthorized)
				w.Write([]byte(`{"error": "invalid token"}`))
				return nil, nil
			}

			// Set user context
			ctx = context.WithValue(ctx, "userID", claims.UserID)
			ctx = context.WithValue(ctx, "role", claims.Role)
			ctx = context.WithValue(ctx, "businessID", claims.BusinessID)

			return handler(ctx, req)
		}
	}
}
