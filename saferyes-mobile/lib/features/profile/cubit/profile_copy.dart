// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.


/// Verbatim profile / preferences / account copy (specs 04, 07 §4.18).
library;

import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_script.dart';

// ── Preference cycling lists (04 §6, 07 §1.2) ───────────────────────────

const List<String> kPrefLanguage = <String>[
  'English',
  'Español',
  'Français',
  'Deutsch',
  '日本語',
];

const List<String> kPrefCoach = <String>[
  'Calm · quiet',
  'Warm · clear',
  'Direct · firm',
];

const List<String> kPrefMorningAfterTime = <String>[
  '10 AM',
  '9 AM',
  'Noon',
  '8 PM',
  'Off',
];

const List<String> kPrefDrill = <String>[
  'Every 3 months',
  'Monthly',
  'Every 6 months',
  'Off',
];

const List<String> kPrefNotifications = <String>[
  'Discreet — no content on lock screen',
  'Standard — show a neutral title',
  'Silent — no alerts',
];

// ── Account (04 §3, 07 §4.18) ───────────────────────────────────────────

const String kDefaultAccountName = 'Jess Chen';
const String kDefaultAccountPronouns = 'she / her';
const String kAccountInitialFallback = 'J';

/// Avatar cycling colors.
const List<int> kAvatarColors = <int>[
  0xFF5E7B60,
  0xFFC79A4B,
  0xFF7C6BAF,
  0xFF4C7A93,
  0xFFB0654E,
];

/// Pronoun chips in the field editor (04 §14).
const List<String> kPronounChips = <String>[
  'she / her',
  'he / him',
  'they / them',
  'she / they',
  'he / they',
];

// ── Feedback (04 §7) ────────────────────────────────────────────────────

const List<String> kFeedbackCategories = <String>['Bug', 'Idea', 'Other'];

// ── Change safewords (07 §4.18) ─────────────────────────────────────────

const String kDefaultRedWord = kDefaultRedSafeword;
const String kDefaultYellowWord = kDefaultYellowSafeword;

// ── Change-safewords speak-check (mandatory before words take effect) ──

const String kChangeWordsCheckTitle = 'Prove they land';
const String kChangeWordsCheckBody =
    'Before the new words take effect, say each one like you mean it — your '
    "phone has to catch the word and know it's you.";
const String kChangeWordsCheckBtnSpeak = 'Tap, then say it';
const String kChangeWordsCheckBtnListening = 'Listening…';
const String kChangeWordsCheckBtnRetry = 'Try it again';
const String kChangeWordsCheckFailNotHeard =
    "We didn't catch it. Give it one more go — a touch louder — or pick "
    'words that are easier to hear.';
const String kChangeWordsCheckFailNotYou =
    "We heard the word, but it didn't sound like you. Try again, or "
    're-record your voiceprint first.';
const String kChangeWordsCheckFailUnavailable =
    "The microphone isn't available right now. Check the mic permission, "
    'then try again.';
const String kChangeWordsCheckBackEdit = 'Pick different words';

// ── Voice re-record (04 §13) ────────────────────────────────────────────

const String kReRecordPhraseFirst = VoiceEnrollmentScript.passage;
const String kReRecordPhraseDone = 'All three re-captured';
const String kReRecordButtonHold = 'Hold to record';
const String kReRecordButtonNext = 'Record next phrase';
const String kReRecordButtonBusy = 'Listening…';
const String kReRecordButtonRetry = 'Didn’t catch that — try again';
const String kReRecordDoneButton = 'Voiceprint replaced — done';

// ── Bystander button (07 §4.18) ─────────────────────────────────────────

const String kBystanderRowOn =
    'Safer Yes #A4F2 · under the pillow · 92% battery';
const String kBystanderRowOrdered =
    'On the way — arrives Mon, Jul 8 · pair it then';
const String kBystanderRowOff =
    r'Flic — press anytime for silent help · $30 in-app';

// ── Voice check (07 §4.18) ──────────────────────────────────────────────

