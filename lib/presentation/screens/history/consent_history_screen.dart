// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:steadyyes/cubit/consent_history/consent_history_cubit.dart';
import 'package:steadyyes/cubit/consent_history/consent_history_state.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_cubit.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/presentation/widgets/retention_slider_widget.dart';
import 'package:steadyyes/utilities/scores.dart';

class ConsentHistoryScreen extends StatefulWidget {

  const ConsentHistoryScreen({required this.userId, super.key});
  final String userId;

  @override
  State<ConsentHistoryScreen> createState() => _ConsentHistoryScreenState();
}

class _ConsentHistoryScreenState extends State<ConsentHistoryScreen> {
  final _filterFormKey = GlobalKey<FormState>();
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedMode;
  RangeValues? _scoreRange;

  @override
  void initState() {
    super.initState();
    // Load history when screen initializes
    context.read<ConsentHistoryCubit>().loadHistoryByUser(widget.userId);
    context.read<RetentionManagementCubit>().loadUserPreferences(widget.userId);
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Consent History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights),
            onPressed: () => Navigator.of(context).pushNamed('/trendsAnalysis'),
            tooltip: 'Trends Analysis',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showRetentionSettings,
          ),
        ],
      ),
      body: BlocBuilder<ConsentHistoryCubit, ConsentHistoryState>(
        builder: (final context, final state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.error}'),
                  ElevatedButton(
                    onPressed: () => context
                        .read<ConsentHistoryCubit>()
                        .loadHistoryByUser(widget.userId),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state.sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No consent sessions yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your consent history will appear here',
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

          return RefreshIndicator(
            onRefresh: () => context
                .read<ConsentHistoryCubit>()
                .loadHistoryByUser(widget.userId),
            child: CustomScrollView(
              slivers: [
                // Statistics Overview
                SliverToBoxAdapter(
                  child: _StatisticsCard(statistics: state.statistics),
                ),

                // Active Filters
                if (_hasActiveFilters(state))
                  SliverToBoxAdapter(
                    child: _ActiveFiltersChip(
                      state: state,
                      onClearFilters: () {
                        context.read<ConsentHistoryCubit>().clearFilters();
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                          _selectedMode = null;
                          _scoreRange = null;
                        });
                      },
                    ),
                  ),

                // Partner Groups
                ...state.groupedSessions.entries.map(
                  (final entry) => _PartnerGroupSection(
                    partnerName: entry.key,
                    sessions: entry.value,
                    onSessionTap: _navigateToSessionDetail,
                  ),
                ),

                // Standalone Sessions
                if (state.standaloneSessions.isNotEmpty)
                  _StandaloneSessionsSection(
                    sessions: state.standaloneSessions,
                    onSessionTap: _navigateToSessionDetail,
                  ),

                // Bottom padding
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          );
        },
      ),
    );

  bool _hasActiveFilters(final ConsentHistoryState state) => state.filterStartDate != null ||
        state.filterEndDate != null ||
        state.filterConsentMode != null ||
        state.filterMinScore != null ||
        state.filterMaxScore != null;

  void _showFilterDialog() {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Filter History'),
        content: SingleChildScrollView(
          child: Form(
            key: _filterFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Date range
                ListTile(
                  title: const Text('Date Range'),
                  subtitle: Text(
                    _startDate == null && _endDate == null
                        ? 'All dates'
                        : '${_startDate != null ? DateFormat.yMMMd().format(_startDate!) : 'Start'} - ${_endDate != null ? DateFormat.yMMMd().format(_endDate!) : 'End'}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final range = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: _startDate != null && _endDate != null
                          ? DateTimeRange(start: _startDate!, end: _endDate!)
                          : null,
                    );
                    if (range != null) {
                      setState(() {
                        _startDate = range.start;
                        _endDate = range.end;
                      });
                    }
                  },
                ),

                const Divider(),

                // Consent mode
                DropdownButtonFormField<String>(
                  value: _selectedMode,
                  decoration: const InputDecoration(
                    labelText: 'Consent Mode',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: const [
                    DropdownMenuItem(child: Text('All Modes')),
                    DropdownMenuItem(
                      value: 'Fast Bystander',
                      child: Text('Fast Bystander'),
                    ),
                    DropdownMenuItem(
                      value: 'Complete Consent',
                      child: Text('Complete Consent'),
                    ),
                    DropdownMenuItem(
                      value: 'Healthy Consent',
                      child: Text('Healthy Consent'),
                    ),
                  ],
                  onChanged: (final value) {
                    setState(() {
                      _selectedMode = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Score range
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Score Range',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    RangeSlider(
                      values: _scoreRange ?? const RangeValues(0, 200),
                      max: 200,
                      divisions: 20,
                      labels: RangeLabels(
                        _scoreRange?.start.round().toString() ?? '0',
                        _scoreRange?.end.round().toString() ?? '200',
                      ),
                      onChanged: (final values) {
                        setState(() {
                          _scoreRange = values;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _startDate = null;
                _endDate = null;
                _selectedMode = null;
                _scoreRange = null;
              });
              context.read<ConsentHistoryCubit>().clearFilters();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Clear All'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Apply filters
              final cubit = context.read<ConsentHistoryCubit>();

              if (_startDate != null || _endDate != null) {
                cubit.filterByDateRange(
                  startDate: _startDate,
                  endDate: _endDate,
                );
              }

              if (_selectedMode != null) {
                cubit.filterByConsentMode(_selectedMode);
              }

              if (_scoreRange != null) {
                cubit.filterByScoreRange(
                  minScore: _scoreRange!.start.round(),
                  maxScore: _scoreRange!.end.round(),
                );
              }

              Navigator.of(dialogContext).pop();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showRetentionSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (final sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (final context, final scrollController) =>
            BlocBuilder<RetentionManagementCubit, RetentionManagementState>(
              builder: (final context, final retentionState) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Retention Settings',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'Global Retention Policy',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),

                      RetentionSliderWidget(
                        currentPeriod: retentionState.globalRetention,
                        onPeriodChanged: (final period) {
                          context
                              .read<RetentionManagementCubit>()
                              .updateGlobalRetention(period);
                        },
                        showDescription: true,
                        showImpactVisualization: true,
                        onWarningRequired: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'This retention period may limit your ability to track patterns',
                              ),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      // Smart recommendations
                      if (retentionState.smartRecommendations.isNotEmpty) ...[
                        Text(
                          'Recommendations',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ...retentionState.smartRecommendations.map(
                          (final rec) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.lightbulb_outline),
                              title: Text(rec.title),
                              subtitle: Text(rec.description),
                              trailing: TextButton(
                                onPressed: () {
                                  context
                                      .read<RetentionManagementCubit>()
                                      .updateGlobalRetention(
                                        rec.recommendedPeriod,
                                      );
                                },
                                child: const Text('Apply'),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ),
      ),
    );
  }

  void _navigateToSessionDetail(final String sessionId) {
    Navigator.of(
      context,
    ).pushNamed('/sessionDetail', arguments: {'sessionId': sessionId});
  }
}

// Statistics Card Widget
class _StatisticsCard extends StatelessWidget {

  const _StatisticsCard({required this.statistics});
  final ConsentHistoryStatistics statistics;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Sessions',
                value: statistics.totalSessions.toString(),
                icon: Icons.event,
              ),
              _StatItem(
                label: 'Avg Score',
                value: getLetterGrade(statistics.averageScore.round()),
                icon: Icons.grade,
              ),
              _StatItem(
                label: 'Avg Duration',
                value: '${statistics.averageDuration.round()}m',
                icon: Icons.timer,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Safeword usage
          if (statistics.positiveSafewordCount > 0 ||
              statistics.yellowSafewordCount > 0 ||
              statistics.redSafewordCount > 0) ...[
            Text(
              'Safeword Usage',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (statistics.positiveSafewordCount > 0)
                  _SafewordChip(
                    count: statistics.positiveSafewordCount,
                    color: Colors.green,
                    label: 'Positive',
                  ),
                if (statistics.yellowSafewordCount > 0)
                  _SafewordChip(
                    count: statistics.yellowSafewordCount,
                    color: Colors.orange,
                    label: 'Yellow',
                  ),
                if (statistics.redSafewordCount > 0)
                  _SafewordChip(
                    count: statistics.redSafewordCount,
                    color: Colors.red,
                    label: 'Red',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// Helper widgets
class _StatItem extends StatelessWidget {

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _SafewordChip extends StatelessWidget {

  const _SafewordChip({
    required this.count,
    required this.color,
    required this.label,
  });
  final int count;
  final Color color;
  final String label;

  @override
  Widget build(final BuildContext context) => Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 4),
          Text(
            '$count $label',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
}

class _ActiveFiltersChip extends StatelessWidget {

  const _ActiveFiltersChip({required this.state, required this.onClearFilters});
  final ConsentHistoryState state;
  final VoidCallback onClearFilters;

  @override
  Widget build(final BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          const Chip(
            label: Text('Filters Active'),
            backgroundColor: Colors.orange,
            labelStyle: TextStyle(color: Colors.white),
          ),
          if (state.filterStartDate != null || state.filterEndDate != null)
            Chip(
              label: const Text('Date Range'),
              onDeleted: () {
                context.read<ConsentHistoryCubit>().filterByDateRange();
              },
            ),
          if (state.filterConsentMode != null)
            Chip(
              label: Text(state.filterConsentMode!),
              onDeleted: () {
                context.read<ConsentHistoryCubit>().filterByConsentMode(null);
              },
            ),
          if (state.filterMinScore != null || state.filterMaxScore != null)
            Chip(
              label: const Text('Score Range'),
              onDeleted: () {
                context.read<ConsentHistoryCubit>().filterByScoreRange();
              },
            ),
          ActionChip(label: const Text('Clear All'), onPressed: onClearFilters),
        ],
      ),
    );
}

// Partner Group Section
class _PartnerGroupSection extends StatelessWidget {

  const _PartnerGroupSection({
    required this.partnerName,
    required this.sessions,
    required this.onSessionTap,
  });
  final String partnerName;
  final List<SessionWithPartner> sessions;
  final void Function(String) onSessionTap;

  @override
  Widget build(final BuildContext context) => SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: ExpansionTile(
            initiallyExpanded: true,
            leading: const Icon(Icons.folder),
            title: Text(partnerName),
            subtitle: Text('${sessions.length} sessions'),
            children: sessions
                .map(
                  (final sessionWithPartner) => _SessionTile(
                    session: sessionWithPartner.session,
                    onTap: () =>
                        onSessionTap(sessionWithPartner.session.sessionId),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
}

// Standalone Sessions Section
class _StandaloneSessionsSection extends StatelessWidget {

  const _StandaloneSessionsSection({
    required this.sessions,
    required this.onSessionTap,
  });
  final List<ConsentSession> sessions;
  final void Function(String) onSessionTap;

  @override
  Widget build(final BuildContext context) => SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: ExpansionTile(
            initiallyExpanded: true,
            leading: const Icon(Icons.history),
            title: const Text('Other Sessions'),
            subtitle: Text('${sessions.length} sessions'),
            children: sessions
                .map(
                  (final session) => _SessionTile(
                    session: session,
                    onTap: () => onSessionTap(session.sessionId),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
}

// Session Tile
class _SessionTile extends StatelessWidget {

  const _SessionTile({required this.session, required this.onTap});
  final ConsentSession session;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final scoreGrade = getLetterGrade(session.sessionFinalScore);
    final scoreColor = getScoreColor(session.sessionFinalScore);

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: scoreColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            scoreGrade,
            style: TextStyle(
              color: scoreColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
      title: Text(session.consentMode),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat.yMMMd().add_jm().format(session.startTime)),
          Text(
            'Duration: ${(session.durationMs / 60000).round()} minutes',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
      ),
    );
  }

  Color getScoreColor(final int score) {
    if (score >= 180) return Colors.green;
    if (score >= 160) return Colors.blue;
    if (score >= 140) return Colors.orange;
    return Colors.red;
  }
}
