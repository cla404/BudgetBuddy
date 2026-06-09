import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/category_utils.dart';
import '../../domain/entities/expense.dart';
import '../providers/expenses_notifier.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key, this.expense});

  final Expense? expense;

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  bool get isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(expensesNotifierProvider.notifier).loadCategories());

    if (widget.expense != null) {
      final e = widget.expense!;
      _amountController.text = e.amount.toString();
      _descriptionController.text = e.description ?? '';
      _selectedCategoryId = e.categoryId;
      _selectedDate = e.expenseDate;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) {
      if (_selectedCategoryId == null) {
        AppSnackbar.warning(
          context,
          title: 'Category required',
          message: 'Please select a category before saving.',
        );
      }
      return;
    }

    final amount = double.parse(_amountController.text);
    final description = _descriptionController.text.trim();

    bool success;
    if (isEditing) {
      success = await ref.read(expensesNotifierProvider.notifier).updateExpense(
            UpdateExpenseParams(
              id: widget.expense!.id,
              categoryId: _selectedCategoryId,
              amount: amount,
              description: description.isEmpty ? '' : description,
              expenseDate: _selectedDate,
            ),
          );
    } else {
      success = await ref.read(expensesNotifierProvider.notifier).createExpense(
            CreateExpenseParams(
              categoryId: _selectedCategoryId!,
              amount: amount,
              description: description.isEmpty ? null : description,
              expenseDate: _selectedDate,
            ),
          );
    }

    if (success && mounted) {
      AppSnackbar.success(
        context,
        title: isEditing ? 'Expense updated' : 'Expense saved',
        message: isEditing
            ? 'Your expense has been updated successfully.'
            : 'Your expense has been added successfully.',
      );
      context.pop();
    } else if (mounted) {
      final error = ref.read(expensesNotifierProvider).error;
      if (error != null) {
        AppSnackbar.failure(
          context,
          title: 'Something went wrong',
          message: error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expensesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _amountController,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
                hintText: '0.00',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter amount';
                if (double.tryParse(v) == null || double.parse(v) <= 0) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Category',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: state.categories.map((category) {
                final selected = _selectedCategoryId == category.id;
                final color = categoryColor(category.color);

                return FilterChip(
                  selected: selected,
                  showCheckmark: false,
                  label: Text(category.name),
                  avatar: Icon(
                    categoryIcon(category.icon),
                    size: 18,
                    color: selected ? Colors.white : color,
                  ),
                  selectedColor: color,
                  backgroundColor: color.withValues(alpha: 0.12),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : color,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(color: color.withValues(alpha: 0.3)),
                  onSelected: (_) => setState(() => _selectedCategoryId = category.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What was this for? (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                child: Text(
                  DateFormat('EEEE, MMM d, yyyy').format(_selectedDate),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: state.isLoadingToday ? null : _submit,
              child: state.isLoadingToday
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(isEditing ? 'Update Expense' : 'Save Expense'),
            ),
          ],
        ),
      ),
    );
  }
}
