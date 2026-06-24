import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_notifier.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/presentation/providers/expenses_notifier.dart';
import '../../../expenses/presentation/widgets/add_category_dialog.dart';
import '../../../expenses/presentation/widgets/category_chip.dart';
import '../providers/budgets_notifier.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(expensesNotifierProvider.notifier).loadCategories();
    });
  }

  Future<void> _logout() async {
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  Future<void> _showAddCategoryDialog() async {
    final params = await AddCategoryDialog.show(context);
    if (params == null || !mounted) return;

    final category = await ref.read(expensesNotifierProvider.notifier).createCategory(params);
    if (!mounted) return;

    if (category != null) {
      AppSnackbar.success(
        context,
        title: 'Category added',
        message: '"${category.name}" is ready to use.',
      );
    } else {
      final error = ref.read(expensesNotifierProvider).error;
      if (error != null) {
        AppSnackbar.failure(
          context,
          title: 'Could not add category',
          message: error,
        );
      }
    }
  }

  Future<void> _confirmDeleteCategory(Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'Remove "${category.name}"? This cannot be undone. '
          'Categories with existing expenses cannot be deleted.',
        ),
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

    final success = await ref.read(expensesNotifierProvider.notifier).deleteCategory(category.id);
    if (!mounted) return;

    if (success) {
      await ref.read(budgetsNotifierProvider.notifier).loadBudgets();
      if (!mounted) return;
      AppSnackbar.success(
        context,
        title: 'Category deleted',
        message: '"${category.name}" has been removed.',
      );
    } else {
      final error = ref.read(expensesNotifierProvider).error;
      if (error != null) {
        AppSnackbar.failure(
          context,
          title: 'Could not delete category',
          message: error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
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
        const SectionHeader(title: 'Categories'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manage the categories you use when logging expenses.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.textSecondary,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...categoriesState.categories.map(
                    (category) => CategoryDisplayChip(
                      category: category,
                      onDelete: () => _confirmDeleteCategory(category),
                    ),
                  ),
                  CategoryAddChip(onPressed: _showAddCategoryDialog),
                ],
              ),
            ],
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
