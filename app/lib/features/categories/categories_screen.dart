import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/category.dart';
import '../../core/providers/categories_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorias'),
        leading: BackButton(onPressed: () => context.go('/')),
      ),
      body: categories.when(
        data: (list) {
          final defaults = list.where((c) => c.isDefault).toList();
          final custom = list.where((c) => !c.isDefault).toList();

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              if (custom.isNotEmpty) ...[
                _SectionHeader(title: 'Personalizadas (${custom.length})'),
                ...custom.map((c) => _CategoryTile(
                      category: c,
                      onEdit: () => _showCategoryForm(context, ref, category: c),
                      onDelete: () => _confirmDelete(context, ref, c),
                    )),
                const SizedBox(height: 12),
              ],
              _SectionHeader(title: 'Padrão (${defaults.length})'),
              ...defaults.map((c) => _CategoryTile(category: c)),
              const SizedBox(height: 80),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryForm(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir categoria'),
        content: Text('Deseja excluir "${category.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(categoriesProvider.notifier).delete(category.id);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _CategoryTile({required this.category, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    try {
      dotColor = Color(int.parse(category.color.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      dotColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: dotColor.withOpacity(0.15),
          child: Text(
            category.name.isNotEmpty ? category.name[0].toUpperCase() : '?',
            style: TextStyle(color: dotColor, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        subtitle: category.isDefault ? const Text('Padrão', style: TextStyle(fontSize: 11)) : null,
        trailing: !category.isDefault
            ? PopupMenuButton<String>(
                onSelected: (v) => v == 'edit' ? onEdit?.call() : onDelete?.call(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'delete', child: Text('Excluir')),
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

void _showCategoryForm(BuildContext context, WidgetRef ref, {Category? category}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CategoryForm(category: category, ref: ref),
  );
}

class _CategoryForm extends StatefulWidget {
  final Category? category;
  final WidgetRef ref;
  const _CategoryForm({this.category, required this.ref});

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _color = '#6366F1';
  bool _saving = false;

  static const _colorOptions = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7',
    '#DDA0DD', '#98D8C8', '#F7DC6F', '#6366F1', '#22C55E',
    '#EF4444', '#F59E0B', '#8B5CF6', '#EC4899', '#14B8A6',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _color = widget.category!.color;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final data = {'name': _nameController.text.trim(), 'icon': '', 'color': _color};

    try {
      if (widget.category != null) {
        await widget.ref.read(categoriesProvider.notifier).update(widget.category!.id, data);
      } else {
        await widget.ref.read(categoriesProvider.notifier).create(data);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.category != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEdit ? 'Editar categoria' : 'Nova categoria',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome da categoria'),
              validator: (v) => (v == null || v.isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 16),
            Text('Cor', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorOptions.map((hex) {
                Color c;
                try {
                  c = Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
                } catch (_) {
                  c = Colors.grey;
                }
                final isSelected = hex == _color;
                return GestureDetector(
                  onTap: () => setState(() => _color = hex),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: isSelected ? Border.all(color: Colors.white, width: 2.5) : null,
                      boxShadow: isSelected ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 6)] : null,
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(isEdit ? 'Salvar alterações' : 'Criar categoria'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
