import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/insights.dart';

class InsightsState {
  const InsightsState({
    this.summary,
    this.isLoading = false,
    this.error,
    this.period = InsightsPeriod.week,
  });

  final InsightsSummary? summary;
  final bool isLoading;
  final String? error;
  final InsightsPeriod period;

  InsightsState copyWith({
    InsightsSummary? summary,
    bool? isLoading,
    String? error,
    InsightsPeriod? period,
  }) {
    return InsightsState(
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      period: period ?? this.period,
    );
  }
}

class InsightsNotifier extends StateNotifier<InsightsState> {
  InsightsNotifier(this._ref) : super(const InsightsState());

  final Ref _ref;

  Future<void> loadInsights({InsightsPeriod? period, bool silent = false}) async {
    final selectedPeriod = period ?? state.period;
    if (!silent) {
      state = state.copyWith(isLoading: true, error: null, period: selectedPeriod);
    } else {
      state = state.copyWith(error: null, period: selectedPeriod);
    }

    final getInsights = _ref.read(getInsightsUseCaseProvider);
    final result = await getInsights(selectedPeriod);

    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (summary) => state = state.copyWith(summary: summary, isLoading: false, error: null),
    );
  }
}

final insightsNotifierProvider =
    StateNotifierProvider<InsightsNotifier, InsightsState>((ref) {
  return InsightsNotifier(ref);
});
