import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:payfair/widgets/glass_card.dart';

void main() {
  group('GlassCard Widget Tests', () {
    testWidgets('GlassCard renders child content', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GlassCard(
              child: Text('Inside GlassCard'),
            ),
          ),
        ),
      );

      expect(find.text('Inside GlassCard'), findsOneWidget);
    });

    testWidgets('GlassCard applies backdrop filter and border',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GlassCard(
              child: SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );

      // Check for BackdropFilter
      expect(find.byType(BackdropFilter), findsOneWidget);

      // Check for BoxDecoration with border
      final container = tester.widget<Container>(find.byType(Container).last);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      expect(decoration.borderRadius, isNotNull);
    });

    testWidgets('GlassCard handles tap if onTap is provided',
        (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GlassCard(
              onTap: () => tapped = true,
              child: const Text('Tap Me'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap Me'));
      expect(tapped, isTrue);
    });
  });
}
