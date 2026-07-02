// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/birth_control_relevance.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/bloc/consent_settings_bloc.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/consent_topic_card.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/first_kiss_date_dialog.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/milestone_celebration_dialog.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/partner_change_confirmation_dialog.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/relationship_header.dart';
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/service/partner_consent_config_service.dart';
import 'package:safeword/service/partner_service.dart';
import 'package:safeword/service/relationship_milestone_service.dart';

class ConsentSettingsScreen extends StatefulWidget {
  const ConsentSettingsScreen({
    super.key,
    this.currentPartner,
    this.consentMode = 'Complete Consent',
    this.database,
  });

  final PartnerProfile? currentPartner;
  final String consentMode;

  /// Injectable database for tests; defaults to the encrypted app database.
  final SafewordDatabase? database;

  @override
  State<ConsentSettingsScreen> createState() => _ConsentSettingsScreenState();
}

class _ConsentSettingsScreenState extends State<ConsentSettingsScreen> {
  final TextEditingController _partnerNameController = TextEditingController();
  String? _originalPartnerName;

  @override
  void initState() {
    super.initState();

    if (widget.currentPartner != null) {
      _partnerNameController.text = widget.currentPartner!.displayName;
      _originalPartnerName = widget.currentPartner!.displayName;
    }
  }

  @override
  void dispose() {
    _partnerNameController.dispose();
    super.dispose();
  }

  void _handlePartnerNameSubmit(
    final String newName,
    final ConsentSettingsBloc bloc,
  ) {
    if (newName.isEmpty || newName == _originalPartnerName) {
      _partnerNameController.text = _originalPartnerName ?? '';
      return;
    }

    bloc.add(
      ChangePartnerName(oldName: _originalPartnerName ?? '', newName: newName),
    );
  }

  /// Records that birth control DOES apply to this couple, overriding the
  /// gender inference (APP-307). Writes an unconfigured config carrying the
  /// override so the card reverts to a normal "configure" prompt.
  void _markBirthControlApplies(final ConsentSettingsBloc bloc) {
    final now = DateTime.now();
    bloc.add(
      UpdateTopicConfiguration(
        topicId: 'birth_control',
        config: ConsentTopicConfig(
          topicId: 'birth_control',
          partnerId: widget.currentPartner?.partnerId ?? 0,
          configData: {BirthControlRelevance.overrideKey: false},
          summary: '',
          scoreContribution: 0,
          version: 1,
          createdAt: now,
          updatedAt: now,
        ),
      ),
    );
  }

  void _navigateToTopic(
    final String topicId,
    final ConsentTopicConfig? currentConfig,
    final ConsentSettingsBloc bloc,
  ) {
    String routeName;
    final Map<String, dynamic> arguments = {
      'currentConfig': currentConfig,
      'partnerId': widget.currentPartner?.partnerId,
      'consentMode': widget.consentMode,
    };

    switch (topicId) {
      case 'birth_control':
        routeName = '/consentBirthControl';
      case 'std_talk':
        routeName = '/consentStdTalk';
      case 'recording_consent':
        routeName = '/recordingConsent';
      case 'safeword_practice':
        routeName = '/safewordRefresher';
      case 'partner_device_pairing':
        routeName = '/pairPartnerDevice';
        // The pairing screen pops a ConsentTopicConfig only when it knows
        // it was launched from consent setup (FR-1.2).
        arguments['fromConsentSetup'] = true;
      default:
        return;
    }

    Navigator.of(context).pushNamed(routeName, arguments: arguments).then((
      final result,
    ) {
      if (result != null && result is ConsentTopicConfig) {
        bloc.add(UpdateTopicConfiguration(topicId: topicId, config: result));
      }
    });
  }

