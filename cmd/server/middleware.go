package server

import (
	"context"
	"fmt"

	"github.com/go-kratos/kratos/v2/errors"
	"github.com/go-kratos/kratos/v2/middleware"
	"github.com/go-kratos/kratos/v2/middleware/recovery"
	"github.com/go-kratos/kratos/v2/transport"
)

// RecoveryMiddleware handles panics and recovers gracefully.
func RecoveryMiddleware() middleware.Middleware {
	return recovery.Recovery()
}

// CustomMiddleware logs the operation name for each request.
func CustomMiddleware() middleware.Middleware {
	return func(handler middleware.Handler) middleware.Handler {
		return func(ctx context.Context, req interface{}) (reply interface{}, err error) {
			if tr, ok := transport.FromServerContext(ctx); ok {
				fmt.Println("operation:", tr.Operation())
			}
			return handler(ctx, req)
		}
	}
}

// JWTMiddleware validates JWT tokens using the provided secret key.
// func JWTMiddleware(secretKey string) middleware.Middleware {
// 	return kjwt.Server(func(token *jwt.Token) (any, error) {
// 		return []byte(secretKey), nil
// 	})
// }

func JWTMiddleware(secret string) middleware.Middleware {
	return func(next middleware.Handler) middleware.Handler {
		return func(ctx context.Context, req any) (any, error) {
			tr, ok := transport.FromServerContext(ctx)
			if !ok {
				return next(ctx, req)
			}

			// Example: extract Authorization header
			auth := tr.RequestHeader().Get("Authorization")
			if auth == "" {
				return nil, errors.Unauthorized("NO_TOKEN", "missing token")
			}

			// TODO: validate JWT properly

			return next(ctx, req)
		}
	}
}

func commonMiddleware() []middleware.Middleware {
	return []middleware.Middleware{
		recovery.Recovery(),
		// middleware.Timeout(3 * time.Second),
	}
}
