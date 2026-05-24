import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_hub_app/main.dart';

void main() {
  testWidgets('StudentHub app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const StudentHubApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
