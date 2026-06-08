package domain

import (
	"time"
)

type AccountType string

const (
	AccountTypeChecking   AccountType = "checking"
	AccountTypeSavings    AccountType = "savings"
	AccountTypeCash       AccountType = "cash"
	AccountTypeInvestment AccountType = "investment"
)

type Account struct {
	ID             uint        `json:"id" gorm:"primaryKey"`
	Name           string      `json:"name" gorm:"not null"`
	Type           AccountType `json:"type" gorm:"not null"`
	Balance        float64     `json:"balance" gorm:"default:0"`
	IncludeInTotal bool        `json:"include_in_total" gorm:"default:true"`
	CreatedAt      time.Time   `json:"created_at"`
	UpdatedAt      time.Time   `json:"updated_at"`
}
