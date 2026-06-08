package main

import (
	"log"
	"os"

	"money-track/backend/internal/handler"
	"money-track/backend/internal/repository"
	"money-track/backend/internal/service"
	"money-track/backend/pkg/auth"
	"money-track/backend/pkg/database"

	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/fiber/v2/middleware/cors"
	"github.com/gofiber/fiber/v2/middleware/logger"
	"github.com/gofiber/fiber/v2/middleware/recover"
	"github.com/joho/godotenv"
)

func main() {
	if err := godotenv.Load(); err != nil {
		log.Println("no .env file found, using environment variables")
	}
	auth.Init()
	db := database.Init()

	// repositories
	accountRepo := repository.NewAccountRepository(db)
	categoryRepo := repository.NewCategoryRepository(db)
	txRepo := repository.NewTransactionRepository(db)

	// services
	txService := service.NewTransactionService(txRepo, accountRepo)

	// handlers
	authHandler := handler.NewAuthHandler()
	accountHandler := handler.NewAccountHandler(accountRepo)
	categoryHandler := handler.NewCategoryHandler(categoryRepo)
	txHandler := handler.NewTransactionHandler(txRepo, txService)
	reportHandler := handler.NewReportHandler(txRepo)

	app := fiber.New(fiber.Config{
		ErrorHandler: func(c *fiber.Ctx, err error) error {
			return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": err.Error()})
		},
	})

	app.Use(recover.New())
	app.Use(logger.New())
	app.Use(cors.New(cors.Config{
		AllowOrigins: "*",
		AllowHeaders: "Origin, Content-Type, Accept, Authorization",
		AllowMethods: "GET, POST, PUT, DELETE, OPTIONS",
	}))

	api := app.Group("/api/v1")

	// public
	api.Post("/auth/login", authHandler.Login)

	// protected
	protected := api.Group("", auth.Middleware())

	protected.Get("/accounts", accountHandler.List)
	protected.Post("/accounts", accountHandler.Create)
	protected.Put("/accounts/:id", accountHandler.Update)
	protected.Delete("/accounts/:id", accountHandler.Delete)

	protected.Get("/categories", categoryHandler.List)
	protected.Post("/categories", categoryHandler.Create)
	protected.Put("/categories/:id", categoryHandler.Update)
	protected.Delete("/categories/:id", categoryHandler.Delete)

	protected.Get("/transactions", txHandler.List)
	protected.Post("/transactions", txHandler.Create)
	protected.Put("/transactions/:id", txHandler.Update)
	protected.Delete("/transactions/:id", txHandler.Delete)

	protected.Get("/reports/monthly", reportHandler.Monthly)
	protected.Get("/reports/by-category", reportHandler.ByCategory)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Printf("Server starting on :%s", port)
	if err := app.Listen(":" + port); err != nil {
		log.Fatalf("failed to start server: %v", err)
	}
}
