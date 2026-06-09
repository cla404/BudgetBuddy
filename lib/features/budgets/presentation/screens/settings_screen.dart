import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_notifier.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../expenses/presentation/providers/expenses_notifier.dart';
import '../../domain/entities/budget.dart';
import '../providers/budgets_notifier.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _amountController = TextEditingController();
  final _budgetFormKey = GlobalKey();
  String? _selectedCategoryId;
  BudgetPeriod _selectedPeriod = BudgetPeriod.monthly;
  String? _editingBudgetId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(budgetsNotifierProvider.notifier).loadBudgets();
      ref.read(expensesNotifierProvider.notifier).loadCategories();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _clearBudgetForm() {
    _amountController.clear();
    setState(() {
      _selectedCategoryId = null;
      _selectedPeriod = BudgetPeriod.monthly;
      _editingBudgetId = null;
    });
  }

  void _startEditingBudget(Budget budget) {
    setState(() {
      _editingBudgetId = budget.id;
      _amountController.text = budget.amount.toStringAsFixed(2);
      _selectedCategoryId = budget.categoryId;
      _selectedPeriod = budget.period;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final context = _budgetFormKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _saveBudget() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      AppSnackbar.warning(
        context,
        title: 'Invalid amount',
        message: 'Enter a valid budget amount greater than zero.',
      );
      return;
    }

    final notifier = ref.read(budgetsNotifierProvider.notifier);
    final isEditing = _editingBudgetId != null;

    final success = isEditing
        ? await notifier.updateBudget(
            UpdateBudgetParams(
              id: _editingBudgetId!,
              categoryId: _selectedCategoryId,
              amount: amount,
              period: _selectedPeriod,
              startDate: DateTime.now(),
            ),
          )
        : await notifier.setBudget(
            SetBudgetParams(
              categoryId: _selectedCategoryId,
              amount: amount,
              period: _selectedPeriod,
              startDate: DateTime.now(),
            ),
          );

    if (success && mounted) {
      _clearBudgetForm();
      AppSnackbar.success(
        context,
        title: isEditing ? 'Budget updated' : 'Budget saved',
        message: isEditing
            ? 'Your budget has been updated successfully.'
            : 'Your budget has been saved successfully.',
      );
    } else if (mounted) {
      final error = ref.read(budgetsNotifierProvider).error;
      if (error != null) {
        AppSnackbar.failure(
          context,
          title: isEditing ? 'Could not update budget' : 'Could not save budget',
          message: error,
        );
      }
    }
  }

  Future<void> _confirmDeleteBudget(Budget budget) async {
    final label = budget.category?.name ?? 'Overall';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete budget?'),
        content: Text('Remove the $label ${budget.period.name} budget of \$${budget.amount.toStringAsFixed(2)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    if (_editingBudgetId == budget.id) {
      _clearBudgetForm();
    }

    final success = await ref.read(budgetsNotifierProvider.notifier).deleteBudget(budget.id);
    if (success && mounted) {
      AppSnackbar.success(
        context,
        title: 'Budget deleted',
        message: 'The budget has been removed.',
      );
    } else if (mounted) {
      final error = ref.read(budgetsNotifierProvider).error;
      if (error != null) {
        AppSnackbar.failure(
          context,
          title: 'Could not delete budget',
          message: error,
        );
      }
    }
  }

  Future<void> _logout() async {
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final budgetsState = ref.watch(budgetsNotifierProvider);
    final categoriesState = ref.watch(expensesNotifierProvider);
    final themeMode = ref.watch(themeNotifierProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      children: [
        if (authState.user != null)
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      authState.user!.name.isNotEmpty
                          ? authState.user!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authState.user!.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        authState.user!.email,
                        style: TextStyle(color: context.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Appearance'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Theme',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_rounded, size: 18),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selected) {
                  ref.read(themeNotifierProvider.notifier).setThemeMode(selected.first);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: _editingBudgetId == null ? 'Set Budget' : 'Edit Budget',
          actionLabel: _editingBudgetId == null ? null : 'Cancel',
          onAction: _editingBudgetId == null ? null : _clearBudgetForm,
        ),
        AppCard(
          key: _budgetFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Budget Amount',
                  prefixText: '\$ ',
                  hintText: '0.00',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                key: ValueKey('budget-cat-$_selectedCategoryId-$_editingBudgetId'),
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  hintText: 'Overall (all categories)',
                ),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('Overall')),
                  ...categoriesState.categories.map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedCategoryId = v),
              ),
              const SizedBox(height: 16),
              Text(
                'Period',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<BudgetPeriod>(
                segments: const [
                  ButtonSegment(value: BudgetPeriod.weekly, label: Text('Weekly')),
                  ButtonSegment(value: BudgetPeriod.monthly, label: Text('Monthly')),
                ],
                selected: {_selectedPeriod},
                onSelectionChanged: (s) => setState(() => _selectedPeriod = s.first),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: budgetsState.isLoading ? null : _saveBudget,
                child: budgetsState.isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(_editingBudgetId == null ? 'Save Budget' : 'Update Budget'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Active Budgets'),
        if (budgetsState.budgets.isEmpty)
          const EmptyState(
            icon: Icons.savings_outlined,
            title: 'No budgets yet',
            subtitle: 'Set a budget above to track your spending limits.',
          )
        else
          ...budgetsState.budgets.map(
            (b) => AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.category?.name ?? 'Overall',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          b.period.name,
                          style: TextStyle(color: context.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${b.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  IconButton(
                    tooltip: 'Edit budget',
                    onPressed: () => _startEditingBudget(b),
                    icon: Icon(Icons.edit_outlined, color: context.textSecondary, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'Delete budget',
                    onPressed: () => _confirmDeleteBudget(b),
                    icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign Out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFEF4444),
            side: const BorderSide(color: Color(0xFFEF4444)),
          ),
        ),
      ],
    );
  }
}
