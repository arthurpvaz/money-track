package handler

import (
	"money-track/backend/internal/repository"

	"github.com/gofiber/fiber/v2"
)

type ReportHandler struct {
	txRepo *repository.TransactionRepository
}

func NewReportHandler(txRepo *repository.TransactionRepository) *ReportHandler {
	return &ReportHandler{txRepo: txRepo}
}

func (h *ReportHandler) Monthly(c *fiber.Ctx) error {
	month := c.Query("month")
	if month == "" {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "month parameter required (YYYY-MM)"})
	}

	summary, err := h.txRepo.GetMonthlySummary(month)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": err.Error()})
	}
	return c.JSON(summary)
}

func (h *ReportHandler) ByCategory(c *fiber.Ctx) error {
	month := c.Query("month")
	if month == "" {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": "month parameter required (YYYY-MM)"})
	}

	totals, err := h.txRepo.GetByCategory(month)
	if err != nil {
		return c.Status(fiber.StatusBadRequest).JSON(fiber.Map{"error": err.Error()})
	}
	return c.JSON(totals)
}
