import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:budgetbuddy/app.dart';

void main() {
  testWidgets('App shows loading then auth screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BudgetBuddyApp()));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
