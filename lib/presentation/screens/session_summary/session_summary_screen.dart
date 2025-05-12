import 'package:flutter/material.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/utilities/grades.dart';

class SessionSummaryScreen extends StatelessWidget {
  /// Use this in your route table: '/sessionsummary': (context) => SessionSummaryScreen.fromRoute(context)
  static Widget routeBuilder(BuildContext context) =>
      SessionSummaryScreen.fromRoute(context);
  final int eventGrade;
  final int initialGrade;
  final List<SafewordEvent> safewordEvents;
  final Duration elapsedTime;

  const SessionSummaryScreen({
    Key? key,
    required this.eventGrade,
    required this.initialGrade,
    required this.safewordEvents,
    required this.elapsedTime,
  }) : super(key: key);

  /// Factory to build from ModalRoute arguments
  static SessionSummaryScreen fromRoute(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final int eventGrade = args['eventGrade'] as int;
    final int initialGrade = args['initialGrade'] as int;
    final List safewordEventsRaw = args['safewordEvents'] as List;
    final List<SafewordEvent> safewordEvents =
        safewordEventsRaw
            .map(
              (e) => SafewordEvent(
                safeword: e['safeword'] as String,
                timestamp: DateTime.parse(e['timestamp'] as String),
                timepoint: Duration(seconds: e['timepoint'] as int),
                gradeBefore: e['gradeBefore'] as int,
                grade: e['grade'] as int,
              ),
            )
            .toList();
    final Duration elapsedTime = Duration(seconds: args['elapsedTime'] as int);
    return SessionSummaryScreen(
      eventGrade: eventGrade,
      initialGrade: initialGrade,
      safewordEvents: safewordEvents,
      elapsedTime: elapsedTime,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: 'Session Summary',
      canGoBack: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Prominent event grade
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Event Final',
                      style: TextStyle(
                        fontSize: 24,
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
                              colors: getGradientForGrade(eventGrade),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds);
                          },
                          child: Text(
                            eventGrade.toString(),
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return LinearGradient(
                              colors: getGradientForGrade(eventGrade),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds);
                          },
                          child: Text(
                            letterGrade(eventGrade),
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Time-Weighted Score',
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
                                double.tryParse(
                                  _timeWeightedScore(
                                    safewordEvents,
                                    initialGrade,
                                    elapsedTime,
                                  ),
                                ) ??
                                initialGrade.toDouble();
                            return LinearGradient(
                              colors: getGradientForGrade(score.round()),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds);
                          },
                          child: Text(
                            _timeWeightedScore(
                              safewordEvents,
                              initialGrade,
                              elapsedTime,
                            ),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ShaderMask(
                          shaderCallback: (Rect bounds) {
                            double score =
                                double.tryParse(
                                  _timeWeightedScore(
                                    safewordEvents,
                                    initialGrade,
                                    elapsedTime,
                                  ),
                                ) ??
                                initialGrade.toDouble();
                            return LinearGradient(
                              colors: getGradientForGrade(score.round()),
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds);
                          },
                          child: Text(
                            letterGrade(
                              (double.tryParse(
                                        _timeWeightedScore(
                                          safewordEvents,
                                          initialGrade,
                                          elapsedTime,
                                        ),
                                      ) ??
                                      initialGrade.toDouble())
                                  .round(),
                            ),
                            style: const TextStyle(
                              fontSize: 32,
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
              const SizedBox(height: 32),
              const Text(
                "If you used a condom, remember to check it now together for leaks or breakage",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              // Safewords with timepoints
              const Text(
                'Safewords Used',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              safewordEvents.isEmpty
                  ? const Text('No safewords used.')
                  : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Safeword')),
                        DataColumn(label: Text('Grade')),
                        DataColumn(label: Text('Grade Change')),
                        DataColumn(label: Text('Timepoint')),
                      ],
                      rows:
                          safewordEvents
                              .map(
                                (e) => DataRow(
                                  cells: [
                                    DataCell(Text(e.safeword)),
                                    DataCell(Text(e.grade.toString())),
                                    DataCell(
                                      Text(
                                        _gradeChange(e.gradeBefore, e.grade),
                                      ),
                                    ),
                                    DataCell(
                                      Text(_formatDuration(e.timepoint)),
                                    ),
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
                    _formatDuration(elapsedTime),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              // Initial grade (less prominent)
              Row(
                children: [
                  const Text(
                    'Initial Grade:',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    initialGrade.toString(),
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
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

  static String _gradeChange(int before, int after) {
    final diff = after - before;
    if (diff >= 0) return '+$diff';
    if (diff < 0) return '$diff';
    return '0';
  }

  static String _timeWeightedScore(
    List<SafewordEvent> events,
    int initialGrade,
    Duration elapsedTime,
  ) {
    if (elapsedTime.inMilliseconds == 0) return initialGrade.toStringAsFixed(1);
    if (events.isEmpty) {
      return initialGrade.toStringAsFixed(1);
    }
    double weightedSum = 0;
    int prevGrade = initialGrade;
    int prevMillis = 0;
    for (final e in events) {
      final interval = e.timepoint.inMilliseconds - prevMillis;
      weightedSum += prevGrade * interval;
      prevGrade = e.grade;
      prevMillis = e.timepoint.inMilliseconds;
    }
    // Add the final interval from last event to end
    final lastInterval = elapsedTime.inMilliseconds - prevMillis;
    weightedSum += prevGrade * lastInterval;
    double avg = weightedSum / elapsedTime.inMilliseconds;
    return avg.toStringAsFixed(1);
  }
}

class SafewordEvent {
  final String safeword;
  final DateTime timestamp;
  final Duration timepoint;
  final int gradeBefore;
  final int grade;

  SafewordEvent({
    required this.safeword,
    required this.timestamp,
    required this.timepoint,
    required this.gradeBefore,
    required this.grade,
  });
}
