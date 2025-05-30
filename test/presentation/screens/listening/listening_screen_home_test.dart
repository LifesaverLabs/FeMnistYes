import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'dart:async';

import 'package:saferyes/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:saferyes/service/wakeword_manager.dart';

// Mock for WakeWordManager using mockito
class MockWakeWordManager extends Mock implements WakeWordManager {
  final _controller = StreamController<String>.broadcast();
  @override
  Stream<String> get wakeWordStream => _controller.stream;
  void addWakeWord(String word) => _controller.add(word);
  void dispose() => _controller.close();

  @override
  Future<void> initialize(dynamic _) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('ListeningHomeScreen Safeword Responsiveness', () {
    late MockWakeWordManager mockWakeWordManager;

    setUp(() {
      mockWakeWordManager = MockWakeWordManager();
    });

    tearDown(() {
      mockWakeWordManager.dispose();
    });

    testWidgets('shows conflict recording UI when red_light safeword is detected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ListeningScreenHome(
            consentMode: 'Instant Bystander',
            practiceMode: false,
            wakeWordManager: mockWakeWordManager,
          ),
        ),
      );

      // Bypass timing block: set startTime >3 seconds in the past
      final state = tester.state<ListeningScreenHomeState>(find.byType(ListeningScreenHome));
      state.startTime = DateTime.now().millisecondsSinceEpoch - 4000;

      // Simulate red_light safeword
      mockWakeWordManager.addWakeWord('red_light');
      await tester.pumpAndSettle();

      // Assert: conflict recording UI appears
      expect(find.text('Recording in progress...'), findsOneWidget);
    });
  });
}
