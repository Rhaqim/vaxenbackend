package server

import (
	"fmt"

	"github.com/gin-gonic/gin"
	"github.com/go-kratos/kratos/v2/transport/http"
	"github.com/vaxenglobal/backend/adapter"
	"github.com/vaxenglobal/backend/internal/service"
)

func newPublicHTTPServer(
	port int,
	svc *service.PublicService,
) *http.Server {

	router := gin.New()
	router.Use(gin.Recovery())

	adapter.RegisterPublicRoutes(router, svc)

	srv := http.NewServer(
		http.Address(fmt.Sprintf(":%d", port)),
		http.Middleware(commonMiddleware()...),
	)

	srv.HandlePrefix("/", router)
	return srv
}
