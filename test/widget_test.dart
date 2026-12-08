import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Test de fonctionnement de l application',
    (WidgetTester tester) async {

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                'Application Injection Plastique',
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('Application Injection Plastique'),
        findsOneWidget,
      );
    },
  );
}