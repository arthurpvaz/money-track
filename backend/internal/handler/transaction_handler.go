package handler

import (
	"strconv"
	"time"

	"money-track/backend/internal/domain"
	"money-track/backend/internal/repository"
	"money-track/backend/internal/service"

	"github.com/gofiber/fiber/v2"
)

type TransactionHandler struct {
	repo    *repository.TransactionRepository
	service *service.TransactionService
}

func NewTransactionHandler(repo *repository.TransactionRepository, svc *service.TransactionService) *TransactionHandler {
	return &TransactionHandler{repo: repo, service: svc}
}

func (h *TransactionHandler) List(c *fiber.Ctx) error {
	filter := repository.TransactionFilter{
		Month: c.Query("month"),
	}
	if id, err := strconv.ParseUint(c.Query("account_id"), 10, 32); err == nil {
		filter.AccountID = uint(id)
	}
	if id, err := strconv.ParseUint(c.Query("category_id"), 10, 32); err == nil {
		filter.CategoryID = uint(id)
	}

	transactions, err := h.repo.FindAll(filter)
	if err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": err.Error()})
	}
	return c.JSON(transactions)
}

type transactionRequest struct {
	Amount        float64                `json:"amount"`
	Type          domain.TransactionType `json:"type"`
	Date          string                 `json:"date"`
	Description   string                 `json:"description"`
	AccountID     uint                   `json:"account_id"`
	CategoryID    uint                   `json:"category_id"`
	PaymentMethod domain.PaymentMethod   `json:"payment_method"`
}

func (h *TransactionHandler) Create(c *fiber.Ctx) error {
	var req transactionRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid request body"})
	}

	date, err := time.Parse("2006-01-02", req.Date)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid date format, use YYYY-MM-DD"})
	}

	tx := &domain.Transaction{
		Amount:        req.Amount,
		Type:          req.Type,
		Date:          date,
		Description:   req.Description,
		AccountID:     req.AccountID,
		CategoryID:    req.CategoryID,
		PaymentMethod: req.PaymentMethod,
	}

	if err := h.service.Create(tx); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": err.Error()})
	}

	created, _ := h.repo.FindByID(tx.ID)
	return c.Status(fiber.StatusCreated).JSON(created)
}

func (h *TransactionHandler) Update(c *fiber.Ctx) error {
	id, err := strconv.ParseUint(c.Params("id"), 10, 32)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid id"})
	}

	var req transactionRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid request body"})
	}

	date, err := time.Parse("2006-01-02", req.Date)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid date format, use YYYY-MM-DD"})
	}

	tx := &domain.Transaction{
		Amount:        req.Amount,
		Type:          req.Type,
		Date:          date,
		Description:   req.Description,
		AccountID:     req.AccountID,
		CategoryID:    req.CategoryID,
		PaymentMethod: req.PaymentMethod,
	}

	if err := h.service.Update(uint(id), tx); err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": err.Error()})
	}

	updated, _ := h.repo.FindByID(uint(id))
	return c.JSON(updated)
}

func (h *TransactionHandler) Delete(c *fiber.Ctx) error {
	id, err := strconv.ParseUint(c.Params("id"), 10, 32)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "invalid id"})
	}
	if err := h.service.Delete(uint(id)); err != nil {
		return c.Status(fiber.StatusInternalServerError).JSON(fiber.Map{"error": err.Error()})
	}
	return c.SendStatus(fiber.StatusNoContent)
}
