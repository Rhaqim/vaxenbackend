package main

import (
	"log"

	"github.com/vaxenglobal/backend/cmd/server"
	"github.com/vaxenglobal/backend/configs"
	"github.com/vaxenglobal/backend/internal/data"
	"github.com/vaxenglobal/backend/pkg/logger"
)

func main() {
	// Load configuration
	configPath := "configs/config.dev.yaml"
	config, err := configs.Load(configPath)
	if err != nil {
		log.Fatalf("Failed to load configuration: %v", err)
	}

	// Initialize logger
	err = logger.Init(
		config.Logging.Level,
		config.Logging.Format,
		config.Logging.OutputPath,
		config.Sentry.DSN,
		config.Sentry.Environment,
	)
	if err != nil {
		log.Fatalf("Failed to initialize logger: %v", err)
	}

	// Connect to database
	err = data.ConnectDatabase(config.Database.DSN())
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer data.CloseDatabase()

	// Start HTTP server
	r := server.NewApp(config.JWT.SecretKey, data.DB)
	if err := r.Run(); err != nil {
		log.Fatalf("Failed to start HTTP server: %v", err)
	}
}