const String kVoiceCheckStartButton = 'Start the check';
const String kVoiceCheckListeningButton = 'Listening — say it now';
const String kVoiceCheckPassedTitle = "Matched — that's you";
const String kVoiceCheckPassedBody =
    'Heard and matched, live on this phone. Your safewords will land, and '
    'your yeses get credited to you. Your partner should run one on their '
    'phone too.';
const String kVoiceCheckFailedTitle = "Not quite — let's tune it";
const String kVoiceCheckFailNotHeard =
    "We didn't hear a safeword. Somewhere quieter, a little louder — and "
    'give it another go.';
const String kVoiceCheckFailNotYou =
    "We heard the word, but the match wasn't confident enough to be sure "
    "it's you. A fresh voiceprint usually fixes that.";
const String kVoiceCheckFailUnavailable =
    "The microphone isn't available right now. Check the mic permission, "
    'then try again.';
const String kVoiceCheckTryAgainButton = 'Run it again';
const String kVoiceCheckStatusFresh = 'Verified just now · strong match';
const String kVoiceCheckStatusStale = 'Verified 3 days ago · strong match';
const String kVoiceCheckRowFresh = 'Your voice, verified just now';
const String kVoiceCheckRowStale = 'Your voice, verified 3 days ago';

// ── Delete account (04 §15) ─────────────────────────────────────────────

const String kDeleteTitle = 'Delete your account?';
const String kDeleteArmButton = 'I understand — continue';
const String kDeleteConfirmButton = 'Yes, permanently delete everything';
const String kDeleteKeepButton = 'Keep my account';
const String kDeleteDoneTitle = 'Your account is deleted';
const String kDeleteDoneBody =
    "Everything on this phone is gone. Take care of yourself — you're always "
    'welcome back.';

// ── Open-source packages list (04 §8, 07 §4.18) ─────────────────────────

typedef PackageRow = ({String name, String license});

