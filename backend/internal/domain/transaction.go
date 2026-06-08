package domain

import "time"

type TransactionType string
type PaymentMethod string

const (
	TransactionTypeIncome  TransactionType = "income"
	TransactionTypeExpense TransactionType = "expense"

	PaymentMethodDebit  PaymentMethod = "debit"
	PaymentMethodCredit PaymentMethod = "credit"
	PaymentMethodPix    PaymentMethod = "pix"
	PaymentMethodCash   PaymentMethod = "cash"
)

type Transaction struct {
	ID            uint            `json:"id" gorm:"primaryKey"`
	Amount        float64         `json:"amount" gorm:"not null"`
	Type          TransactionType `json:"type" gorm:"not null"`
	Date          time.Time       `json:"date" gorm:"not null"`
	Description   string          `json:"description"`
	AccountID     uint            `json:"account_id" gorm:"not null"`
	Account       Account         `json:"account" gorm:"foreignKey:AccountID"`
	CategoryID    uint            `json:"category_id" gorm:"not null"`
	Category      Category        `json:"category" gorm:"foreignKey:CategoryID"`
	PaymentMethod PaymentMethod   `json:"payment_method"`
	CreatedAt     time.Time       `json:"created_at"`
	UpdatedAt     time.Time       `json:"updated_at"`
}
