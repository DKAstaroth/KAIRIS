import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/main.dart'; // Asegúrese de que este import sea correcto según el nombre de su proyecto

void main() {
  testWidgets('Kairis smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Envolvemos en ProviderScope porque usamos Riverpod
    await tester.pumpWidget(const ProviderScope(child: KairisApp()));

    // Verify that our app starts.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}