  /// Resolves the database and the phone owner's gender together, so the
  /// birth-control relevance inference (APP-307) has both genders at load.
  Future<({SafewordDatabase db, String? userGender})> _resolve() async {
    final db = widget.database ?? await SafewordDatabase.instance;
    final row = await db
        .customSelect('SELECT gender FROM users LIMIT 1')
        .getSingleOrNull();
    return (db: db, userGender: row?.data['gender'] as String?);
  }

  @override
  Widget build(final BuildContext context) =>
      FutureBuilder<({SafewordDatabase db, String? userGender})>(
        future: _resolve(),
        builder: (final context, final snapshot) {
          if (!snapshot.hasData) {
            return const BaseScaffold(
              title: 'Consent Settings',
              canGoBack: true,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final database = snapshot.data!.db;
          final bloc = ConsentSettingsBloc(
            configService: PartnerConsentConfigService(database: database),
            milestoneService: RelationshipMilestoneService(database: database),
            partnerService: PartnerService(database: database),
          );

          // Initialize bloc with data
          bloc.add(
            LoadConsentSettings(
              partner: widget.currentPartner,
              consentMode: widget.consentMode,
              userGender: snapshot.data!.userGender,
            ),
          );

          return BlocProvider(
            create: (_) => bloc,
            child: BlocConsumer<ConsentSettingsBloc, ConsentSettingsState>(
              listener: (final context, final state) {
                if (state is ConsentSettingsPartnerChangeConfirmation) {
                  _showPartnerChangeConfirmation(context, state, bloc);
                } else if (state is ConsentSettingsFirstKissDateCollection) {
                  _showFirstKissDateDialog(context, state, bloc);
                } else if (state is ConsentSettingsMilestoneAchieved) {
                  _showMilestoneCelebration(context, state);
                } else if (state is ConsentSettingsError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.stop,
                    ),
                  );
                }
              },
              builder: (final context, final state) => BaseScaffold(
                title: 'Consent Settings',
                canGoBack: true,
                body: _buildBody(context, state, bloc),
              ),
            ),
          );
        },
      );

  Widget _buildBody(
    final BuildContext context,
    final ConsentSettingsState state,
    final ConsentSettingsBloc bloc,
  ) {
    if (state is ConsentSettingsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ConsentSettingsLoaded) {
      return Column(
        children: [
          RelationshipHeader(
            partner: state.currentPartner,
            partnerNameController: _partnerNameController,
            onPartnerNameSubmit: (final name) =>
                _handlePartnerNameSubmit(name, bloc),
            upcomingMilestones: state.upcomingMilestones,
            currentScore: state.currentScore,
            maxScore: state.maxScore,
            scoreGrade: state.scoreGrade,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [_buildTopicSection(context, state, bloc)],
            ),
          ),
        ],
      );
    }

