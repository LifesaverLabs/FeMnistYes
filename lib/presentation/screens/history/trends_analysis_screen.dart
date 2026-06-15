// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
// Project imports:
import 'package:safeword/cubit/consent_history/consent_history_cubit.dart';
import 'package:safeword/cubit/consent_history/consent_history_state.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/presentation/widgets/consent_trend_visualizations.dart';
import 'package:safeword/utilities/scores.dart';
import 'package:share_plus/share_plus.dart';

class TrendsAnalysisScreen extends StatefulWidget {
  const TrendsAnalysisScreen({super.key});

  @override
  State<TrendsAnalysisScreen> createState() => _TrendsAnalysisScreenState();
}

class _TrendsAnalysisScreenState extends State<TrendsAnalysisScreen> {
  String _selectedTimeframe = '3months';
  String? _selectedPartner;
  bool _showAllPartners = true;

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Trends Analysis'),
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: _showFilterDialog,
        ),
        IconButton(icon: const Icon(Icons.share), onPressed: _exportData),
      ],
    ),
    body: BlocBuilder<ConsentHistoryCubit, ConsentHistoryState>(
      builder: (final context, final state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.sessions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.insights,
                  size: 64,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'No data for analysis',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Complete some consent sessions to see trends',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          );
        }

        // Filter sessions based on timeframe and partner
        final filteredSessions = _filterSessions(state.sessions);

        if (filteredSessions.isEmpty) {
          return const Center(
            child: Text('No data available for selected filters'),
          );
        }

        // Calculate safeword monthly data
        final safewordMonthlyData = _calculateSafewordMonthlyData(
          filteredSessions,
          state.safewordEvents,
        );

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Improvement metrics at the top
              ImprovementMetricsCard(
                sessions: filteredSessions,
                title: 'Performance Overview',
              ),

              // Score trend chart
              ScoreTrendChart(
                sessions: filteredSessions,
                title: 'Score Progression',
              ),

              const Divider(height: 32),

              // Consent mode distribution
              ConsentModeDistributionChart(
                sessions: filteredSessions,
                title: 'Consent Mode Usage',
              ),

              const Divider(height: 32),

              // Safeword usage trends
              if (safewordMonthlyData.isNotEmpty)
                SafewordUsageChart(monthlyData: safewordMonthlyData),

              const Divider(height: 32),

              // Time of day heatmap
              TimeOfDayHeatmap(
                sessions: filteredSessions,
                title: 'Activity Patterns',
              ),

              // Partner comparison if multiple partners
              if (_showAllPartners && state.groupedSessions.length > 1) ...[
                const Divider(height: 32),
                _PartnerComparisonSection(
                  groupedSessions: state.groupedSessions,
                  timeframe: _selectedTimeframe,
                ),
              ],

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    ),
  );

  List<ConsentSession> _filterSessions(final List<ConsentSession> sessions) {
    var filtered = sessions;

    // Filter by timeframe
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedTimeframe) {
      case '1week':
        startDate = now.subtract(const Duration(days: 7));
      case '1month':
        startDate = now.subtract(const Duration(days: 30));
      case '3months':
        startDate = now.subtract(const Duration(days: 90));
      case '6months':
        startDate = now.subtract(const Duration(days: 180));
      case '1year':
        startDate = now.subtract(const Duration(days: 365));
      default:
        startDate = DateTime(2000); // All time
    }

    filtered = filtered
        .where((final s) => s.startTime.isAfter(startDate))
        .toList();

    // Filter by partner if selected
    if (!_showAllPartners && _selectedPartner != null) {
      filtered = filtered
          .where((final s) => s.currentPartnerId.toString() == _selectedPartner)
          .toList();
    }

    return filtered;
  }

  Map<String, Map<String, int>> _calculateSafewordMonthlyData(
    final List<ConsentSession> sessions,
    final List<SafewordEventRecord> allEvents,
  ) {
    final monthlyData = <String, Map<String, int>>{};

    // Get relevant session IDs
    final sessionIds = sessions.map((final s) => s.sessionId).toSet();

    // Filter events for these sessions
    final relevantEvents = allEvents.where(
      (final e) => sessionIds.contains(e.sessionId),
    );

    // Group by month
    for (final event in relevantEvents) {
      final monthKey = DateFormat('MMM').format(event.timestamp);
      monthlyData.putIfAbsent(
        monthKey,
        () => {'positive': 0, 'yellow': 0, 'red': 0},
      );

      final type = event.safewordType ?? 'positive';
      monthlyData[monthKey]![type] = (monthlyData[monthKey]![type] ?? 0) + 1;
    }

    return monthlyData;
  }

  void _showFilterDialog() {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Filter Analysis'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Timeframe', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedTimeframe,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: const [
                DropdownMenuItem(value: '1week', child: Text('Last Week')),
                DropdownMenuItem(value: '1month', child: Text('Last Month')),
                DropdownMenuItem(
                  value: '3months',
                  child: Text('Last 3 Months'),
                ),
                DropdownMenuItem(
                  value: '6months',
                  child: Text('Last 6 Months'),
                ),
                DropdownMenuItem(value: '1year', child: Text('Last Year')),
                DropdownMenuItem(value: 'all', child: Text('All Time')),
              ],
              onChanged: (final value) {
                setState(() {
                  _selectedTimeframe = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Show All Partners'),
              value: _showAllPartners,
              onChanged: (final value) {
                setState(() {
                  _showAllPartners = value;
                  if (value) {
                    _selectedPartner = null;
                  }
                });
              },
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    final state = context.read<ConsentHistoryCubit>().state;
    final sessions = _filterSessions(state.sessions);

    if (sessions.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No data to export')));
      return;
    }

    // Create export data
    final exportData = {
      'exportDate': DateTime.now().toIso8601String(),
      'timeframe': _selectedTimeframe,
      'sessionCount': sessions.length,
      'sessions': sessions
          .map(
            (final s) => {
              'date': s.startTime.toIso8601String(),
              'mode': s.consentMode,
              'initialScore': s.initialScore,
              'finalScore': s.sessionFinalScore,
              'duration': s.durationMs,
            },
          )
          .toList(),
      'statistics': {
        'averageScore':
            sessions
                .map((final s) => s.sessionFinalScore)
                .reduce((final a, final b) => a + b) /
            sessions.length,
        'scoreImprovement':
            sessions.last.sessionFinalScore - sessions.first.sessionFinalScore,
        'consentModes': _calculateModeDistribution(sessions),
      },
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(exportData);

    await SharePlus.instance.share(
      ShareParams(text: jsonString, subject: 'Consent Trends Analysis Export'),
    );
  }

  Map<String, int> _calculateModeDistribution(
    final List<ConsentSession> sessions,
  ) {
    final distribution = <String, int>{};
    for (final session in sessions) {
      distribution[session.consentMode] =
          (distribution[session.consentMode] ?? 0) + 1;
    }
    return distribution;
  }
}

/// Section showing partner comparison
class _PartnerComparisonSection extends StatelessWidget {
  const _PartnerComparisonSection({
    required this.groupedSessions,
    required this.timeframe,
  });
  final Map<String, List<SessionWithPartner>> groupedSessions;
  final String timeframe;

  @override
  Widget build(final BuildContext context) {
    // Calculate average scores per partner
    final partnerStats = <String, _PartnerStats>{};

    for (final entry in groupedSessions.entries) {
      final sessions = entry.value.map((final sp) => sp.session).toList();
      if (sessions.isEmpty) {
        continue;
      }

      final scores = sessions.map((final s) => s.sessionFinalScore).toList();
      final avgScore =
          scores.reduce((final a, final b) => a + b) / scores.length;
      final minScore = scores.reduce((final a, final b) => a < b ? a : b);
      final maxScore = scores.reduce((final a, final b) => a > b ? a : b);

      partnerStats[entry.key] = _PartnerStats(
        avgScore: avgScore,
        minScore: minScore,
        maxScore: maxScore,
        sessionCount: sessions.length,
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Partner Comparison',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...partnerStats.entries.map(
            (final entry) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(entry.key),
                subtitle: Text('${entry.value.sessionCount} sessions'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Avg: ${entry.value.avgScore.round()}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Range: ${entry.value.minScore}-${entry.value.maxScore}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                leading: CircleAvatar(
                  backgroundColor: _getScoreColor(entry.value.avgScore.round()),
                  child: Text(
                    getLetterGrade(entry.value.avgScore.round()),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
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

class _PartnerStats {
  _PartnerStats({
    required this.avgScore,
    required this.minScore,
    required this.maxScore,
    required this.sessionCount,
  });
  final double avgScore;
  final int minScore;
  final int maxScore;
  final int sessionCount;
}
