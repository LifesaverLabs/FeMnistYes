// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
// Project imports:
import 'package:safeword/cubit/consent_session/consent_session_cubit.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/mode_stats.dart';
import 'package:safeword/presentation/screens/session_summary/consent_score_validator.dart';
import 'package:safeword/presentation/screens/session_summary/schedule_afternoon_after.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/utilities/scores.dart';

class SessionSummaryScreen extends StatefulWidget {
  const SessionSummaryScreen({
    required this.eventScore,
    required this.initialScore,
    required this.sessionLow,
    required this.safewordEvents,
    required this.elapsedTime,
    required this.eventEndTime,
    required this.consentSessionId,
    this.locationId,
    super.key,
  });

  /// Named constructor to build from ModalRoute arguments
  SessionSummaryScreen.fromRoute(final BuildContext context, {final Key? key})
    : this._fromRouteArgs(
        ModalRoute.of(context)!.settings.arguments! as Map<String, dynamic>,
        key: key,
      );

  SessionSummaryScreen._fromRouteArgs(
    final Map<String, dynamic> args, {
    super.key,
  }) : eventScore = args['eventScore'] as int,
       initialScore = args['initialScore'] as int,
       sessionLow = args['sessionLow'] as int,
       consentSessionId = args['consentSessionId'] as String,
       locationId = args['locationId'] as int?,
       safewordEvents = _parseSafewordEvents(
         args['safewordEvents'] as List<dynamic>,
         args['consentSessionId'] as String,
       ),
       elapsedTime = _parseElapsedTime(args['elapsedTime']),
       eventEndTime = _parseEventEndTime(args['eventEndTime']) {
    // Schedule the afternoon after check-in
    scheduleAfternoonAfterCheckIn(
      consentSessionId: consentSessionId,
      eventEndTime: eventEndTime,
      finalEventScore: eventScore,
    );
  }

  final int eventScore;
  final int initialScore;
  final int sessionLow;
  final List<SafewordEvent> safewordEvents;
  final Duration elapsedTime;
  final DateTime eventEndTime;
  final String consentSessionId;
  final int? locationId;

  /// Use this in your route table: '/sessionSummary': (context) => SessionSummaryScreen.fromRoute(context)
  static Widget routeBuilder(final BuildContext context) =>
      SessionSummaryScreen.fromRoute(context);

  static List<SafewordEvent> _parseSafewordEvents(
    final List<dynamic> safewordEventsRaw,
    final String consentSessionId,
  ) => safewordEventsRaw
      .map((final dynamic e) {
        final event = e as Map<String, dynamic>;
        return SafewordEvent(
          safeword: event['safeword'] as String,
          timestamp: DateTime.parse(event['timestamp'] as String),
          timepoint: Duration(seconds: event['timepoint'] as int),
          scoreBefore: event['scoreBefore'] as int,
          score: event['score'] as int,
          sessionId: event['sessionId'] as String,
        );
      })
      .where((final event) => event.sessionId == consentSessionId)
      .toList();

  static DateTime _parseEventEndTime(final dynamic eventEndTimeRaw) {
    if (eventEndTimeRaw is DateTime) {
      return eventEndTimeRaw;
    } else if (eventEndTimeRaw is String) {
      return DateTime.parse(eventEndTimeRaw);
    } else {
      throw Exception('eventEndTime is not a DateTime or String');
    }
  }

  static Duration _parseElapsedTime(final dynamic elapsedTimeRaw) {
    if (elapsedTimeRaw is Duration) {
      return elapsedTimeRaw;
    } else if (elapsedTimeRaw is int) {
      // If passed as milliseconds
      return Duration(milliseconds: elapsedTimeRaw);
    } else if (elapsedTimeRaw is String) {
      // If passed as ISO 8601 duration string (rare)
      return Duration(milliseconds: int.parse(elapsedTimeRaw));
    } else {
      throw Exception('elapsedTime is not a Duration, int, or String');
    }
  }

  @override
  SessionSummaryScreenState createState() => SessionSummaryScreenState();
}

enum CondomCheckOption { checked, notUsed, forgotToCheck }

