// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Compile-time feature flags.
///
/// Each flag is a `bool.fromEnvironment` constant, so a flag is **off** in every
/// build unless explicitly enabled at build time with `--dart-define`. This
/// keeps not-yet-shippable features out of release builds by default.
abstract final class FeatureFlags {
  /// Bump-to-pair (hold two phones together to pair over BLE). Off by default;
  /// enable with `--dart-define=SAFERYES_BUMP_PAIRING=true`.
  static const bool bumpPairing = bool.fromEnvironment('SAFERYES_BUMP_PAIRING');
}
