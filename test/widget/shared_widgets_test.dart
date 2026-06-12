import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import 'test_harness.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('renders its label and icon and fires onPressed',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Center(
            child: PrimaryButton(
              label: 'Take Me Back',
              icon: Icons.near_me,
              onPressed: () => taps++,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Take Me Back'), findsOneWidget);
      expect(find.byIcon(Icons.near_me), findsOneWidget);

      await tester.tap(find.text('Take Me Back'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('EmptyStateWidget', () {
    testWidgets('renders icon, title, message and action', (tester) async {
      await tester.pumpWidget(testApp(
        Scaffold(
          body: EmptyStateWidget(
            icon: Icons.location_off,
            title: 'Nothing here',
            message: 'Try again later.',
            action: PrimaryButton(label: 'Retry', onPressed: () {}),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Try again later.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.location_off), findsOneWidget);
    });
  });

  group('GlassBottomNavigation', () {
    testWidgets('reports the tapped index', (tester) async {
      var tapped = -1;
      await tester.pumpWidget(testApp(
        Scaffold(
          body: GlassBottomNavigation(
            currentIndex: 0,
            onTap: (i) => tapped = i,
            items: const [
              GlassNavItem(icon: Icons.home, label: 'Home'),
              GlassNavItem(icon: Icons.explore, label: 'Find'),
              GlassNavItem(icon: Icons.person, label: 'Profile'),
            ],
          ),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Find'));
      await tester.pumpAndSettle();
      expect(tapped, 1);
    });
  });
}
