package repository

import (
	"time"

	"money-track/backend/internal/domain"

	"gorm.io/gorm"
)

type TransactionFilter struct {
	Month      string
	AccountID  uint
	CategoryID uint
}

type TransactionRepository struct {
	db *gorm.DB
}

func NewTransactionRepository(db *gorm.DB) *TransactionRepository {
	return &TransactionRepository{db: db}
}

func (r *TransactionRepository) FindAll(filter TransactionFilter) ([]domain.Transaction, error) {
	var transactions []domain.Transaction
	q := r.db.Preload("Account").Preload("Category").Order("date desc, created_at desc")

	if filter.Month != "" {
		start, end, err := monthRange(filter.Month)
		if err == nil {
			q = q.Where("date >= ? AND date < ?", start, end)
		}
	}
	if filter.AccountID > 0 {
		q = q.Where("account_id = ?", filter.AccountID)
	}
	if filter.CategoryID > 0 {
		q = q.Where("category_id = ?", filter.CategoryID)
	}

	err := q.Find(&transactions).Error
	return transactions, err
}

func (r *TransactionRepository) FindByID(id uint) (*domain.Transaction, error) {
	var transaction domain.Transaction
	err := r.db.Preload("Account").Preload("Category").First(&transaction, id).Error
	return &transaction, err
}

func (r *TransactionRepository) Create(transaction *domain.Transaction) error {
	return r.db.Create(transaction).Error
}

func (r *TransactionRepository) Update(transaction *domain.Transaction) error {
	return r.db.Save(transaction).Error
}

func (r *TransactionRepository) Delete(id uint) error {
	return r.db.Delete(&domain.Transaction{}, id).Error
}

type MonthlySummary struct {
	TotalIncome   float64 `json:"total_income"`
	TotalExpenses float64 `json:"total_expenses"`
	Balance       float64 `json:"balance"`
}

func (r *TransactionRepository) GetMonthlySummary(month string) (*MonthlySummary, error) {
	start, end, err := monthRange(month)
	if err != nil {
		return nil, err
	}

	var summary MonthlySummary
	type row struct {
		Type  string
		Total float64
	}
	var rows []row

	r.db.Model(&domain.Transaction{}).
		Select("type, SUM(amount) as total").
		Where("date >= ? AND date < ?", start, end).
		Group("type").
		Scan(&rows)

	for _, row := range rows {
		switch domain.TransactionType(row.Type) {
		case domain.TransactionTypeIncome:
			summary.TotalIncome = row.Total
		case domain.TransactionTypeExpense:
			summary.TotalExpenses = row.Total
		}
	}
	summary.Balance = summary.TotalIncome - summary.TotalExpenses
	return &summary, nil
}

type CategoryTotal struct {
	CategoryID   uint    `json:"category_id"`
	CategoryName string  `json:"category_name"`
	Color        string  `json:"color"`
	Icon         string  `json:"icon"`
	Total        float64 `json:"total"`
}

func (r *TransactionRepository) GetByCategory(month string) ([]CategoryTotal, error) {
	start, end, err := monthRange(month)
	if err != nil {
		return nil, err
	}

	var totals []CategoryTotal
	r.db.Model(&domain.Transaction{}).
		Select("transactions.category_id, categories.name as category_name, categories.color, categories.icon, SUM(transactions.amount) as total").
		Joins("JOIN categories ON categories.id = transactions.category_id").
		Where("transactions.date >= ? AND transactions.date < ?", start, end).
		Where("transactions.type = ?", domain.TransactionTypeExpense).
		Group("transactions.category_id").
		Order("total desc").
		Scan(&totals)

	return totals, nil
}

func monthRange(month string) (time.Time, time.Time, error) {
	start, err := time.Parse("2006-01", month)
	if err != nil {
		return time.Time{}, time.Time{}, err
	}
	end := start.AddDate(0, 1, 0)
	return start, end, nil
}
