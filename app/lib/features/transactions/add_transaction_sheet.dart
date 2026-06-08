import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models/account.dart';
import '../../core/models/category.dart';
import '../../core/providers/accounts_provider.dart';
import '../../core/providers/categories_provider.dart';
import '../../core/providers/transactions_provider.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key});

  @override
  ConsumerState<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  String _type = 'expense';
  DateTime _date = DateTime.now();
  Account? _selectedAccount;
  Category? _selectedCategory;
  String _paymentMethod = 'debit';
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccount == null || _selectedCategory == null) return;

    setState(() => _saving = true);

    try {
      await ref.read(transactionsProvider.notifier).create({
        'amount': double.parse(_amountController.text.replaceAll(',', '.')),
        'type': _type,
        'date': DateFormat('yyyy-MM-dd').format(_date),
        'description': _descController.text.trim(),
        'account_id': _selectedAccount!.id,
        'category_id': _selectedCategory!.id,
        'payment_method': _paymentMethod,
      });
      ref.invalidate(accountsProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).asData?.value ?? [];
    final categories = ref.watch(categoriesProvider).asData?.value ?? [];

    _selectedAccount ??= accounts.isNotEmpty ? accounts.first : null;
    _selectedCategory ??= categories.isNotEmpty ? categories.first : null;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.97,
      expand: false,
      builder: (context, scrollController) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      Text('Novo lançamento',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        // Type toggle
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              _TypeButton(label: 'Despesa', value: 'expense', selected: _type, onTap: (v) => setState(() => _type = v)),
                              _TypeButton(label: 'Receita', value: 'income', selected: _type, onTap: (v) => setState(() => _type = v)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Amount
                        TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Valor',
                            prefixText: 'R\$ ',
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Informe o valor';
                            final parsed = double.tryParse(v.replaceAll(',', '.'));
                            if (parsed == null || parsed <= 0) return 'Valor inválido';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Description
                        TextFormField(
                          controller: _descController,
                          decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 12),

                        // Date
                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) setState(() => _date = picked);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Data',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            child: Text(DateFormat('dd/MM/yyyy', 'pt_BR').format(_date)),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Account
                        DropdownButtonFormField<Account>(
                          value: _selectedAccount,
                          decoration: const InputDecoration(labelText: 'Conta'),
                          items: accounts
                              .map((a) => DropdownMenuItem(value: a, child: Text(a.name)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedAccount = v),
                          validator: (v) => v == null ? 'Selecione a conta' : null,
                        ),
                        const SizedBox(height: 12),

                        // Category
                        DropdownButtonFormField<Category>(
                          value: _selectedCategory,
                          decoration: const InputDecoration(labelText: 'Categoria'),
                          items: categories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedCategory = v),
                          validator: (v) => v == null ? 'Selecione a categoria' : null,
                        ),
                        const SizedBox(height: 12),

                        // Payment method (only for expenses)
                        if (_type == 'expense')
                          DropdownButtonFormField<String>(
                            value: _paymentMethod,
                            decoration: const InputDecoration(labelText: 'Forma de pagamento'),
                            items: const [
                              DropdownMenuItem(value: 'debit', child: Text('Débito')),
                              DropdownMenuItem(value: 'credit', child: Text('Crédito')),
                              DropdownMenuItem(value: 'pix', child: Text('Pix')),
                              DropdownMenuItem(value: 'cash', child: Text('Dinheiro')),
                            ],
                            onChanged: (v) => setState(() => _paymentMethod = v!),
                          ),

                        const SizedBox(height: 28),
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Salvar'),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final void Function(String) onTap;

  const _TypeButton({required this.label, required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    final isExpense = value == 'expense';
    final activeColor = isExpense ? const Color(0xFFEF4444) : const Color(0xFF22C55E);

    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
