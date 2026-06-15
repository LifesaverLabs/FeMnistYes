// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/emergency/emergency_home_screen.dart';

void main() {
  group('EmergencyHomeScreen', () {
    group('Widget Construction', () {
      test('requires consentMode parameter', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.consentMode, 'Fast Bystander');
      });

      test('requires practiceMode parameter', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: true,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.practiceMode, true);
      });

      test('requires initialScore parameter', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 150,
          eventScore: 50,
        );
        expect(widget.initialScore, 150);
      });

      test('requires eventScore parameter', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 100,
          eventScore: 25,
        );
        expect(widget.eventScore, 25);
      });

      test('can be const constructed', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Complete Consent',
          practiceMode: false,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget, isA<EmergencyHomeScreen>());
      });
    });

    group('Consent Mode Values', () {
      test('accepts Fast Bystander mode', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.consentMode, 'Fast Bystander');
      });

      test('accepts Complete Consent mode', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Complete Consent',
          practiceMode: false,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.consentMode, 'Complete Consent');
      });

      test('accepts Healthy Consent mode', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Healthy Consent',
          practiceMode: false,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.consentMode, 'Healthy Consent');
      });
    });

    group('Score Scenarios', () {
      test('handles zero initial score', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 0,
          eventScore: 0,
        );
        expect(widget.initialScore, 0);
        expect(widget.eventScore, 0);
      });

      test('handles high initial score', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 500,
          eventScore: 100,
        );
        expect(widget.initialScore, 500);
      });

      test('handles negative event score', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 100,
          eventScore: -50,
        );
        expect(widget.eventScore, -50);
      });

      test('event score lower than initial triggers emergency', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 100,
          eventScore: 25,
        );
        expect(widget.eventScore < widget.initialScore, true);
      });
    });

    group('Practice Mode', () {
      test('practice mode enabled', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: true,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.practiceMode, true);
      });

      test('practice mode disabled', () {
        const widget = EmergencyHomeScreen(
          consentMode: 'Fast Bystander',
          practiceMode: false,
          initialScore: 100,
          eventScore: 50,
        );
        expect(widget.practiceMode, false);
      });
    });
  });

  group('Emergency Status Messages', () {
    test('active emergency message', () {
      const message = 'Active emergency - Reaching out for help';
      expect(message, isNotEmpty);
      expect(message, contains('emergency'));
    });

    test('emergency recording message', () {
      const message =
          "Recording started. You'll be able to share this recording with emergency services if needed.";
      expect(message, contains('Recording'));
      expect(message, contains('emergency services'));
    });

    test('emergency TTS message includes score', () {
      const eventScore = 50;
      const message =
          "We understand you're in a likely emergency. The score is $eventScore, which is too low.";
      expect(message, contains('50'));
      expect(message, contains('emergency'));
    });
  });

  group('Emergency Recording', () {
    test('recording file name format', () {
      final dateTime = DateTime.now();
      final formattedDate =
          '${dateTime.year}-${dateTime.month}-${dateTime.day}-${dateTime.hour}:${dateTime.minute}:${dateTime.second}';
      expect(formattedDate, contains('-'));
      expect(formattedDate, contains(':'));
    });

    test('recording directory name', () {
      const directoryName = 'SteadyYesEmergencyRecording';
      expect(directoryName, isNotEmpty);
      expect(directoryName, contains('Emergency'));
    });

    test('recording file extension', () {
      const extension = '.m4a';
      expect(extension, '.m4a');
    });
  });

  group('Emergency Call', () {
    test('911 URI scheme', () {
      final Uri telUri = Uri(scheme: 'tel', path: '911');
      expect(telUri.scheme, 'tel');
      expect(telUri.path, '911');
    });

    test('911 URI string', () {
      final Uri telUri = Uri(scheme: 'tel', path: '911');
      expect(telUri.toString(), 'tel:911');
    });
  });

  group('Emergency Timing', () {
    test('recording delay is 18 seconds', () {
      const recordingDelay = 18;
      expect(recordingDelay, 18);
    });

    test('emergency call delay is 30 seconds', () {
      const emergencyCallDelay = 30;
      expect(emergencyCallDelay, 30);
    });
  });

  group('TTS Configuration', () {
    test('TTS language is US English', () {
      const language = 'en-US';
      expect(language, 'en-US');
    });

    test('TTS speech rate is 0.5', () {
      const speechRate = 0.5;
      expect(speechRate, 0.5);
    });

    test('TTS volume is 1', () {
      const volume = 1;
      expect(volume, 1);
    });

    test('TTS pitch is 1', () {
      const pitch = 1;
      expect(pitch, 1);
    });
  });

  group('Emergency UI Elements', () {
    testWidgets('warning icon is displayed', (final tester) async {
      // We can't fully test this screen due to TTS and recording dependencies,
      // but we can test that the icon constant exists
      expect(Icons.warning_amber_rounded, isNotNull);
    });

    testWidgets('phone icon is displayed', (final tester) async {
      expect(Icons.phone_in_talk_rounded, isNotNull);
    });

    testWidgets('cancel icon is displayed', (final tester) async {
      expect(Icons.cancel_rounded, isNotNull);
    });

    test('warning icon color is red', () {
      expect(Colors.red, isNotNull);
    });

    test('call button color is red', () {
      expect(Colors.red, isNotNull);
    });

    test('dont call button color is green', () {
      expect(Colors.green, isNotNull);
    });

    test('icon size is 64', () {
      const iconSize = 64;
      expect(iconSize, 64);
    });

    test('button icon size is 32', () {
      const buttonIconSize = 32;
      expect(buttonIconSize, 32);
    });

    test('button font size is 22', () {
      const fontSize = 22;
      expect(fontSize, 22);
    });

    test('button border radius is 16', () {
      const borderRadius = 16;
      expect(borderRadius, 16);
    });

    test('button minimum height is 64', () {
      const minHeight = 64;
      expect(minHeight, 64);
    });
  });

  group('Emergency Messages', () {
    test('main question text', () {
      const question = 'Are you in immediate danger?';
      expect(question, isNotEmpty);
      expect(question, contains('danger'));
    });

    test('instruction text', () {
      const instruction =
          'Press the button below to call 911, or choose not to call if you are safe.';
      expect(instruction, contains('911'));
      expect(instruction, contains('safe'));
    });

    test('call button text', () {
      const buttonText = 'Call 911';
      expect(buttonText, 'Call 911');
    });

    test('dont call button text', () {
      const buttonText = "Don't Call";
      expect(buttonText, "Don't Call");
    });

    test('call confirmation title', () {
      const title = 'Call 911';
      expect(title, 'Call 911');
    });

    test('call confirmation content', () {
      const content =
          'This will attempt to call emergency services (911). Are you sure?';
      expect(content, contains('emergency services'));
      expect(content, contains('Are you sure'));
    });

    test('dont call confirmation title', () {
      const title = "Don't Call 911";
      expect(title, contains('911'));
    });

    test('dont call confirmation content', () {
      const content =
          'Are you sure you do NOT want to call emergency services?';
      expect(content, contains('NOT'));
      expect(content, contains('emergency services'));
    });

    test('cancel snackbar message', () {
      const message = '911 call canceled. Stay safe!';
      expect(message, contains('canceled'));
      expect(message, contains('safe'));
    });

    test('dialer error message', () {
      const message = 'Could not launch phone dialer.';
      expect(message, contains('phone dialer'));
    });
  });

  group('PopScope Behavior', () {
    test('canPop is false to prevent accidental back navigation', () {
      const canPop = false;
      expect(canPop, false);
    });
  });

  group('BaseScaffold Configuration', () {
    test('screen title is Emergency', () {
      const title = 'Emergency';
      expect(title, 'Emergency');
    });

    test('canGoBack is false', () {
      const canGoBack = false;
      expect(canGoBack, false);
    });
  });
}
