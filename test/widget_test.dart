import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deep3/main.dart';

void main() {
  testWidgets('renders Deep3 home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: Deep3App(),
      ),
    );

    expect(find.text('CURRENT PROGRESS'), findsOneWidget);
    expect(find.text('Add priority 1'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
  });
}
