import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/transaction.dart';
import '../../core/providers/accounts_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/transactions_provider.dart';
import '../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final monthStr = DateFormat('yyyy-MM').format(selectedMonth);
    final summary = ref.watch(monthlySummaryProvider(monthStr));
    final transactions = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Money Track'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(monthlySummaryProvider(monthStr));
          ref.invalidate(accountsProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    _MonthSelector(selectedMonth: selectedMonth),
                    const SizedBox(height: 12),
                    summary.when(
                      data: (s) => _SummaryCard(summary: s),
                      loading: () => const _SummaryCardSkeleton(),
                      error: (_, __) => const _SummaryCardSkeleton(),
                    ),
                    const SizedBox(height: 16),
                    _AccountsScroll(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Lançamentos',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => context.push('/transactions'),
                          child: const Text('Ver todos'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            transactions.when(
              data: (list) => list.isEmpty
                  ? const SliverToBoxAdapter(child: _EmptyTransactions())
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                          child: _TransactionTile(transaction: list[i]),
                        ),
                        childCount: list.length > 10 ? 10 : list.length,
                      ),
                    ),
              loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('Erro: $e')),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/transactions/add'),
        icon: const Icon(Icons.add),
        label: const Text('Novo lançamento'),
      ),
      bottomNavigationBar: _BottomNav(),
    );
  }
}

class _MonthSelector extends ConsumerWidget {
  final DateTime selectedMonth;
  const _MonthSelector({required this.selectedMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = DateFormat('MMMM yyyy', 'pt_BR').format(selectedMonth);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => ref.read(selectedMonthProvider.notifier).state =
              DateTime(selectedMonth.year, selectedMonth.month - 1),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: () => ref.read(selectedMonthProvider.notifier).state =
              DateTime(selectedMonth.year, selectedMonth.month + 1),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final MonthlySummary summary;
  const _SummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final isPositive = summary.balance >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Saldo do período',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              currency.format(summary.balance),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isPositive ? AppTheme.incomeColor : AppTheme.expenseColor,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryItem(
                    label: 'Receitas',
                    value: currency.format(summary.totalIncome),
                    color: AppTheme.incomeColor,
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryItem(
                    label: 'Despesas',
                    value: currency.format(summary.totalExpenses),
                    color: AppTheme.expenseColor,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _SummaryItem({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCardSkeleton extends StatelessWidget {
  const _SummaryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 140,
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _AccountsScroll extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    return accounts.when(
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
        return SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final a = list[i];
              return InkWell(
                onTap: () => context.push('/accounts'),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(a.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        currency.format(a.balance),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: a.balance >= 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final isExpense = transaction.isExpense;
    final color = isExpense ? AppTheme.expenseColor : AppTheme.incomeColor;
    final categoryColor = transaction.category?.color;
    final bgColor = categoryColor != null ? _hexColor(categoryColor) : Theme.of(context).colorScheme.primary;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: bgColor.withOpacity(0.15),
          child: Icon(Icons.receipt_long_rounded, color: bgColor, size: 20),
        ),
        title: Text(
          transaction.description.isEmpty ? (transaction.category?.name ?? '') : transaction.description,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${transaction.category?.name ?? ''} · ${DateFormat('dd/MM', 'pt_BR').format(transaction.date)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          '${isExpense ? '-' : '+'}${currency.format(transaction.amount)}',
          style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 14),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
    );
  }

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            'Nenhum lançamento neste mês',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NavigationBar(
      selectedIndex: 0,
      onDestinationSelected: (i) {
        switch (i) {
          case 1:
            context.push('/transactions');
            break;
          case 2:
            context.push('/accounts');
            break;
          case 3:
            context.push('/categories');
            break;
        }
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Início'),
        NavigationDestination(icon: Icon(Icons.list_alt_rounded), label: 'Lançamentos'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Contas'),
        NavigationDestination(icon: Icon(Icons.category_rounded), label: 'Categorias'),
      ],
    );
  }
}
