// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// Project imports:
import 'package:steadyyes/cubit/consent_history/consent_history_cubit.dart';
import 'package:steadyyes/cubit/consent_history/consent_history_state.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_cubit.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/presentation/widgets/retention_slider_widget.dart';
import 'package:steadyyes/utilities/scores.dart';

class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({super.key, this.sessionId});
  final String? sessionId;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  @override
  void initState() {
    super.initState();

    // Load session if sessionId is provided
    if (widget.sessionId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ConsentHistoryCubit>().loadSessionDetail(
          widget.sessionId!,
        );
      });
    }

    // Mark session as viewed after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = context.read<ConsentHistoryCubit>().state.selectedSession;
      if (session != null) {
        // Mark session as viewed for retention tracking
        context.read<RetentionManagementCubit>().markSessionViewed(
          session.sessionId,
        );
      }
    });
  }

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ConsentHistoryCubit, ConsentHistoryState>(
        builder: (final context, final state) {
          if (state.isLoading) {
            return Scaffold(
              appBar: AppBar(title: const Text('Session Details')),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (state.error != null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Session Details')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${state.error}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (widget.sessionId != null) {
                          context.read<ConsentHistoryCubit>().loadSessionDetail(
                            widget.sessionId!,
                          );
                        }
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final session = state.selectedSession;

          if (session == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Session Details')),
              body: const Center(child: Text('No session selected')),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text('Session Details'),
              actions: [
                PopupMenuButton<String>(
                  onSelected: (final value) =>
                      _handleMenuAction(context, value, session),
                  itemBuilder: (final context) => [
                    const PopupMenuItem(
                      value: 'export',
                      child: Row(
                        children: [
                          Icon(Icons.download, size: 20),
                          SizedBox(width: 8),
                          Text('Export'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'retention',
                      child: Row(
                        children: [
                          Icon(Icons.schedule, size: 20),
                          SizedBox(width: 8),
                          Text('Retention Settings'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Session Header
                  _SessionHeader(session: session),

                  // Score Overview
                  _ScoreOverview(session: session),

                  // Score Progression Chart
                  _ScoreProgressionChart(
                    session: session,
                    safewordEvents: state.safewordEvents,
                  ),

                  // Safeword Timeline
                  if (state.safewordEvents.isNotEmpty)
                    _SafewordTimeline(events: state.safewordEvents),

                  // Afternoon After Data
                  if (session.afternoonAfterData != null)
                    _AfternoonAfterSection(data: session.afternoonAfterData!),

                  // Conflict Recordings
                  if (state.conflictRecordings.isNotEmpty)
                    _ConflictRecordingsSection(
                      recordings: state.conflictRecordings,
                    ),

                  // Session Notes
                  if (session.notes != null && session.notes!.isNotEmpty)
                    _NotesSection(notes: session.notes!),

                  // Session Insights
                  _SessionInsights(
                    session: session,
                    safewordEvents: state.safewordEvents,
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      );

  void _handleMenuAction(
    final BuildContext context,
    final String action,
    final ConsentSession session,
  ) {
    switch (action) {
      case 'export':
        _exportSession(context, session.sessionId);
      case 'retention':
        _showRetentionSettings(context, session);
      case 'delete':
        _confirmDelete(context, session.sessionId);
    }
  }

  Future<void> _exportSession(
    final BuildContext context,
    final String sessionId,
  ) async {
    try {
      final cubit = context.read<ConsentHistoryCubit>();
      final exportData = await cubit.exportSessionData(sessionId);

      // Check if context is still mounted after async operation
      if (!context.mounted) {
        return;
      }

      // Share the export data using SharePlus
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          text: exportData,
          subject: 'Consent Session Export - $sessionId',
          sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to export: $e')));
      }
    }
  }

  void _showRetentionSettings(
    final BuildContext context,
    final ConsentSession session,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (final sheetContext) =>
          BlocBuilder<RetentionManagementCubit, RetentionManagementState>(
            builder: (final context, final retentionState) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session Retention Override',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Set a custom retention period for this specific session. This will override global and partner settings.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  RetentionSliderWidget(
                    currentPeriod: session.retentionOverride != null
                        ? RetentionPeriod.values.firstWhere(
                            (final p) =>
                                p.toString() == session.retentionOverride,
                            orElse: () => RetentionPeriod.sixMonths,
                          )
                        : null,
                    onPeriodChanged: (final period) {
                      // Update session retention override
                      context
                          .read<RetentionManagementCubit>()
                          .updateSessionRetention(session.sessionId, period);
                      Navigator.of(sheetContext).pop();
                    },
                    showDescription: true,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
    );
  }

  void _confirmDelete(final BuildContext context, final String sessionId) {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Delete Session?'),
        content: const Text(
          'This will permanently delete this session and all associated data. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await context.read<ConsentHistoryCubit>().deleteSession(
                sessionId,
              );
              if (context.mounted) {
                Navigator.of(context).pop(); // Go back to history screen
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// Session Header Widget
class _SessionHeader extends StatelessWidget {
  const _SessionHeader({required this.session});
  final ConsentSession session;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final duration = Duration(milliseconds: session.durationMs);

    return Container(
      padding: const EdgeInsets.all(16),
      color: theme.colorScheme.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            session.consentMode,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: theme.colorScheme.onPrimaryContainer.withValues(
                  alpha: 0.8,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                DateFormat.yMMMMd().add_jm().format(session.startTime),
                style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer.withValues(
                    alpha: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.timer,
                size: 16,
                color: theme.colorScheme.onPrimaryContainer.withValues(
                  alpha: 0.8,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${duration.inHours}h ${duration.inMinutes % 60}m',
                style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer.withValues(
                    alpha: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Score Overview Widget
class _ScoreOverview extends StatelessWidget {
  const _ScoreOverview({required this.session});
  final ConsentSession session;

  @override
  Widget build(final BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Score Overview', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _ScoreCard(label: 'Initial', score: session.initialScore),
            _ScoreCard(
              label: 'Final',
              score: session.sessionFinalScore,
              isPrimary: true,
            ),
            _ScoreCard(label: 'Lowest', score: session.sessionLow, isLow: true),
          ],
        ),
        if (session.userRatedFinalScore != null ||
            session.partnerRatedFinalScore != null)
          const SizedBox(height: 16),
        if (session.userRatedFinalScore != null ||
            session.partnerRatedFinalScore != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (session.userRatedFinalScore != null)
                _ScoreCard(
                  label: 'User Rated',
                  score: session.userRatedFinalScore!,
                ),
              if (session.partnerRatedFinalScore != null)
                _ScoreCard(
                  label: 'Partner Rated',
                  score: session.partnerRatedFinalScore!,
                ),
              if (session.timeWeightedScore != null)
                _ScoreCard(
                  label: 'Time Weighted',
                  score: session.timeWeightedScore!.round(),
                ),
            ],
          ),
      ],
    ),
  );
}

// Individual Score Card
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.label,
    required this.score,
    this.isPrimary = false,
    this.isLow = false,
  });
  final String label;
  final int score;
  final bool isPrimary;
  final bool isLow;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final grade = getLetterGrade(score);
    final color = isLow ? Colors.orange : _getScoreColor(score);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPrimary ? color.withValues(alpha: 0.2) : null,
        border: Border.all(
          color: isPrimary ? color : theme.dividerColor,
          width: isPrimary ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            grade,
            style: TextStyle(
              fontSize: isPrimary ? 28 : 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(score.toString(), style: theme.textTheme.bodyMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(final int score) {
    if (score >= 180) {
      return Colors.green;
    }
    if (score >= 160) {
      return Colors.blue;
    }
    if (score >= 140) {
      return Colors.orange;
    }
    return Colors.red;
  }
}

// Score Progression Chart
class _ScoreProgressionChart extends StatelessWidget {
  const _ScoreProgressionChart({
    required this.session,
    required this.safewordEvents,
  });
  final ConsentSession session;
  final List<SafewordEventRecord> safewordEvents;

  @override
  Widget build(final BuildContext context) {
    if (safewordEvents.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Score Progression',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (final value, final meta) => Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (final value, final meta) {
                        if (value == 0) {
                          return const Text('Start');
                        }
                        if (value == session.durationMs.toDouble()) {
                          return const Text('End');
                        }
                        final minutes = (value / 60000).round();
                        return Text('${minutes}m');
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(show: true),
                minX: 0,
                maxX: session.durationMs.toDouble(),
                minY: (session.sessionLow - 10).toDouble().clamp(
                  0,
                  double.infinity,
                ),
                maxY: 110,
                lineBarsData: [
                  LineChartBarData(
                    spots: _generateSpots(),
                    isCurved: true,
                    color: Theme.of(context).colorScheme.primary,
                    barWidth: 3,
                    dotData: FlDotData(
                      getDotPainter:
                          (
                            final spot,
                            final percent,
                            final barData,
                            final index,
                          ) {
                            // Show dots for safeword events
                            final event = _getEventAtTimepoint(spot.x.toInt());
                            if (event != null) {
                              return FlDotCirclePainter(
                                radius: 6,
                                color: _getSafewordColor(
                                  event.safewordType ?? '',
                                ),
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              );
                            }
                            return FlDotCirclePainter(
                              radius: 3,
                              color: Theme.of(context).colorScheme.primary,
                            );
                          },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _generateSpots() {
    final spots = <FlSpot>[];

    // Add initial score
    spots.add(FlSpot(0, session.initialScore.toDouble()));

    // Add safeword event scores
    for (final event in safewordEvents) {
      spots.add(
        FlSpot(event.timepointMs.toDouble(), event.scoreAfter.toDouble()),
      );
    }

    // Add final score
    spots.add(
      FlSpot(
        session.durationMs.toDouble(),
        session.sessionFinalScore.toDouble(),
      ),
    );

    // Sort by time
    spots.sort((final a, final b) => a.x.compareTo(b.x));

    return spots;
  }

  SafewordEventRecord? _getEventAtTimepoint(final int timepointMs) {
    try {
      return safewordEvents.firstWhere(
        (final e) => e.timepointMs == timepointMs,
      );
    } catch (_) {
      return null;
    }
  }

  Color _getSafewordColor(final String type) {
    switch (type) {
      case 'positive':
        return Colors.green;
      case 'yellow':
        return Colors.orange;
      case 'red':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// Safeword Timeline
class _SafewordTimeline extends StatelessWidget {
  const _SafewordTimeline({required this.events});
  final List<SafewordEventRecord> events;

  @override
  Widget build(final BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Safeword Timeline',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ...events.map((final event) => _SafewordEventTile(event: event)),
      ],
    ),
  );
}

// Individual Safeword Event Tile
class _SafewordEventTile extends StatelessWidget {
  const _SafewordEventTile({required this.event});
  final SafewordEventRecord event;

  @override
  Widget build(final BuildContext context) {
    final color = _getSafewordColor(event.safewordType ?? '');
    final minutes = event.timepointMs ~/ 60000;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.1),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, color: color, size: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.safeword.toUpperCase(),
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                Text(
                  'At ${minutes}m • ${event.scoreBefore} → ${event.scoreAfter}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${event.scoreAfter > event.scoreBefore ? '+' : ''}${event.scoreAfter - event.scoreBefore}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: event.scoreAfter > event.scoreBefore
                  ? Colors.green
                  : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSafewordColor(final String type) {
    switch (type) {
      case 'positive':
        return Colors.green;
      case 'yellow':
        return Colors.orange;
      case 'red':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// Afternoon After Section
class _AfternoonAfterSection extends StatelessWidget {
  const _AfternoonAfterSection({required this.data});
  final String data;

  @override
  Widget build(final BuildContext context) {
    final Map<String, dynamic> afternoonData;
    try {
      afternoonData = jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Afternoon After Check-in',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (afternoonData['consentStrength'] != null)
            _MetricRow(
              label: 'Consent Strength',
              value: afternoonData['consentStrength'],
              maxValue: 10,
            ),
          if (afternoonData['pressure'] != null)
            _MetricRow(
              label: 'Pressure Level',
              value: afternoonData['pressure'],
              maxValue: 10,
              isInverse: true,
            ),
          if (afternoonData['communication'] != null)
            _MetricRow(
              label: 'Communication',
              value: afternoonData['communication'],
              maxValue: 10,
            ),
          if (afternoonData['emotionalSafety'] != null)
            _MetricRow(
              label: 'Emotional Safety',
              value: afternoonData['emotionalSafety'],
              maxValue: 10,
            ),
        ],
      ),
    );
  }
}

// Metric Row Widget
class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.maxValue,
    this.isInverse = false,
  });
  final String label;
  final dynamic value;
  final int maxValue;
  final bool isInverse;

  @override
  Widget build(final BuildContext context) {
    final int intValue;
    if (value is int) {
      intValue = value as int;
    } else if (value is double) {
      intValue = (value as double).toInt();
    } else {
      intValue = 0; // fallback for unexpected types
    }
    final double progress = intValue.toDouble() / maxValue.toDouble();
    final color = isInverse
        ? (progress < 0.3
              ? Colors.green
              : (progress < 0.7 ? Colors.orange : Colors.red))
        : (progress > 0.7
              ? Colors.green
              : (progress > 0.3 ? Colors.orange : Colors.red));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label)),
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: color.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(color),
                  minHeight: 20,
                ),
                Center(
                  child: Text(
                    '$intValue / $maxValue',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Conflict Recordings Section
class _ConflictRecordingsSection extends StatefulWidget {
  const _ConflictRecordingsSection({required this.recordings});
  final List<ConflictRecording> recordings;

  @override
  State<_ConflictRecordingsSection> createState() =>
      _ConflictRecordingsSectionState();
}

class _ConflictRecordingsSectionState
    extends State<_ConflictRecordingsSection> {
  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  bool _isPlayerInitialized = false;
  String? _currentlyPlaying;
  PlayerState _playerState = PlayerState.isStopped;
  double _playbackProgress = 0;
  Duration _playbackDuration = Duration.zero;
  Duration _playbackPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      debugPrint('Initializing audio player...');

      // Open the audio session
      await _player.openPlayer();

      // Configure the audio session for playback
      await _player.setSubscriptionDuration(const Duration(milliseconds: 100));

      // Set up progress listener
      _player.onProgress!.listen((final event) {
        if (mounted) {
          setState(() {
            _playbackPosition = event.position;
            _playbackDuration = event.duration;
            if (_playbackDuration.inMilliseconds > 0) {
              _playbackProgress =
                  _playbackPosition.inMilliseconds /
                  _playbackDuration.inMilliseconds;
            }
          });
        }
      });

      setState(() {
        _isPlayerInitialized = true;
      });

      debugPrint('Audio player initialized successfully');
    } catch (e) {
      debugPrint('Error initializing audio player: $e');
      // Try to show more detailed error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize audio player: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _stopPlayback();
    _player.closePlayer();
    super.dispose();
  }

  Future<void> _playRecording(final ConflictRecording recording) async {
    if (!_isPlayerInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio player not initialized')),
      );
      return;
    }

    try {
      // Stop any current playback
      if (_currentlyPlaying != null) {
        await _stopPlayback();
      }

      // Get the proper file path
      String filePath = recording.filePath;

      // If the path is relative, make it absolute using app documents directory
      if (!filePath.startsWith('/')) {
        final Directory appDocDir = await getApplicationDocumentsDirectory();
        filePath = '${appDocDir.path}/$filePath';
      }

      // Check if file exists
      final file = File(filePath);
      if (!file.existsSync()) {
        debugPrint('Recording file not found at: $filePath');
        // Try alternative paths
        final Directory tempDir = await getTemporaryDirectory();
        final altPath = '${tempDir.path}/${recording.filePath.split('/').last}';
        final altFile = File(altPath);

        if (altFile.existsSync()) {
          filePath = altPath;
          debugPrint('Found recording at alternative path: $filePath');
        } else {
          throw Exception('Recording file not found');
        }
      }

      setState(() {
        _currentlyPlaying = recording.filePath;
        _playerState = PlayerState.isPlaying;
      });

      debugPrint('Playing recording from: $filePath');

      await _player.startPlayer(
        fromURI: filePath,
        codec: Codec.defaultCodec,
        whenFinished: () {
          setState(() {
            _currentlyPlaying = null;
            _playerState = PlayerState.isStopped;
            _playbackProgress = 0.0;
          });
        },
      );
    } catch (e) {
      debugPrint('Error playing recording: $e');
      debugPrint('Original file path: ${recording.filePath}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error playing recording: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      setState(() {
        _currentlyPlaying = null;
        _playerState = PlayerState.isStopped;
      });
    }
  }

  Future<void> _pausePlayback() async {
    if (_player.isPaused || _player.isStopped) {
      return;
    }

    await _player.pausePlayer();
    setState(() {
      _playerState = PlayerState.isPaused;
    });
  }

  Future<void> _resumePlayback() async {
    await _player.resumePlayer();
    setState(() {
      _playerState = PlayerState.isPlaying;
    });
  }

  Future<void> _stopPlayback() async {
    if (_player.isStopped) {
      return;
    }

    await _player.stopPlayer();
    setState(() {
      _currentlyPlaying = null;
      _playerState = PlayerState.isStopped;
      _playbackProgress = 0.0;
      _playbackPosition = Duration.zero;
      _playbackDuration = Duration.zero;
    });
  }

  @override
  Widget build(final BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Conflict Recordings',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ...widget.recordings.map((final recording) {
          final isPlaying = _currentlyPlaying == recording.filePath;
          final isPaused = isPlaying && _playerState == PlayerState.isPaused;

          return Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    isPlaying ? Icons.volume_up : Icons.mic,
                    color: isPlaying
                        ? Theme.of(context).colorScheme.primary
                        : Colors.red,
                  ),
                  title: Text(recording.displayName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Duration: ${_formatDuration(recording)}'),
                      if (isPlaying)
                        Text(
                          '${_formatTime(_playbackPosition)} / ${_formatTime(_playbackDuration)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isPlaying && !isPaused)
                        IconButton(
                          icon: const Icon(Icons.pause),
                          onPressed: _pausePlayback,
                        )
                      else if (isPaused)
                        IconButton(
                          icon: const Icon(Icons.play_arrow),
                          onPressed: _resumePlayback,
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.play_arrow),
                          onPressed: () => _playRecording(recording),
                        ),
                      if (isPlaying)
                        IconButton(
                          icon: const Icon(Icons.stop),
                          onPressed: _stopPlayback,
                        ),
                    ],
                  ),
                ),
                if (isPlaying)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: LinearProgressIndicator(
                      value: _playbackProgress,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
        if (!_isPlayerInitialized)
          const Card(
            child: ListTile(
              leading: Icon(Icons.warning, color: Colors.orange),
              title: Text('Audio player not initialized'),
              subtitle: Text('Check permissions and try again'),
            ),
          ),
      ],
    ),
  );

  String _formatDuration(final ConflictRecording recording) {
    if (recording.recordingEnd == null) {
      return 'Unknown';
    }
    final duration = recording.recordingEnd!.difference(
      recording.recordingStart,
    );
    return '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  String _formatTime(final Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

// Notes Section
class _NotesSection extends StatelessWidget {
  const _NotesSection({required this.notes});
  final String notes;

  @override
  Widget build(final BuildContext context) => Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.notes,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              'Session Notes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(notes),
      ],
    ),
  );
}

// Session Insights
class _SessionInsights extends StatelessWidget {
  const _SessionInsights({required this.session, required this.safewordEvents});
  final ConsentSession session;
  final List<SafewordEventRecord> safewordEvents;

  @override
  Widget build(final BuildContext context) {
    final scoreImprovement = session.sessionFinalScore - session.initialScore;
    final positiveEvents = safewordEvents
        .where((final e) => e.safewordType == 'positive')
        .length;
    final yellowEvents = safewordEvents
        .where((final e) => e.safewordType == 'yellow')
        .length;
    final redEvents = safewordEvents
        .where((final e) => e.safewordType == 'red')
        .length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session Insights',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _InsightTile(
            icon: scoreImprovement >= 0
                ? Icons.trending_up
                : Icons.trending_down,
            title: 'Score Change',
            value:
                '${scoreImprovement >= 0 ? '+' : ''}$scoreImprovement points',
            color: scoreImprovement >= 0 ? Colors.green : Colors.red,
          ),
          if (positiveEvents > 0)
            _InsightTile(
              icon: Icons.thumb_up,
              title: 'Positive Moments',
              value: '$positiveEvents green lights',
              color: Colors.green,
            ),
          if (yellowEvents > 0)
            _InsightTile(
              icon: Icons.warning,
              title: 'Caution Moments',
              value: '$yellowEvents yellow lights',
              color: Colors.orange,
            ),
          if (redEvents > 0)
            _InsightTile(
              icon: Icons.stop,
              title: 'Stop Moments',
              value: '$redEvents red lights',
              color: Colors.red,
            ),
        ],
      ),
    );
  }
}

// Insight Tile
class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              Text(
                value,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
