// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/app.dart';

void main() {
  testWidgets('SaferYesApp boots to a MaterialApp', (tester) async {
    await tester.pumpWidget(const SaferYesApp());
    expect(find.text('Safer Yes'), findsOneWidget);
  });
}
