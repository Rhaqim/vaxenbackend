package server

import (
	"github.com/go-kratos/kratos/v2"
	"github.com/jmoiron/sqlx"
	"github.com/vaxenglobal/backend/internal/biz"
	"github.com/vaxenglobal/backend/internal/data"
	"github.com/vaxenglobal/backend/internal/service"
)

type VaxenApp struct {
	*kratos.App
}

func NewApp(secret string, db *sqlx.DB) VaxenApp {
	repo := data.NewBusinessRepository(db)
	bizService := biz.NewBusinessService(repo)
	businessService := service.NewBusinessService(bizService)

	publicService := service.NewPublicService(biz.NewPublicService())

	publicSrv := newPublicHTTPServer(8080, publicService)
	privateSrv := newPrivateHTTPServer(8081, secret, businessService)

	app := kratos.New(
		kratos.Name("VaxenBackend"),
		kratos.Version("v1.0.0"),
		kratos.Server(
			publicSrv,
			privateSrv,
		),
	)

	return VaxenApp{App: app}
}
