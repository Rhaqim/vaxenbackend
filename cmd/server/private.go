package server

import (
	"fmt"

	"github.com/gin-gonic/gin"
	"github.com/go-kratos/kratos/v2/transport/http"
	"github.com/vaxenglobal/backend/adapter"
	"github.com/vaxenglobal/backend/internal/service"
)

func newPrivateHTTPServer(
	port int,
	secret string,
	svc *service.BusinessService,
) *http.Server {

	router := gin.New()
	router.Use(gin.Recovery())

	adapter.RegisterPrivateRoutes(router, svc)

	srv := http.NewServer(
		http.Address(fmt.Sprintf(":%d", port)),
		http.Middleware(
			append(commonMiddleware(), JWTMiddleware(secret))...,
		),
	)

	srv.HandlePrefix("/", router)
	return srv
}
