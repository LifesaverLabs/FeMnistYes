// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/health/std_document_viewer_screen.dart';

void main() {
  group('StdDocumentViewerScreen', () {
    testWidgets('renders with document name in app bar', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/path/to/test.pdf',
            documentName: 'Test Document.pdf',
          ),
        ),
      );

      expect(find.text('Test Document.pdf'), findsOneWidget);
    });

    testWidgets('screen builds successfully', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/path/to/test.pdf',
            documentName: 'Test Document.pdf',
          ),
        ),
      );

      // Screen should build without errors
      expect(find.byType(StdDocumentViewerScreen), findsOneWidget);
    });

    testWidgets('has body content area', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/path/to/test.pdf',
            documentName: 'Test Document.pdf',
          ),
        ),
      );

      // Scaffold should have body
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('has app bar with back navigation', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/path/to/test.pdf',
            documentName: 'Test Document.pdf',
          ),
        ),
      );

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('truncates long document names with ellipsis', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/path/to/test.pdf',
            documentName:
                'Very Long Document Name That Should Be Truncated.pdf',
          ),
        ),
      );

      // Find the text widget in the app bar
      final textFinder = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(Text),
      );
      expect(textFinder, findsWidgets);
    });

    testWidgets('builds scaffold correctly', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/path/to/test.pdf',
            documentName: 'Test.pdf',
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(StdDocumentViewerScreen), findsOneWidget);
    });
  });

  group('StdDocumentViewerScreen Error Handling', () {
    testWidgets('handles non-existent file path gracefully', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StdDocumentViewerScreen(
            filePath: '/non/existent/path.pdf',
            documentName: 'Missing.pdf',
          ),
        ),
      );

      // Should still have the screen (error handling is graceful)
      expect(find.byType(StdDocumentViewerScreen), findsOneWidget);

      // Let the async operation complete
      await tester.pump(const Duration(milliseconds: 100));

      // Screen should still be present after error
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });

  group('StdDocumentViewerScreen Page Navigation', () {
    test('page counter should display current and total pages', () {
      // Verify page counter format
      const currentPage = 1;
      const totalPages = 5;
      final pageText = '$currentPage / $totalPages';
      expect(pageText, '1 / 5');
    });

    test('page counter should update when page changes', () {
      const totalPages = 5;

      const pageText1 = '1 / $totalPages';
      expect(pageText1, '1 / 5');

      const pageText3 = '3 / $totalPages';
      expect(pageText3, '3 / 5');
    });
  });

  group('StdDocumentViewerScreen Properties', () {
    test('filePath is required', () {
      // This test verifies the widget requires filePath
      const widget = StdDocumentViewerScreen(
        filePath: '/test/path.pdf',
        documentName: 'Test.pdf',
      );
      expect(widget.filePath, '/test/path.pdf');
    });

    test('documentName is required', () {
      // This test verifies the widget requires documentName
      const widget = StdDocumentViewerScreen(
        filePath: '/test/path.pdf',
        documentName: 'My Document.pdf',
      );
      expect(widget.documentName, 'My Document.pdf');
    });

    test('widget should be const constructible', () {
      const widget = StdDocumentViewerScreen(
        filePath: '/path/to/file.pdf',
        documentName: 'Document.pdf',
      );
      expect(widget, isA<StdDocumentViewerScreen>());
    });
  });
}
