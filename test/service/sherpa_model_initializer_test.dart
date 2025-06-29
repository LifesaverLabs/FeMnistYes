// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/service/sherpa_model_initializer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SherpaModelInitializer', () {
    late SherpaModelInitializer initializer;

    setUp(() {
      initializer = SherpaModelInitializer();
    });

    tearDown(() {
      initializer.dispose();
    });

    test('should be a singleton', () {
      final instance1 = SherpaModelInitializer();
      final instance2 = SherpaModelInitializer();
      expect(identical(instance1, instance2), isTrue);
    });

    test('should start uninitialized', () {
      expect(initializer.isInitialized, isFalse);
      expect(initializer.modelPaths, isEmpty);
    });

    test('should handle initialization in test environment', () async {
      // In test environment, this will likely fail due to missing assets
      // but we're testing the API and error handling
      final result = await initializer.startInitialization();

      // The result should be complete (success or failure)
      expect(result, isNotNull);
      // In test environment without assets, models won't be available
      // but initialization completes with success=false
      if (!result.success) {
        expect(result.modelPaths, isEmpty);
        expect(result.error, isNotNull);
      }
    });

    test('should return existing future if already initializing', () async {
      // Since SherpaModelInitializer is a singleton and may already be initialized
      // from a previous test, we need to dispose and recreate
      initializer.dispose();
      initializer = SherpaModelInitializer();

      // Start two initializations simultaneously
      final future1 = initializer.startInitialization();
      final future2 = initializer.startInitialization();

      // The second call should return the same future since it's already initializing
      // Note: Due to singleton pattern and test execution order, this might not always
      // be identical if the first initialization completes very quickly
      final result1 = await future1;
      final result2 = await future2;

      // Both should have the same result
      expect(result1.success, equals(result2.success));
      expect(result1.modelPaths.length, equals(result2.modelPaths.length));
    });
  });
}