class SessionSummaryScreenState extends State<SessionSummaryScreen> {
  CondomCheckOption? _condomOption;

  final TextEditingController _consentScoreController = TextEditingController();
  String? _consentScoreError;
  int? _userConsentScore;
  int get _maxScorePerMode => maxScorePerMode(_consentMode);
  late String _consentMode;
  late String _timeWeightedScoreString;
  late double? _timeWeightedScoreValue;

  // Location data
  GeoLocation? _sessionLocation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null &&
        args is Map<String, dynamic> &&
        args.containsKey('consentMode')) {
      _consentMode = args['consentMode'] as String;
    } else {
      _consentMode = 'Fast Bystander';
    }

    // Calculate time weighted score once
    _timeWeightedScoreString = _timeWeightedScore(
      widget.safewordEvents,
      widget.initialScore,
      widget.elapsedTime,
    );
    _timeWeightedScoreValue = double.tryParse(_timeWeightedScoreString);

    // Load location data if locationId is provided
    if (widget.locationId != null) {
      _loadSessionLocation();
    }
  }

  /// Load session location data from database
  Future<void> _loadSessionLocation() async {
    if (widget.locationId == null) {
      return;
    }

    try {
      final database = await SafewordDatabase.instance;
      final location = await database.getLocationById(widget.locationId!);
      if (mounted) {
        setState(() {
          _sessionLocation = location;
        });
      }
    } catch (e) {
      debugPrint('[SessionSummary] Error loading location: $e');
    }
  }

  @override
  void dispose() {
    _consentScoreController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    final scoreText = _consentScoreController.text;
    final score = int.tryParse(scoreText);
    final validScore = score != null && score >= 0 && score <= _maxScorePerMode;
    final validCondom = _condomOption != null;
    return validScore && validCondom;
  }

  void _validateConsentScore() {
    final error = validateConsentScore(
      _consentScoreController.text,
      _maxScorePerMode,
      _consentMode,
    );
    setState(() {
      _consentScoreError = error;
      _userConsentScore = error == null
          ? int.tryParse(_consentScoreController.text)
          : null;
    });
  }

  /// Save session summary data to database via cubit
  Future<void> _saveSessionSummaryData() async {
    if (!_isFormValid) {
      return;
    }

    // Convert condom option to string
    String? condomCheck;
    if (_condomOption == CondomCheckOption.checked) {
      condomCheck = 'checked';
    } else if (_condomOption == CondomCheckOption.notUsed) {
      condomCheck = 'not_used';
    } else if (_condomOption == CondomCheckOption.forgotToCheck) {
      condomCheck = 'forgot_to_check';
    }

    // Save via cubit using session ID - only save user score, partner score will be null for now
    if (mounted) {
      await context.read<ConsentSessionCubit>().saveSessionSummaryDataById(
        sessionId: widget.consentSessionId,
        userRatedFinalScore: _userConsentScore,
        partnerRatedFinalScore:
            null, // Partner hasn't provided their rating yet
        condomBreakageCheck: condomCheck,
        timeWeightedScore: _timeWeightedScoreValue,
      );
    }
  }

  /// Show location details dialog with map and full address
  void _showLocationDetailsDialog() {
    if (_sessionLocation == null) {
      return;
    }

    final location = _sessionLocation!;

    showDialog<void>(
      context: context,
      builder: (final BuildContext context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(location.name ?? 'Location Details'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (location.formattedAddress != null) ...[
                const Text(
                  'Address',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(location.formattedAddress!),
                const SizedBox(height: 16),
              ],
              if (location.floorLevel != null) ...[
                const Text(
                  'Floor',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(location.floorLevel!),
                const SizedBox(height: 16),
              ],
              if (location.roomDetails != null) ...[
                const Text(
                  'Room',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(location.roomDetails!),
                const SizedBox(height: 16),
              ],
              if (location.accessCode != null) ...[
                const Text(
                  'Access Code',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(location.accessCode!),
                const SizedBox(height: 16),
              ],
              const Text(
                'Coordinates',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
              ),
              if (location.isBedroom) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.purple.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.hotel,
                        size: 16,
                        color: Colors.purple.shade700,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Bedroom Location',
                        style: TextStyle(
                          color: Colors.purple.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Session Summary',
    canGoBack: false,
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Prominent event score
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Session Final',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          ShaderMask(
                            shaderCallback: (final Rect bounds) =>
                                LinearGradient(
                                  colors: getGradientForScore(
                                    widget.eventScore,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds),
                            child: Text(
                              widget.eventScore.toString(),
                              style: const TextStyle(
                                fontSize: 50,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ShaderMask(
                            shaderCallback: (final Rect bounds) =>
                                LinearGradient(
                                  colors: getGradientForScore(
                                    widget.eventScore,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds),
                            child: Text(
                              letterScore(widget.eventScore),
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Place label above the Row for baseline alignment
                      const Text(
                        'Time-Weighted',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          ShaderMask(
                            shaderCallback: (final Rect bounds) {
                              final double score =
                                  _timeWeightedScoreValue ??
                                  widget.initialScore.toDouble();
                              return LinearGradient(
                                colors: getGradientForScore(score.round()),
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds);
                            },
                            child: Text(
                              _timeWeightedScoreString,
                              style: const TextStyle(
                                fontSize: 50,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          ShaderMask(
                            shaderCallback: (final Rect bounds) {
                              final double score =
                                  _timeWeightedScoreValue ??
                                  widget.initialScore.toDouble();
                              return LinearGradient(
                                colors: getGradientForScore(score.round()),
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds);
                            },
                            child: Text(
                              letterScore(
                                (_timeWeightedScoreValue ??
                                        widget.initialScore.toDouble())
                                    .round(),
                              ),
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Session Low',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          ShaderMask(
                            shaderCallback: (final Rect bounds) =>
                                LinearGradient(
                                  colors: getGradientForScore(
                                    widget.sessionLow,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds),
                            child: Text(
                              widget.sessionLow.toString(),
                              style: const TextStyle(
                                fontSize: 50,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ShaderMask(
                            shaderCallback: (final Rect bounds) =>
                                LinearGradient(
                                  colors: getGradientForScore(
                                    widget.sessionLow,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds),
                            child: Text(
                              letterScore(widget.sessionLow),
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What do you feel the consent score should be?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ShaderMask(
                              shaderCallback: (final Rect bounds) {
                                final int score =
                                    int.tryParse(
                                      _consentScoreController.text,
                                    ) ??
                                    widget.eventScore;
                                return LinearGradient(
                                  colors: getGradientForScore(score),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds);
                              },
                              child: IgnorePointer(
                                child: Text(
                                  _consentScoreController.text.isEmpty
                                      ? ''
                                      : _consentScoreController.text,
                                  style: const TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            TextFormField(
                              controller: _consentScoreController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                color: Colors.transparent,
                              ),
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                hintText: '${widget.sessionLow}',
                              ),
                              onChanged: (_) => _validateConsentScore(),
                              textAlign: TextAlign.center,
                              cursorColor: Colors.deepOrange,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ShaderMask(
                        shaderCallback: (final Rect bounds) {
                          final int score =
                              int.tryParse(_consentScoreController.text) ??
                              widget.eventScore;
                          return LinearGradient(
                            colors: getGradientForScore(score),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds);
                        },
                        child: Text(
                          letterScore(
                            int.tryParse(_consentScoreController.text) ??
                                widget.eventScore,
                          ),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _consentScoreError ?? '',
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Condom Check *',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<CondomCheckOption>(
                  value: _condomOption,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8F8F8),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    hintText: 'Select condom check status',
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: CondomCheckOption.checked,
                      child: Text(
                        'We checked the condom together for tears or breakage',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    DropdownMenuItem(
                      value: CondomCheckOption.notUsed,
                      child: Text(
                        'No condom used',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    DropdownMenuItem(
                      value: CondomCheckOption.forgotToCheck,
                      child: Text(
                        'We forgot to check',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                  onChanged: (final val) => setState(() => _condomOption = val),
                  validator: (final value) {
                    if (value == null) {
                      return 'Please select a condom check option';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Safewords with timepoints
            const Text(
              'Safewords Used',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (widget.safewordEvents.isEmpty)
              const Text('No safewords used.')
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Safeword')),
                    DataColumn(label: Text('Score')),
                    DataColumn(label: Text('Score Change')),
                    DataColumn(label: Text('Timepoint')),
                  ],
                  rows: widget.safewordEvents
                      .map(
                        (final e) => DataRow(
                          cells: [
                            DataCell(Text(e.safeword)),
                            DataCell(Text(e.score.toString())),
                            DataCell(
                              Text(_scoreChange(e.scoreBefore, e.score)),
                            ),
                            DataCell(Text(_formatDuration(e.timepoint))),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 32),
            // Elapsed time
            Row(
              children: [
                const Text(
                  'Total Time Elapsed:',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDuration(widget.elapsedTime),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Initial score (less prominent)
            Row(
              children: [
                const Text('Initial Score:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  widget.initialScore.toString(),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            // Session location as clickable link
            if (_sessionLocation != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Location:', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showLocationDetailsDialog(),
                    child: Text(
                      _sessionLocation!.name ?? 'Unknown Location',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 40),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isFormValid
                      ? () async {
                          _validateConsentScore();
                          if (!_isFormValid || !mounted) {
                            return;
                          }

                          // Capture navigator before async operation
                          final navigator = Navigator.of(context);

                          // Save session summary data to database
                          await _saveSessionSummaryData();

                          if (!mounted) {
                            return;
                          }
                          await navigator.pushReplacementNamed(
                            '/afternoonAfter',
                            arguments: {
                              'consentSessionId': widget.consentSessionId,
                              'eventEndTime': widget.eventEndTime,
                              'finalEventScore': widget.eventScore,
                              'userConsentScore': _userConsentScore,
                            },
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text(
                    'Save & Finish Afternoon After Report Early',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isFormValid
                      ? () async {
                          _validateConsentScore();
                          if (!_isFormValid || !mounted) {
                            return;
                          }

                          // Capture navigator before async operation
                          final navigator = Navigator.of(context);

                          // Save session summary data to database
                          await _saveSessionSummaryData();

                          if (!mounted) {
                            return;
                          }
                          await navigator.pushNamedAndRemoveUntil(
                            '/root',
                            (final route) => false,
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('Save & Return to Home Screen'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static String _formatDuration(final Duration d) {
    String twoDigits(final int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    final hours = d.inHours;
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }

  static String _scoreChange(final int before, final int after) {
    final diff = after - before;
    if (diff >= 0) {
      return '+$diff';
    }
    if (diff < 0) {
      return '$diff';
    }
    return '0';
  }

  static String _timeWeightedScore(
    final List<SafewordEvent> events,
    final int initialScore,
    final Duration elapsedTime,
  ) {
    if (elapsedTime.inMilliseconds <= 0) {
      return initialScore.toStringAsFixed(1);
    }
    if (events.isEmpty) {
      return initialScore.toStringAsFixed(1);
    }
    // Defensive: sort events by timepoint
    final sortedEvents = [...events]
      ..sort((final a, final b) => a.timepoint.compareTo(b.timepoint));
    double weightedSum = 0;
    int prevScore = initialScore;
    int prevMillis = 0;
    for (final e in sortedEvents) {
      final interval = e.timepoint.inMilliseconds - prevMillis;
      if (interval < 0) {
        continue; // skip invalid intervals
      }
      weightedSum += prevScore * interval;
      prevScore = e.score;
      prevMillis = e.timepoint.inMilliseconds;
    }
    final lastInterval = elapsedTime.inMilliseconds - prevMillis;
    if (lastInterval > 0) {
      weightedSum += prevScore * lastInterval;
    }
    final double avg = weightedSum / elapsedTime.inMilliseconds;
    if (avg.isNaN || avg.isInfinite || avg < 0) {
      return 'Invalid';
    }
    return avg.toStringAsFixed(1);
  }
}

class SafewordEvent {
  SafewordEvent({
    required this.safeword,
    required this.timestamp,
    required this.timepoint,
    required this.scoreBefore,
    required this.score,
    required this.sessionId,
  });
  final String safeword;
  final DateTime timestamp;
  final Duration timepoint;
  final int scoreBefore;
  final int score;
  final String sessionId;
}
