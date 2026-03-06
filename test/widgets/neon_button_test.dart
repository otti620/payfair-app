import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:payfair/widgets/neon_button.dart';
import 'package:payfair/theme/app_colors.dart';

void main() {
  group('NeonButton Widget Tests', () {
    testWidgets('NeonButton renders label and icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NeonButton(
              label: 'Test Button',
              icon: Icons.add,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Test Button'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('NeonButton shows loading indicator when loading is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NeonButton(
              label: 'Test Button',
              loading: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Test Button'), findsNothing);
    });

    testWidgets('NeonButton triggers onPressed callback',
        (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NeonButton(
              label: 'Tap Me',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap Me'));
      expect(pressed, isTrue);
    });

    testWidgets('NeonButton has correct style when outlined',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NeonButton(
              label: 'Outlined',
              outlined: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      // Verify it's an outlined button or has specified border
      final container = tester.widget<Container>(find.byType(Container).last);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color,
          isNull); // Outlined usually has no fill or custom fill
      expect(decoration.border, isNotNull);
    });
  });
}
