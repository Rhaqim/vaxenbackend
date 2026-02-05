package logger

import (
	"context"
	"fmt"
	"time"

	"github.com/getsentry/sentry-go"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
)

// Logger wraps zap.Logger with Sentry integration
type Logger struct {
	zap *zap.Logger
}

// Fields represents structured logging fields
type Fields map[string]interface{}

var defaultLogger *Logger

// Init initializes the global logger
func Init(level, format, outputPath string, sentryDSN, environment string) error {
	// Configure zap
	var zapConfig zap.Config
	if format == "json" {
		zapConfig = zap.NewProductionConfig()
	} else {
		zapConfig = zap.NewDevelopmentConfig()
		zapConfig.EncoderConfig.EncodeLevel = zapcore.CapitalColorLevelEncoder
	}

	// Set log level
	switch level {
	case "debug":
		zapConfig.Level = zap.NewAtomicLevelAt(zapcore.DebugLevel)
	case "info":
		zapConfig.Level = zap.NewAtomicLevelAt(zapcore.InfoLevel)
	case "warn":
		zapConfig.Level = zap.NewAtomicLevelAt(zapcore.WarnLevel)
	case "error":
		zapConfig.Level = zap.NewAtomicLevelAt(zapcore.ErrorLevel)
	default:
		zapConfig.Level = zap.NewAtomicLevelAt(zapcore.InfoLevel)
	}

	// Set output paths
	if outputPath != "" {
		zapConfig.OutputPaths = []string{outputPath}
	}

	// Build logger
	zapLogger, err := zapConfig.Build(
		zap.AddCallerSkip(1),
		zap.AddStacktrace(zapcore.ErrorLevel),
	)
	if err != nil {
		return fmt.Errorf("failed to build logger: %w", err)
	}

	// Initialize Sentry if DSN is provided
	if sentryDSN != "" {
		err = sentry.Init(sentry.ClientOptions{
			Dsn:              sentryDSN,
			Environment:      environment,
			TracesSampleRate: 0.1,
			Debug:            level == "debug",
		})
		if err != nil {
			zapLogger.Warn("Failed to initialize Sentry", zap.Error(err))
		}
	}

	defaultLogger = &Logger{zap: zapLogger}
	return nil
}

// Get returns the default logger
func Get() *Logger {
	if defaultLogger == nil {
		// Fallback to a basic logger if not initialized
		zapLogger, _ := zap.NewDevelopment()
		defaultLogger = &Logger{zap: zapLogger}
	}
	return defaultLogger
}

// WithContext creates a logger with context values
func (l *Logger) WithContext(ctx context.Context) *Logger {
	// Extract common context values
	fields := make([]zap.Field, 0)
	
	if requestID := ctx.Value("request_id"); requestID != nil {
		fields = append(fields, zap.String("request_id", requestID.(string)))
	}
	if userID := ctx.Value("user_id"); userID != nil {
		fields = append(fields, zap.String("user_id", userID.(string)))
	}
	if businessID := ctx.Value("business_id"); businessID != nil {
		fields = append(fields, zap.String("business_id", businessID.(string)))
	}

	return &Logger{zap: l.zap.With(fields...)}
}

// WithFields adds fields to the logger
func (l *Logger) WithFields(fields Fields) *Logger {
	zapFields := make([]zap.Field, 0, len(fields))
	for k, v := range fields {
		zapFields = append(zapFields, zap.Any(k, v))
	}
	return &Logger{zap: l.zap.With(zapFields...)}
}

// Debug logs a debug message
func (l *Logger) Debug(msg string, fields ...Fields) {
	l.zap.Debug(msg, l.fieldsToZap(fields...)...)
}

// Info logs an info message
func (l *Logger) Info(msg string, fields ...Fields) {
	l.zap.Info(msg, l.fieldsToZap(fields...)...)
}

// Warn logs a warning message
func (l *Logger) Warn(msg string, fields ...Fields) {
	l.zap.Warn(msg, l.fieldsToZap(fields...)...)
}

// Error logs an error message and sends to Sentry
func (l *Logger) Error(msg string, err error, fields ...Fields) {
	zapFields := l.fieldsToZap(fields...)
	zapFields = append(zapFields, zap.Error(err))
	l.zap.Error(msg, zapFields...)

	// Send to Sentry
	if sentry.CurrentHub().Client() != nil {
		sentry.WithScope(func(scope *sentry.Scope) {
			for _, f := range fields {
				for k, v := range f {
					scope.SetExtra(k, v)
				}
			}
			sentry.CaptureException(err)
		})
	}
}

// Fatal logs a fatal message and exits
func (l *Logger) Fatal(msg string, err error, fields ...Fields) {
	zapFields := l.fieldsToZap(fields...)
	zapFields = append(zapFields, zap.Error(err))
	l.zap.Fatal(msg, zapFields...)
}

// Sync flushes any buffered log entries
func (l *Logger) Sync() error {
	if sentry.CurrentHub().Client() != nil {
		sentry.Flush(2 * time.Second)
	}
	return l.zap.Sync()
}

// fieldsToZap converts Fields to zap.Field slice
func (l *Logger) fieldsToZap(fields ...Fields) []zap.Field {
	var zapFields []zap.Field
	for _, f := range fields {
		for k, v := range f {
			zapFields = append(zapFields, zap.Any(k, v))
		}
	}
	return zapFields
}

// Package-level convenience functions

// Debug logs a debug message using the default logger
func Debug(msg string, fields ...Fields) {
	Get().Debug(msg, fields...)
}

// Info logs an info message using the default logger
func Info(msg string, fields ...Fields) {
	Get().Info(msg, fields...)
}

// Warn logs a warning message using the default logger
func Warn(msg string, fields ...Fields) {
	Get().Warn(msg, fields...)
}

// Error logs an error message using the default logger
func Error(msg string, err error, fields ...Fields) {
	Get().Error(msg, err, fields...)
}

// Fatal logs a fatal message using the default logger
func Fatal(msg string, err error, fields ...Fields) {
	Get().Fatal(msg, err, fields...)
}

// Sync flushes log buffers
func Sync() error {
	return Get().Sync()
}
