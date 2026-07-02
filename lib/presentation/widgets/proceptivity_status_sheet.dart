// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/features/user_consents/domain/consent_jit.dart';
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/pairing_cloud_relay.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/session_suggestion_service.dart';

/// Colors for the four-step proceptivity scale (always paired with text,
/// never the sole signal).
Color proceptivityColor(final ProceptivityStatus status) => switch (status) {
  ProceptivityStatus.darkGreen => const Color(0xFF1B5E20),
  ProceptivityStatus.lightGreen => const Color(0xFF66BB6A),
  ProceptivityStatus.yellow => const Color(0xFFF9A825),
  ProceptivityStatus.red => const Color(0xFFC62828),
};

/// Subtitle copy for each status option.
String _statusDescription(final ProceptivityStatus status) => switch (status) {
  ProceptivityStatus.darkGreen => 'Strong interest in consent',
  ProceptivityStatus.lightGreen => 'Open to consent, lighter interest',
  ProceptivityStatus.yellow => 'Maybe — ask first',
  ProceptivityStatus.red => 'Not now',
};

/// Opens the Green-mode selector: pick a status and how long it holds,
/// or hand control to the weekly schedule.
Future<void> showProceptivityStatusSheet(
  final BuildContext context, {
  required final ProceptivityService service,
  required final int partnerId,
  final String? partnerName,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (final sheetContext) => ProceptivityStatusSheet(
    service: service,
    partnerId: partnerId,
    partnerName: partnerName,
  ),
);

class ProceptivityStatusSheet extends StatefulWidget {
  const ProceptivityStatusSheet({
    required this.service,
    required this.partnerId,
    this.partnerName,
    this.suggestions,
    super.key,
  });

  final ProceptivityService service;
  final int partnerId;

  /// Partner display name for the audience copy; generic when null.
  final String? partnerName;

  /// Injectable for tests; defaults to [SessionSuggestionService.appInstance].
  final SessionSuggestionService? suggestions;

  @override
  State<ProceptivityStatusSheet> createState() =>
      _ProceptivityStatusSheetState();
}

class _ProceptivityStatusSheetState extends State<ProceptivityStatusSheet> {
  ProceptivityStatus _selected = ProceptivityStatus.red;
  Duration? _duration; // null = until changed
  bool? _cloudSharing;

  SessionSuggestionService? get _suggestions =>
      widget.suggestions ?? SessionSuggestionService.appInstance;

  @override
  void initState() {
    super.initState();
    _selected = widget.service.myStatus.value;
    _loadCloudSharing();
  }

  Future<void> _loadCloudSharing() async {
    final relay = PairingCloudRelay.appInstance;
    if (relay == null) {
      return;
    }
    final enabled = await relay.enabled;
    if (mounted) {
      setState(() => _cloudSharing = enabled);
    }
  }

  Future<void> _toggleCloudSharing(final bool enabled) async {
    final relay = PairingCloudRelay.appInstance;
    if (relay == null) {
      return;
    }
    setState(() => _cloudSharing = enabled);
    await relay.setEnabled(enabled: enabled);
    // Consent at the moment it matters (APP-310 FR-5): enabling the
    // cloud relay records a data-sharing consent; disabling records a
    // withdrawal. The paper trail, not a second gate.
    await recordDataSharingConsent(granted: enabled);
    if (enabled) {
      await relay.start();
      await relay.publish(widget.service.myStatus.value);
    }
  }

  static const List<(String, Duration?)> _durations = [
    ('1 hour', Duration(hours: 1)),
    ('4 hours', Duration(hours: 4)),
    ('Rest of today', null), // resolved at apply time
    ('Until changed', null),
  ];
  int _durationIndex = 3;

  Future<void> _apply() async {
    Duration? duration = _duration;
    if (_durationIndex == 2) {
      // Rest of today: until local midnight.
      final now = DateTime.now();
      duration = DateTime(now.year, now.month, now.day + 1).difference(now);
    }
    await widget.service.setManual(
      partnerId: widget.partnerId,
      status: _selected,
      duration: duration,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _followSchedule() async {
    await widget.service.useSchedule(partnerId: widget.partnerId);
    if (mounted) {
      final navigator = Navigator.of(context);
      navigator.pop();
    }
  }

  @override
  Widget build(final BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'How are you feeling?',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          RadioGroup<ProceptivityStatus>(
            groupValue: _selected,
            onChanged: (final value) =>
                setState(() => _selected = value ?? _selected),
            child: Column(
              children: [
                for (final status in ProceptivityStatus.values)
                  RadioListTile<ProceptivityStatus>(
                    value: status,
                    title: Text(status.displayName),
                    subtitle: Text(_statusDescription(status)),
                    secondary: CircleAvatar(
                      radius: 10,
                      backgroundColor: proceptivityColor(status),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Audience honesty: say exactly who sees the status and when,
          // at the moment it is being chosen.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Only ${widget.partnerName ?? 'your partner'} can see your '
              'status — over Bluetooth when your phones are together, and '
              'through the encrypted relay when "Share status when apart" '
              'is on.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < _durations.length; i++)
                ChoiceChip(
                  label: Text(_durations[i].$1),
                  selected: _durationIndex == i,
                  onSelected: (_) => setState(() {
                    _durationIndex = i;
                    _duration = _durations[i].$2;
                  }),
                ),
            ],
          ),
          if (_cloudSharing != null)
            SwitchListTile(
              dense: true,
              title: const Text('Share status when apart'),
              subtitle: const Text(
                'End-to-end encrypted — the server can never read it',
              ),
              value: _cloudSharing!,
              onChanged: _toggleCloudSharing,
            ),
          if (_suggestions != null)
            ValueListenableBuilder<bool>(
              valueListenable: _suggestions!.muted,
              builder: (final context, final muted, _) => SwitchListTile(
                dense: true,
                title: const Text('Session suggestions'),
                subtitle: const Text(
                  "Suggest a consent session when you're both Green",
                ),
                value: !muted,
                onChanged: (final enabled) async =>
                    _suggestions!.setMuted(muted: !enabled),
              ),
            ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _apply, child: const Text('Set status')),
          TextButton(
            onPressed: _followSchedule,
            child: const Text('Follow my weekly schedule instead'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/proceptivitySchedule');
            },
            child: const Text('Edit weekly schedule'),
          ),
        ],
      ),
    ),
  );
}
