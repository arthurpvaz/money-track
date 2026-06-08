package database

import (
	"log"
	"os"

	"money-track/backend/internal/domain"

	"gorm.io/driver/sqlite"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

func Init() *gorm.DB {
	dbPath := os.Getenv("DB_PATH")
	if dbPath == "" {
		dbPath = "money-track.db"
	}

	db, err := gorm.Open(sqlite.Open(dbPath), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Warn),
	})
	if err != nil {
		log.Fatalf("failed to connect to database: %v", err)
	}

	if err := db.AutoMigrate(
		&domain.Account{},
		&domain.Category{},
		&domain.Transaction{},
	); err != nil {
		log.Fatalf("failed to migrate database: %v", err)
	}

	seedDefaultCategories(db)

	return db
}

func seedDefaultCategories(db *gorm.DB) {
	var count int64
	db.Model(&domain.Category{}).Where("is_default = ?", true).Count(&count)
	if count > 0 {
		return
	}

	defaults := []domain.Category{
		{Name: "Alimentação", Icon: "restaurant", Color: "#FF6B6B", IsDefault: true},
		{Name: "Transporte", Icon: "directions_car", Color: "#4ECDC4", IsDefault: true},
		{Name: "Saúde", Icon: "favorite", Color: "#45B7D1", IsDefault: true},
		{Name: "Lazer", Icon: "sports_esports", Color: "#96CEB4", IsDefault: true},
		{Name: "Moradia", Icon: "home", Color: "#FFEAA7", IsDefault: true},
		{Name: "Educação", Icon: "school", Color: "#DDA0DD", IsDefault: true},
		{Name: "Vestuário", Icon: "checkroom", Color: "#98D8C8", IsDefault: true},
		{Name: "Serviços", Icon: "build", Color: "#F7DC6F", IsDefault: true},
		{Name: "Outros", Icon: "category", Color: "#BDC3C7", IsDefault: true},
		{Name: "Salário", Icon: "payments", Color: "#2ECC71", IsDefault: true},
		{Name: "Freelance", Icon: "work", Color: "#27AE60", IsDefault: true},
		{Name: "Outras receitas", Icon: "add_circle", Color: "#1ABC9C", IsDefault: true},
	}

	db.Create(&defaults)
}
