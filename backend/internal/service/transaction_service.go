package service

import (
	"errors"

	"money-track/backend/internal/domain"
	"money-track/backend/internal/repository"
)

type TransactionService struct {
	txRepo      *repository.TransactionRepository
	accountRepo *repository.AccountRepository
}

func NewTransactionService(txRepo *repository.TransactionRepository, accountRepo *repository.AccountRepository) *TransactionService {
	return &TransactionService{txRepo: txRepo, accountRepo: accountRepo}
}

func (s *TransactionService) Create(tx *domain.Transaction) error {
	if tx.Amount <= 0 {
		return errors.New("amount must be positive")
	}

	if err := s.txRepo.Create(tx); err != nil {
		return err
	}

	delta := tx.Amount
	if tx.Type == domain.TransactionTypeExpense {
		delta = -delta
	}

	return s.accountRepo.UpdateBalance(tx.AccountID, delta)
}

func (s *TransactionService) Update(id uint, updated *domain.Transaction) error {
	existing, err := s.txRepo.FindByID(id)
	if err != nil {
		return err
	}

	// reverse old balance effect
	oldDelta := existing.Amount
	if existing.Type == domain.TransactionTypeExpense {
		oldDelta = -oldDelta
	}
	if err := s.accountRepo.UpdateBalance(existing.AccountID, -oldDelta); err != nil {
		return err
	}

	updated.ID = id
	if err := s.txRepo.Update(updated); err != nil {
		return err
	}

	// apply new balance effect
	newDelta := updated.Amount
	if updated.Type == domain.TransactionTypeExpense {
		newDelta = -newDelta
	}
	return s.accountRepo.UpdateBalance(updated.AccountID, newDelta)
}

func (s *TransactionService) Delete(id uint) error {
	existing, err := s.txRepo.FindByID(id)
	if err != nil {
		return err
	}

	delta := existing.Amount
	if existing.Type == domain.TransactionTypeExpense {
		delta = -delta
	}
	if err := s.accountRepo.UpdateBalance(existing.AccountID, -delta); err != nil {
		return err
	}

	return s.txRepo.Delete(id)
}
