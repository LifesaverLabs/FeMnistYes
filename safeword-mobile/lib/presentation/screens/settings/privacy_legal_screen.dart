// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:safeword/database/drift_database.dart'
    hide ConsentDocument, ConsentType, UserConsent;
import 'package:safeword/features/user_consents/data/consent_repository_impl.dart';
import 'package:safeword/features/user_consents/domain/consent_document.dart';
import 'package:safeword/features/user_consents/domain/consent_repository.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';
import 'package:safeword/features/user_consents/domain/user_consent.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:uuid/uuid.dart';

/// Settings › Privacy & Legal (APP-310 FR-4): re-read the documents you
/// accepted, and turn optional consents on or off any time. Withdrawal
/// is a first-class recorded action with the audit trail — never a
/// silent deletion.
class PrivacyLegalScreen extends StatefulWidget {
  const PrivacyLegalScreen({super.key, this.repository, this.userIdLoader});

  /// Test seams: repository and current-user lookup.
  final ConsentRepository? repository;
  final Future<String?> Function()? userIdLoader;

  @override
  State<PrivacyLegalScreen> createState() => _PrivacyLegalScreenState();
}

class _PrivacyLegalScreenState extends State<PrivacyLegalScreen> {
  late final ConsentRepository _repository =
      widget.repository ?? ConsentRepositoryImpl();

  static const List<ConsentTypeId> _optionalTypes = [
    ConsentTypeId.marketingCommunications,
    ConsentTypeId.dataSharing,
    ConsentTypeId.researchParticipation,
  ];

  String? _userId;
  final Map<ConsentTypeId, ConsentDocument?> _documents = {};
  final Map<ConsentTypeId, bool> _optionalGranted = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<String?> _defaultUserIdLoader() async =>
      (await SafewordDatabase.instance).getCurrentUserId();

  Future<void> _load() async {
    try {
      _userId = await (widget.userIdLoader ?? _defaultUserIdLoader)();
      for (final typeId in ConsentTypeId.values) {
        _documents[typeId] = await _repository.getCurrentDocument(typeId);
      }
      final userId = _userId;
      if (userId != null) {
        for (final typeId in _optionalTypes) {
          final consent = await _repository.getUserConsent(userId, typeId);
          _optionalGranted[typeId] = consent?.action == ConsentAction.accepted;
        }
      }
    } catch (e) {
      debugPrint('Privacy & Legal load failed: $e');
    }
    if (mounted) {
      setState(() => _loaded = true);
    }
  }

  Future<void> _toggleOptional(
    final ConsentTypeId typeId, {
    required final bool granted,
  }) async {
    final userId = _userId;
    final document = _documents[typeId];
    if (userId == null || document == null) {
      return;
    }
    setState(() => _optionalGranted[typeId] = granted);
    await _repository.recordConsent(
      UserConsent(
        consentId: const Uuid().v4(),
        userId: userId,
        documentId: document.documentId,
        action: granted ? ConsentAction.accepted : ConsentAction.withdrawn,
        timestamp: DateTime.now(),
        method: ConsentMethod.checkbox,
      ),
    );
  }

  void _openDocument(final ConsentDocument document) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (final _) => BaseScaffold(
          title: document.title,
          canGoBack: true,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Version ${document.version}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                Text(document.content),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Privacy & Legal',
    canGoBack: true,
    body: !_loaded
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Your agreements',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              for (final typeId in [
                ConsentTypeId.termsAndConditions,
                ConsentTypeId.privacyPolicy,
              ])
                if (_documents[typeId] != null)
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(_documents[typeId]!.title),
                    subtitle: Text('Version ${_documents[typeId]!.version}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _openDocument(_documents[typeId]!),
                  ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'Optional choices',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Yours to change any time — withdrawing is recorded '
                  'honestly, never held against you.',
                ),
              ),
              for (final typeId in _optionalTypes)
                if (_documents[typeId] != null)
                  SwitchListTile(
                    title: Text(_documents[typeId]!.title),
                    subtitle: Text(_documents[typeId]!.summary ?? ''),
                    value: _optionalGranted[typeId] ?? false,
                    onChanged: (final value) =>
                        _toggleOptional(typeId, granted: value),
                  ),
            ],
          ),
  );
}
