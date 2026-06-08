package repository

import (
	"money-track/backend/internal/domain"

	"gorm.io/gorm"
)

type AccountRepository struct {
	db *gorm.DB
}

func NewAccountRepository(db *gorm.DB) *AccountRepository {
	return &AccountRepository{db: db}
}

func (r *AccountRepository) FindAll() ([]domain.Account, error) {
	var accounts []domain.Account
	err := r.db.Order("name").Find(&accounts).Error
	return accounts, err
}

func (r *AccountRepository) FindByID(id uint) (*domain.Account, error) {
	var account domain.Account
	err := r.db.First(&account, id).Error
	return &account, err
}

func (r *AccountRepository) Create(account *domain.Account) error {
	return r.db.Create(account).Error
}

func (r *AccountRepository) Update(account *domain.Account) error {
	return r.db.Save(account).Error
}

func (r *AccountRepository) Delete(id uint) error {
	return r.db.Delete(&domain.Account{}, id).Error
}

func (r *AccountRepository) UpdateBalance(id uint, delta float64) error {
	return r.db.Model(&domain.Account{}).Where("id = ?", id).
		UpdateColumn("balance", gorm.Expr("balance + ?", delta)).Error
}
