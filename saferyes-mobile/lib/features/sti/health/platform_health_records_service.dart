// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:saferyes/features/sti/health/fhir_sti_parser.dart';
import 'package:saferyes/features/sti/health/health_records_service.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

/// Device [HealthRecordsService]: fetches the user's clinical lab records over a
/// platform channel — iOS HealthKit clinical records / Android CommonHealth —
/// and runs them through [FhirStiParser] on-device.
///
/// The native side only *retrieves* FHIR resources (as JSON strings); all
/// identification, LOINC matching, and result classification happen here in
/// tested Dart. Every call fails soft (empty / false) if the channel or platform
/// support is absent.
class PlatformHealthRecordsService implements HealthRecordsService {
  PlatformHealthRecordsService({
    final FhirStiParser parser = const FhirStiParser(),
    final TargetPlatform? platform,
  }) : _parser = parser,
       _platform = platform ?? defaultTargetPlatform;

  static const MethodChannel _channel =
      MethodChannel('app.saferyes/health_records');

  final FhirStiParser _parser;
  final TargetPlatform _platform;

  /// The health app the records come from, for display/provenance.
  String get _sourceName =>
      _platform == TargetPlatform.iOS ? 'Apple Health' : 'CommonHealth';

  @override
  Future<bool> isAvailable() =>
      _invokeBool('isAvailable');

  @override
  Future<bool> requestAuthorization() =>
      _invokeBool('requestAuthorization');

  @override
  Future<List<StiTestResult>> readStiResults() async {
    final Object? raw = await _invoke('readStiResults');
    if (raw is! List) {
      return const <StiTestResult>[];
    }
    final List<StiTestResult> all = _parser.parseJson(
      raw.whereType<String>(),
      defaultSource: _sourceName,
    );
    return _parser.latestPerPanel(all).values.toList();
  }

  Future<bool> _invokeBool(final String method) async {
    final Object? result = await _invoke(method);
    return result is bool && result;
  }

  Future<Object?> _invoke(final String method) async {
    try {
      return await _channel.invokeMethod<Object?>(method);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
