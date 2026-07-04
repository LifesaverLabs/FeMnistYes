// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:shared_preferences/shared_preferences.dart';

/// One-time discoverability moment for the proximity + Green-mode features.
///
/// Pairing succeeds deep inside the Account flow, and nothing used to tell
/// the couple what the pairing unlocked — most would simply never find it.
/// This card appears right after a successful pairing (and on the Account
/// screen for couples who paired before the features existed) until it is
/// dismissed once, on either phone surface, ever.
class ProximityIntroCard extends StatefulWidget {
  const ProximityIntroCard({
    this.partnerName,
    this.onSetStatus,
    this.loadSeen,
    this.saveSeen,
    super.key,
  });

  /// Preference key for the one-time dismissal.
  static const String seenPreferenceKey = 'proximity_intro_seen';

  /// Partner display name for the copy; generic when null.
  final String? partnerName;

  /// Opens the Green-mode status selector; the button hides when null.
  final VoidCallback? onSetStatus;

  /// Injectable for tests; defaults to SharedPreferences.
  final Future<bool> Function()? loadSeen;

  /// Injectable for tests; defaults to SharedPreferences.
  final Future<void> Function()? saveSeen;

  @override
  State<ProximityIntroCard> createState() => _ProximityIntroCardState();
}

class _ProximityIntroCardState extends State<ProximityIntroCard> {
  bool? _seen;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final seen = await (widget.loadSeen ?? _defaultLoadSeen)();
    if (mounted) {
      setState(() => _seen = seen);
    }
  }

  Future<void> _dismiss() async {
    setState(() => _seen = true);
    await (widget.saveSeen ?? _defaultSaveSeen)();
  }

  static Future<bool> _defaultLoadSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(ProximityIntroCard.seenPreferenceKey) ?? false;
    } catch (e) {
      debugPrint('Could not load the proximity intro flag: $e');
      return true; // Fail closed: never nag when storage is broken.
    }
  }

  static Future<void> _defaultSaveSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(ProximityIntroCard.seenPreferenceKey, true);
    } catch (e) {
      debugPrint('Could not save the proximity intro flag: $e');
    }
  }

  @override
  Widget build(final BuildContext context) {
    // Hidden until loaded, and forever once dismissed.
    if (_seen ?? true) {
      return const SizedBox.shrink();
    }
    final partner = widget.partnerName ?? 'your partner';
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.celebration,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your pairing unlocked two things',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Share how you’re feeling with $partner using Green mode, '
              'and let your phones sense when you’re near each other. '
              'Both live under your partner in Account, both are off until '
              'you turn them on, and only $partner ever sees them.',
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: _dismiss, child: const Text('Got it')),
                if (widget.onSetStatus != null)
                  ElevatedButton(
                    onPressed: () async {
                      await _dismiss();
                      widget.onSetStatus!();
                    },
                    child: const Text('Set my status'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
