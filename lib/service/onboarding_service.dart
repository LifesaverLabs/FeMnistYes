// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OnboardingService {
  final _storage = const FlutterSecureStorage();

  Future<bool> isFirstTimeUser() async {
    final hasCompletedOnboarding = await _storage.read(
      key: 'steady_yes_onboarding_complete',
    );
    return hasCompletedOnboarding == null;
  }

  Future<void> completeOnboarding() async {
    await _storage.write(key: 'steady_yes_onboarding_complete', value: 'true');
  }
}
