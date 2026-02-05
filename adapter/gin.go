package adapter

import (
	"net/http"

	"github.com/gin-gonic/gin"
	kgin "github.com/go-kratos/gin"
	"github.com/vaxenglobal/backend/internal/service"
)

func RegisterPublicRoutes(r *gin.Engine, svc *service.PublicService) {
	r.GET("/helloworld/:name", func(c *gin.Context) {
		name := c.Param("name")

		reply, err := svc.Hello(c.Request.Context(), name)
		if err != nil {
			kgin.Error(c, err)
			return
		}

		c.JSON(http.StatusOK, gin.H{
			"message": reply,
		})
	})
}

func RegisterPrivateRoutes(r *gin.Engine, svc *service.BusinessService) {
	r.GET("/secure/ping", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"status": "ok"})
	})
}
