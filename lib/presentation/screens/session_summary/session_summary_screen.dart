// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:steadyyes/presentation/screens/session_summary/schedule_afternoon_after.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/presentation/screens/session_summary/consent_score_validator.dart';
import 'package:steadyyes/models/mode_stats.dart';
import 'package:steadyyes/utilities/scores.dart';
import 'package:steadyyes/cubit/consent_session/consent_session_cubit.dart';

class SessionSummaryScreen extends StatefulWidget {
  /// Use this in your route table: '/sessionSummary': (context) => SessionSummaryScreen.fromRoute(context)
  static Widget routeBuilder(BuildContext context) =>
      SessionSummaryScreen.fromRoute(context);
  final int eventScore;
  final int initialScore;
  final int sessionLow;
  final List<SafewordEvent> safewordEvents;
  final Duration elapsedTime;
  final DateTime eventEndTime;
  final String consentSessionId;

  const SessionSummaryScreen({
    super.key,
    required this.eventScore,
    required this.initialScore,
    required this.sessionLow,
    required this.safewordEvents,
    required this.elapsedTime,
    required this.eventEndTime,
    required this.consentSessionId,
  });

  /// Factory to build from ModalRoute arguments
  static SessionSummaryScreen fromRoute(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final int eventScore = args['eventScore'] as int;
    final int initialScore = args['initialScore'] as int;
    final int sessionLow = args['sessionLow'] as int;
    final List<dynamic> safewordEventsRaw = args['safewordEvents'] as List<dynamic>;
    final String consentSessionId = args['consentSessionId'] as String;
    final List<SafewordEvent> safewordEvents = safewordEventsRaw
        .map(
          (e) => SafewordEvent(
            safeword: e['safeword'] as String,
            timestamp: DateTime.parse(e['timestamp'] as String),
            timepoint: Duration(seconds: e['timepoint'] as int),
            scoreBefore: e['scoreBefore'] as int,
            score: e['score'] as int,
            sessionId: e['sessionId'] as String,
          ),
        )
        .where((event) => event.sessionId == consentSessionId)
        .toList();
    // Parse eventEndTime robustly
    final dynamic eventEndTimeRaw = args['eventEndTime'];
    late final DateTime eventEndTime;
    if (eventEndTimeRaw is DateTime) {
      eventEndTime = eventEndTimeRaw;
    } else if (eventEndTimeRaw is String) {
      eventEndTime = DateTime.parse(eventEndTimeRaw);
    } else {
      throw Exception('eventEndTime is not a DateTime or String');
    }

    // Parse elapsedTime robustly (if needed, otherwise keep as is)
    final elapsedTimeRaw = args['elapsedTime'];
    late final Duration elapsedTime;
    if (elapsedTimeRaw is Duration) {
      elapsedTime = elapsedTimeRaw;
    } else if (elapsedTimeRaw is int) {
      // If passed as milliseconds
      elapsedTime = Duration(milliseconds: elapsedTimeRaw);
    } else if (elapsedTimeRaw is String) {
      // If passed as ISO 8601 duration string (rare)
      elapsedTime = Duration(milliseconds: int.parse(elapsedTimeRaw));
    } else {
      throw Exception('elapsedTime is not a Duration, int, or String');
    }

    AfternoonAfterScheduler.scheduleCheckIn(
      consentSessionId: consentSessionId,
      eventEndTime: eventEndTime,
      finalEventScore: eventScore,
    );

    return SessionSummaryScreen(
      eventScore: eventScore,
      initialScore: initialScore,
      sessionLow: sessionLow,
      safewordEvents: safewordEvents,
      elapsedTime: elapsedTime,
      eventEndTime: eventEndTime,
      consentSessionId: consentSessionId,
    );
  }

  @override
  SessionSummaryScreenState createState() => SessionSummaryScreenState();
}

enum CondomCheckOption { checked, notUsed }

class SessionSummaryScreenState extends State<SessionSummaryScreen> {
  CondomCheckOption? _condomOption;

