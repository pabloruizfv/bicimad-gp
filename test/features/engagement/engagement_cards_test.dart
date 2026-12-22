import 'package:bicimad_social/features/engagement/domain/weekly_streak.dart';
import 'package:bicimad_social/features/engagement/presentation/engagement_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra la racha actual y la mejor racha', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StreakCard(
            streak: WeeklyStreak(current: 3, best: 5, activeThisWeek: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('weekly-streak-card')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Tu mejor racha: 5'), findsOneWidget);
  });

  testWidgets('avisa cuando la racha esta en riesgo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StreakCard(
            streak: WeeklyStreak(current: 2, best: 2, activeThisWeek: false),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pedalea antes del domingo para no perderla'),
      findsOneWidget,
    );
  });
}
