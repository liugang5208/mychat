// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chatbox_app/main.dart';
import 'package:chatbox_app/app_state.dart';

void main() {
  testWidgets('renders home shell and drawer', (WidgetTester tester) async {
    await tester.pumpWidget(ChatboxApp(state: AppState.seeded()));
    await tester.pumpAndSettle();

    expect(find.text('问好开端'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Chatbox'), findsOneWidget);
  });

  testWidgets('/model opens model picker', (WidgetTester tester) async {
    await tester.pumpWidget(ChatboxApp(state: AppState.seeded()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '/model');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(find.text('搜索模型'), findsOneWidget);
  });
}