    return const Center(child: Text('Unable to load consent settings'));
  }

  Widget _buildTopicSection(
    final BuildContext context,
    final ConsentSettingsLoaded state,
    final ConsentSettingsBloc bloc,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Birth Control Topic — auto-completes when pregnancy isn't a
      // concern for the couple (APP-307).
      ConsentTopicCard(
        topicId: 'birth_control',
        title: 'Birth Control',
        icon: Icons.medical_services,
        config: state.configurations['birth_control'],
        onTap: () => _navigateToTopic(
          'birth_control',
          state.configurations['birth_control'],
          bloc,
        ),
        needsRefresh: state.topicsNeedingRefresh.contains('birth_control'),
        autoCompleted: state.birthControlAutoCompleted,
        autoCompleteCredit: ConsentSettingsBloc.birthControlAutoCompleteCredit,
        onMarkApplies: () => _markBirthControlApplies(bloc),
      ),
      const SizedBox(height: 12),

      // STD Discussion Topic
      ConsentTopicCard(
        topicId: 'std_talk',
        title: 'STD Discussion',
        icon: Icons.health_and_safety,
        config: state.configurations['std_talk'],
        onTap: () => _navigateToTopic(
          'std_talk',
          state.configurations['std_talk'],
          bloc,
        ),
        needsRefresh: state.topicsNeedingRefresh.contains('std_talk'),
      ),
      const SizedBox(height: 12),

      // Recording Permissions Topic
      ConsentTopicCard(
        topicId: 'recording_consent',
        title: 'Recording Permissions',
        icon: Icons.mic,
        config: state.configurations['recording_consent'],
        onTap: () => _navigateToTopic(
          'recording_consent',
          state.configurations['recording_consent'],
          bloc,
        ),
        needsRefresh: state.topicsNeedingRefresh.contains('recording_consent'),
      ),
      const SizedBox(height: 12),

      // Safeword Practice Topic
      ConsentTopicCard(
        topicId: 'safeword_practice',
        title: 'Safeword Practice',
        icon: Icons.security,
        config: state.configurations['safeword_practice'],
        onTap: () => _navigateToTopic(
          'safeword_practice',
          state.configurations['safeword_practice'],
          bloc,
        ),
        needsRefresh: state.topicsNeedingRefresh.contains('safeword_practice'),
      ),
      const SizedBox(height: 12),

      // Partner Device Pairing Topic — excluded from Blitz Start (FR-2.5);
      // that mode instead suggests pairing at session end.
      if (widget.consentMode != 'Blitz Start') ...[
        ConsentTopicCard(
          topicId: 'partner_device_pairing',
          title: 'Pair Partner Device',
          icon: Icons.bluetooth,
          config: state.configurations['partner_device_pairing'],
          onTap: () => _navigateToTopic(
            'partner_device_pairing',
            state.configurations['partner_device_pairing'],
            bloc,
          ),
          needsRefresh: state.topicsNeedingRefresh.contains(
            'partner_device_pairing',
          ),
        ),
        const SizedBox(height: 12),
      ],

      // Practice Mode Toggle
      Card(
        elevation: 2,
        child: ListTile(
          leading: Icon(Icons.school, color: Theme.of(context).primaryColor),
          title: const Text('Practice Mode'),
          subtitle: Text(
            state.practiceMode
                ? 'Enabled for this partner'
                : 'Disabled for this partner',
          ),
          trailing: Switch(
            value: state.practiceMode,
            onChanged: (final value) {
              bloc.add(TogglePracticeMode(enabled: value));
            },
          ),
        ),
      ),
    ],
  );

  void _showPartnerChangeConfirmation(
    final BuildContext context,
    final ConsentSettingsPartnerChangeConfirmation state,
    final ConsentSettingsBloc bloc,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (final dialogContext) => PartnerChangeConfirmationDialog(
        oldName: state.oldName,
        newName: state.newName,
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          _showFirstKissDateDialog(
            context,
            ConsentSettingsFirstKissDateCollection(
              partnerName: state.newName,
              previousState: state,
            ),
            bloc,
          );
        },
        onCancel: () {
          Navigator.of(dialogContext).pop();
          _partnerNameController.text = state.oldName;
          bloc.add(const CancelPartnerChange());
        },
      ),
    );
  }

  void _showFirstKissDateDialog(
    final BuildContext context,
    final ConsentSettingsFirstKissDateCollection state,
    final ConsentSettingsBloc bloc,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (final dialogContext) => FirstKissDateDialog(
        partnerName: state.partnerName,
        onDateSelected: (final date) {
          Navigator.of(dialogContext).pop();
          _originalPartnerName = state.partnerName;
          bloc.add(
            ConfirmPartnerChange(
              newName: state.partnerName,
              firstKissDate: date,
            ),
          );
        },
        onSkip: () {
          Navigator.of(dialogContext).pop();
          _originalPartnerName = state.partnerName;
          bloc.add(ConfirmPartnerChange(newName: state.partnerName));
        },
      ),
    );
  }

  void _showMilestoneCelebration(
    final BuildContext context,
    final ConsentSettingsMilestoneAchieved state,
  ) {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => MilestoneCelebrationDialog(
        milestone: state.milestone,
        onContinue: () {
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}
