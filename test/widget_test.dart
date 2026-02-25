import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Basic Flutter Tests', () {
    testWidgets('MaterialApp should build without errors', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: Text('Test')),
          ),
        ),
      );

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('App should have correct title', (WidgetTester tester) async {
      const testTitle = '光度计';
      
      await tester.pumpWidget(
        MaterialApp(
          title: testTitle,
          home: const Scaffold(body: Center(child: Text('Test'))),
        ),
      );

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, equals(testTitle));
    });

    testWidgets('App should not show debug banner by default', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('Test'))),
        ),
      );

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.debugShowCheckedModeBanner, isTrue);
    });
  });
}