  final TextEditingController _consentScoreController = TextEditingController();
  String? _consentScoreError;
  int? _userConsentScore;
  int get _maxScorePerMode => maxScorePerMode(_consentMode);
  late String _consentMode;
  late String _timeWeightedScoreString;
  late double? _timeWeightedScoreValue;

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
    final error = ConsentScoreValidator.validateScore(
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
    if (!_isFormValid) return;

    // Convert condom option to string
    String? condomCheck;
    if (_condomOption == CondomCheckOption.checked) {
      condomCheck = 'checked';
    } else if (_condomOption == CondomCheckOption.notUsed) {
      condomCheck = 'not_used';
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

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: 'Session Summary',
      canGoBack: false,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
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
                              shaderCallback: (Rect bounds) {
                                return LinearGradient(
                                  colors: getGradientForScore(
                                    widget.eventScore,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds);
                              },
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
                              shaderCallback: (Rect bounds) {
                                return LinearGradient(
                                  colors: getGradientForScore(
                                    widget.eventScore,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds);
                              },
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
                              shaderCallback: (Rect bounds) {
                                double score =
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
                              shaderCallback: (Rect bounds) {
                                double score =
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
                              shaderCallback: (Rect bounds) {
                                return LinearGradient(
                                  colors: getGradientForScore(
                                    widget.sessionLow,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds);
                              },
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
                              shaderCallback: (Rect bounds) {
                                return LinearGradient(
                                  colors: getGradientForScore(
                                    widget.sessionLow,
                                  ),
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ).createShader(bounds);
                              },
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
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'What do you feel the consent score should be?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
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
                                shaderCallback: (Rect bounds) {
                                  int score =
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
                                  border: OutlineInputBorder(),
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
                          shaderCallback: (Rect bounds) {
                            int score =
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
                children: [
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    color: const Color(0xFFF8F8F8),
                    margin: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 0,
                    ),
                    child: RadioListTile<CondomCheckOption>(
                      value: CondomCheckOption.checked,
                      groupValue: _condomOption,
                      onChanged: (val) => setState(() => _condomOption = val),
                      activeColor: Colors.deepOrange,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 8,
                      ),
                      title: const Text(
                        'We checked the condom together for tears or breakage',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    color: const Color(0xFFF8F8F8),
                    margin: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 0,
                    ),
                    child: RadioListTile<CondomCheckOption>(
                      value: CondomCheckOption.notUsed,
                      groupValue: _condomOption,
                      onChanged: (val) => setState(() => _condomOption = val),
                      activeColor: Colors.deepOrange,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 8,
                      ),
                      title: const Text(
                        'No condom used',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
              widget.safewordEvents.isEmpty
                  ? const Text('No safewords used.')
                  : SingleChildScrollView(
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
                              (e) => DataRow(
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
              const SizedBox(height: 40),
              Center(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isFormValid
                        ? () async {
                            _validateConsentScore();
                            if (!_isFormValid || !mounted) return;

                            // Capture navigator before async operation
                            final navigator = Navigator.of(context);

                            // Save session summary data to database
                            await _saveSessionSummaryData();

                            if (!mounted) return;
                            navigator.pushReplacementNamed(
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
                            if (!_isFormValid || !mounted) return;

                            // Capture navigator before async operation
                            final navigator = Navigator.of(context);

                            // Save session summary data to database
                            await _saveSessionSummaryData();

                            if (!mounted) return;
                            navigator.pushNamedAndRemoveUntil(
                              '/root',
                              (route) => false,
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
  }

  static String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    final hours = d.inHours;
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }

  static String _scoreChange(int before, int after) {
    final diff = after - before;
    if (diff >= 0) return '+$diff';
    if (diff < 0) return '$diff';
    return '0';
  }

  static String _timeWeightedScore(
    List<SafewordEvent> events,
    int initialScore,
    Duration elapsedTime,
  ) {
    if (elapsedTime.inMilliseconds <= 0) return initialScore.toStringAsFixed(1);
    if (events.isEmpty) {
      return initialScore.toStringAsFixed(1);
    }
    // Defensive: sort events by timepoint
    final sortedEvents = [...events]
      ..sort((a, b) => a.timepoint.compareTo(b.timepoint));
    double weightedSum = 0;
    int prevScore = initialScore;
    int prevMillis = 0;
    for (final e in sortedEvents) {
      final interval = e.timepoint.inMilliseconds - prevMillis;
      if (interval < 0) continue; // skip invalid intervals
      weightedSum += prevScore * interval;
      prevScore = e.score;
      prevMillis = e.timepoint.inMilliseconds;
    }
    final lastInterval = elapsedTime.inMilliseconds - prevMillis;
    if (lastInterval > 0) {
      weightedSum += prevScore * lastInterval;
    }
    double avg = weightedSum / elapsedTime.inMilliseconds;
    if (avg.isNaN || avg.isInfinite || avg < 0) return 'Invalid';
    return avg.toStringAsFixed(1);
  }
}

class SafewordEvent {
  final String safeword;
  final DateTime timestamp;
  final Duration timepoint;
  final int scoreBefore;
  final int score;
  final String sessionId;

  SafewordEvent({
    required this.safeword,
    required this.timestamp,
    required this.timepoint,
    required this.scoreBefore,
    required this.score,
    required this.sessionId,
  });
}
