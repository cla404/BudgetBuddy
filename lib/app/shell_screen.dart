import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/dashboard_refresh.dart';

class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> with WidgetsBindingObserver {
  Timer? _pollTimer;
  static const _pollInterval = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTab(widget.navigationShell.currentIndex, silent: true, read: ref.read);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshTab(widget.navigationShell.currentIndex, silent: true, read: ref.read);
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      if (!mounted) return;
      _refreshTab(widget.navigationShell.currentIndex, silent: true, read: ref.read);
    });
  }

  Future<void> _refreshTab(int index, {required bool silent, required RefReader read}) async {
    switch (index) {
      case 0:
        await refreshHomeDashboard(read, silent: silent);
      case 1:
        await refreshInsightsDashboard(read, silent: silent);
      case 2:
        await refreshBudgetsDashboard(read, silent: silent);
      default:
        break;
    }
  }

  String _titleForIndex(int index) {
    switch (index) {
      case 1:
        return 'Insights';
      case 2:
        return 'Budgets';
      case 3:
        return 'Settings';
      default:
        return 'BudgetBuddy';
    }
  }

  void _onTabChange(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
    _refreshTab(index, silent: true, read: ref.read);
  }

  Future<void> _openAddExpense() async {
    await context.push('/expenses/add');
    if (!mounted) return;
    await refreshAllDashboards(ref.read, silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = widget.navigationShell.currentIndex;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (selectedIndex == 0) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Text(_titleForIndex(selectedIndex)),
          ],
        ),
        actions: [
          if (selectedIndex == 0)
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: const Icon(Icons.history_rounded, size: 20),
              ),
              onPressed: () async {
                await context.push('/history');
                if (!mounted) return;
                await refreshHomeDashboard(ref.read, silent: true);
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: widget.navigationShell,
      floatingActionButton: selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openAddExpense,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add'),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              color: Colors.black.withValues(alpha: 0.06),
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: GNav(
              haptic: true,
              gap: 8,
              selectedIndex: selectedIndex,
              onTabChange: _onTabChange,
              rippleColor: AppColors.primary.withValues(alpha: 0.2),
              hoverColor: AppColors.primary.withValues(alpha: 0.08),
              tabBorderRadius: 16,
              curve: Curves.easeOutCubic,
              duration: const Duration(milliseconds: 300),
              color: colorScheme.onSurface.withValues(alpha: 0.55),
              activeColor: AppColors.primary,
              iconSize: 24,
              tabBackgroundColor: AppColors.primary.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              tabs: const [
                GButton(icon: Icons.home_rounded, text: 'Home'),
                GButton(icon: Icons.insights_rounded, text: 'Insights'),
                GButton(icon: Icons.savings_rounded, text: 'Budgets'),
                GButton(icon: Icons.settings_rounded, text: 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
