import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:parkmate/app/modules/history/controllers/history_controller.dart';
import 'package:parkmate/app/modules/history/views/history_view.dart';

import 'test_harness.dart';

void main() {
  setUp(() => Get.put(HistoryController()));
  tearDown(Get.reset);

  testWidgets('renders header, search, filters and sessions', (tester) async {
    await tester.pumpWidget(testApp(const HistoryView()));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget); // search
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Bikes'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget); // a seeded session
  });

  testWidgets('filter chip narrows the list to the vehicle kind',
      (tester) async {
    await tester.pumpWidget(testApp(const HistoryView()));
    await tester.pumpAndSettle();

    expect(find.text('Centaurus Mall'), findsOneWidget); // car session
    await tester.tap(find.text('Bikes'));
    await tester.pumpAndSettle();

    expect(find.text('Centaurus Mall'), findsNothing); // car filtered out
    expect(find.text('Safa Gold Mall'), findsOneWidget); // bike remains
  });

  testWidgets('search query filters and shows empty state when no match',
      (tester) async {
    await tester.pumpWidget(testApp(const HistoryView()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Airport');
    await tester.pumpAndSettle();
    expect(find.text('Islamabad Airport · P3'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
  });
}