/// The real, complete set of open-source packages Safer Yes ships (the app's
/// runtime dependency closure — dev/test-only tooling is excluded). Generated
/// from pubspec.lock; the count shown in About is `kPackagesList.length` so it
/// can never drift from what actually ships. SPDX identifiers.
const List<PackageRow> kPackagesList = <PackageRow>[
  (name: '_flutterfire_internals', license: 'BSD-3-Clause'),
  (name: 'args', license: 'BSD-3-Clause'),
  (name: 'async', license: 'BSD-3-Clause'),
  (name: 'biometric_signature', license: 'MIT'),
  (name: 'bloc', license: 'MIT'),
  (name: 'bluetooth_low_energy', license: 'MIT'),
  (name: 'bluetooth_low_energy_android', license: 'MIT'),
  (name: 'bluetooth_low_energy_darwin', license: 'MIT'),
  (name: 'bluetooth_low_energy_linux', license: 'MIT'),
  (name: 'bluetooth_low_energy_platform_interface', license: 'MIT'),
  (name: 'bluetooth_low_energy_windows', license: 'MIT'),
  (name: 'bluez', license: 'MPL-2.0'),
  (name: 'boolean_selector', license: 'BSD-3-Clause'),
  (name: 'characters', license: 'BSD-3-Clause'),
  (name: 'clock', license: 'Apache-2.0'),
  (name: 'code_assets', license: 'BSD-3-Clause'),
  (name: 'collection', license: 'BSD-3-Clause'),
  (name: 'confetti', license: 'MIT'),
  (name: 'convert', license: 'BSD-3-Clause'),
  (name: 'cross_file', license: 'BSD-3-Clause'),
  (name: 'crypto', license: 'BSD-3-Clause'),
  (name: 'cryptography', license: 'Apache-2.0'),
  (name: 'cupertino_icons', license: 'MIT'),
  (name: 'dbus', license: 'MPL-2.0'),
  (name: 'device_info_plus', license: 'BSD-3-Clause'),
  (name: 'device_info_plus_platform_interface', license: 'BSD-3-Clause'),
  (name: 'drift', license: 'MIT'),
  (name: 'drift_sqflite', license: 'MIT'),
  (name: 'equatable', license: 'MIT'),
  (name: 'fake_async', license: 'Apache-2.0'),
  (name: 'ffi', license: 'BSD-3-Clause'),
  (name: 'file', license: 'BSD-3-Clause'),
  (name: 'file_picker', license: 'MIT'),
  (name: 'firebase_auth', license: 'BSD-3-Clause'),
  (name: 'firebase_auth_platform_interface', license: 'BSD-3-Clause'),
  (name: 'firebase_auth_web', license: 'BSD-3-Clause'),
  (name: 'firebase_core', license: 'BSD-3-Clause'),
  (name: 'firebase_core_platform_interface', license: 'BSD-3-Clause'),
  (name: 'firebase_core_web', license: 'BSD-3-Clause'),
  (name: 'fixnum', license: 'BSD-3-Clause'),
  (name: 'fl_chart', license: 'MIT'),
  (name: 'flic_button', license: 'BSD-3-Clause'),
  (name: 'flutter', license: 'BSD-3-Clause'),
  (name: 'flutter_bloc', license: 'MIT'),
  (name: 'flutter_local_notifications', license: 'BSD-3-Clause'),
  (name: 'flutter_local_notifications_linux', license: 'BSD-3-Clause'),
  (
    name: 'flutter_local_notifications_platform_interface',
    license: 'BSD-3-Clause',
  ),
  (name: 'flutter_local_notifications_web', license: 'BSD-3-Clause'),
  (name: 'flutter_local_notifications_windows', license: 'BSD-3-Clause'),
  (name: 'flutter_localizations', license: 'BSD-3-Clause'),
  (name: 'flutter_plugin_android_lifecycle', license: 'BSD-3-Clause'),
  (name: 'flutter_secure_storage', license: 'BSD-3-Clause'),
  (name: 'flutter_secure_storage_darwin', license: 'BSD-3-Clause'),
  (name: 'flutter_secure_storage_linux', license: 'BSD-3-Clause'),
  (name: 'flutter_secure_storage_platform_interface', license: 'BSD-3-Clause'),
  (name: 'flutter_secure_storage_web', license: 'BSD-3-Clause'),
  (name: 'flutter_secure_storage_windows', license: 'BSD-3-Clause'),
  (name: 'flutter_svg', license: 'MIT'),
  (name: 'flutter_test', license: 'BSD-3-Clause'),
  (name: 'flutter_web_plugins', license: 'BSD-3-Clause'),
  (name: 'geolocator', license: 'MIT'),
  (name: 'geolocator_android', license: 'MIT'),
  (name: 'geolocator_apple', license: 'MIT'),
  (name: 'geolocator_platform_interface', license: 'MIT'),
  (name: 'geolocator_web', license: 'MIT'),
  (name: 'geolocator_windows', license: 'MIT'),
  (name: 'glob', license: 'BSD-3-Clause'),
  (name: 'google_identity_services_web', license: 'BSD-3-Clause'),
  (name: 'google_mlkit_commons', license: 'MIT'),
  (name: 'google_mlkit_text_recognition', license: 'MIT'),
  (name: 'google_sign_in', license: 'BSD-3-Clause'),
  (name: 'google_sign_in_android', license: 'BSD-3-Clause'),
  (name: 'google_sign_in_ios', license: 'BSD-3-Clause'),
  (name: 'google_sign_in_platform_interface', license: 'BSD-3-Clause'),
  (name: 'google_sign_in_web', license: 'BSD-3-Clause'),
  (name: 'hooks', license: 'BSD-3-Clause'),
  (name: 'http', license: 'BSD-3-Clause'),
  (name: 'http_parser', license: 'BSD-3-Clause'),
  (name: 'import_sorter', license: 'MIT'),
  (name: 'in_app_purchase', license: 'BSD-3-Clause'),
  (name: 'in_app_purchase_android', license: 'BSD-3-Clause'),
  (name: 'in_app_purchase_platform_interface', license: 'BSD-3-Clause'),
  (name: 'in_app_purchase_storekit', license: 'BSD-3-Clause'),
  (name: 'intl', license: 'BSD-3-Clause'),
  (name: 'jni', license: 'BSD-3-Clause'),
  (name: 'jni_flutter', license: 'BSD-3-Clause'),
  (name: 'json_annotation', license: 'BSD-3-Clause'),
  (name: 'leak_tracker', license: 'BSD-3-Clause'),
  (name: 'leak_tracker_flutter_testing', license: 'BSD-3-Clause'),
  (name: 'leak_tracker_testing', license: 'BSD-3-Clause'),
  (name: 'local_auth', license: 'BSD-3-Clause'),
  (name: 'local_auth_android', license: 'BSD-3-Clause'),
  (name: 'local_auth_darwin', license: 'BSD-3-Clause'),
  (name: 'local_auth_platform_interface', license: 'BSD-3-Clause'),
  (name: 'local_auth_windows', license: 'BSD-3-Clause'),
  (name: 'logging', license: 'BSD-3-Clause'),
  (name: 'matcher', license: 'BSD-3-Clause'),
  (name: 'material_color_utilities', license: 'Apache-2.0'),
  (name: 'material_symbols_icons', license: 'Apache-2.0'),
  (name: 'meta', license: 'BSD-3-Clause'),
  (name: 'mime', license: 'BSD-3-Clause'),
  (name: 'mobile_scanner', license: 'BSD-3-Clause'),
  (name: 'native_toolchain_c', license: 'BSD-3-Clause'),
  (name: 'nested', license: 'MIT'),
  (name: 'objective_c', license: 'BSD-3-Clause'),
  (name: 'package_config', license: 'BSD-3-Clause'),
  (name: 'package_info_plus', license: 'BSD-3-Clause'),
  (name: 'package_info_plus_platform_interface', license: 'BSD-3-Clause'),
  (name: 'path', license: 'BSD-3-Clause'),
  (name: 'path_parsing', license: 'MIT'),
  (name: 'path_provider', license: 'BSD-3-Clause'),
  (name: 'path_provider_android', license: 'BSD-3-Clause'),
  (name: 'path_provider_foundation', license: 'BSD-3-Clause'),
  (name: 'path_provider_linux', license: 'BSD-3-Clause'),
  (name: 'path_provider_platform_interface', license: 'BSD-3-Clause'),
  (name: 'path_provider_windows', license: 'BSD-3-Clause'),
  (name: 'permission_handler', license: 'MIT'),
  (name: 'permission_handler_android', license: 'MIT'),
  (name: 'permission_handler_apple', license: 'MIT'),
  (name: 'permission_handler_html', license: 'MIT'),
  (name: 'permission_handler_platform_interface', license: 'MIT'),
  (name: 'permission_handler_windows', license: 'MIT'),
  (name: 'petitparser', license: 'MIT'),
  (name: 'platform', license: 'BSD-3-Clause'),
  (name: 'plugin_platform_interface', license: 'BSD-3-Clause'),
  (name: 'provider', license: 'MIT'),
  (name: 'pub_semver', license: 'BSD-3-Clause'),
  (name: 'qr', license: 'BSD-3-Clause'),
  (name: 'qr_flutter', license: 'BSD-3-Clause'),
  (name: 'record', license: 'BSD-3-Clause'),
  (name: 'record_android', license: 'BSD-3-Clause'),
  (name: 'record_ios', license: 'BSD-3-Clause'),
  (name: 'record_linux', license: 'BSD-3-Clause'),
  (name: 'record_macos', license: 'BSD-3-Clause'),
  (name: 'record_platform_interface', license: 'BSD-3-Clause'),
  (name: 'record_use', license: 'BSD-3-Clause'),
  (name: 'record_web', license: 'BSD-3-Clause'),
  (name: 'record_windows', license: 'BSD-3-Clause'),
  (name: 'sensors_plus', license: 'BSD-3-Clause'),
  (name: 'sensors_plus_platform_interface', license: 'BSD-3-Clause'),
  (name: 'share_plus', license: 'BSD-3-Clause'),
  (name: 'share_plus_platform_interface', license: 'BSD-3-Clause'),
  (name: 'shared_preferences', license: 'BSD-3-Clause'),
  (name: 'shared_preferences_android', license: 'BSD-3-Clause'),
  (name: 'shared_preferences_foundation', license: 'BSD-3-Clause'),
  (name: 'shared_preferences_linux', license: 'BSD-3-Clause'),
  (name: 'shared_preferences_platform_interface', license: 'BSD-3-Clause'),
  (name: 'shared_preferences_web', license: 'BSD-3-Clause'),
  (name: 'shared_preferences_windows', license: 'BSD-3-Clause'),
  (name: 'sherpa_onnx', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_android_arm64', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_android_armeabi', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_android_x86', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_android_x86_64', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_ios', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_linux', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_macos', license: 'Apache-2.0'),
  (name: 'sherpa_onnx_windows', license: 'Apache-2.0'),
  (name: 'sign_in_with_apple', license: 'MIT'),
  (name: 'sign_in_with_apple_platform_interface', license: 'MIT'),
  (name: 'sign_in_with_apple_web', license: 'MIT'),
  (name: 'sky_engine', license: 'BSD-3-Clause'),
  (name: 'source_span', license: 'BSD-3-Clause'),
  (name: 'sqflite', license: 'BSD-2-Clause'),
  (name: 'sqflite_android', license: 'BSD-2-Clause'),
  (name: 'sqflite_common', license: 'BSD-2-Clause'),
  (name: 'sqflite_darwin', license: 'BSD-2-Clause'),
  (name: 'sqflite_platform_interface', license: 'BSD-2-Clause'),
  (name: 'sqflite_sqlcipher', license: 'MIT'),
  (name: 'sqlite3', license: 'MIT'),
  (name: 'stack_trace', license: 'BSD-3-Clause'),
  (name: 'stream_channel', license: 'BSD-3-Clause'),
  (name: 'string_scanner', license: 'BSD-3-Clause'),
  (name: 'synchronized', license: 'MIT'),
  (name: 'term_glyph', license: 'BSD-3-Clause'),
  (name: 'test_api', license: 'BSD-3-Clause'),
  (name: 'timezone', license: 'BSD-2-Clause'),
  (name: 'tint', license: 'MIT'),
  (name: 'typed_data', license: 'BSD-3-Clause'),
  (name: 'url_launcher', license: 'BSD-3-Clause'),
  (name: 'url_launcher_android', license: 'BSD-3-Clause'),
  (name: 'url_launcher_ios', license: 'BSD-3-Clause'),
  (name: 'url_launcher_linux', license: 'BSD-3-Clause'),
  (name: 'url_launcher_macos', license: 'BSD-3-Clause'),
  (name: 'url_launcher_platform_interface', license: 'BSD-3-Clause'),
  (name: 'url_launcher_web', license: 'BSD-3-Clause'),
  (name: 'url_launcher_windows', license: 'BSD-3-Clause'),
  (name: 'uuid', license: 'MIT'),
  (name: 'vector_graphics', license: 'BSD-3-Clause'),
  (name: 'vector_graphics_codec', license: 'BSD-3-Clause'),
  (name: 'vector_graphics_compiler', license: 'BSD-3-Clause'),
  (name: 'vector_math', license: 'BSD-3-Clause'),
  (name: 'vm_service', license: 'BSD-3-Clause'),
  (name: 'wakelock_plus', license: 'BSD-3-Clause'),
  (name: 'wakelock_plus_platform_interface', license: 'BSD-3-Clause'),
  (name: 'web', license: 'BSD-3-Clause'),
  (name: 'win32', license: 'BSD-3-Clause'),
  (name: 'win32_registry', license: 'BSD-3-Clause'),
  (name: 'xdg_directories', license: 'BSD-3-Clause'),
  (name: 'xml', license: 'MIT'),
  (name: 'yaml', license: 'MIT'),
];
