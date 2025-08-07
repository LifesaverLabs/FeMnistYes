// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/models/consent_topic_config.dart';
import 'package:steadyyes/models/partner_profile.dart';
import 'package:steadyyes/models/relationship_milestone.dart';
import 'package:steadyyes/presentation/screens/consent/consent_settings/bloc/consent_settings_bloc.dart';
import 'package:steadyyes/presentation/screens/consent/consent_settings/widgets/consent_topic_card.dart';
import 'package:steadyyes/presentation/screens/consent/consent_settings/widgets/first_kiss_date_dialog.dart';
import 'package:steadyyes/presentation/screens/consent/consent_settings/widgets/milestone_celebration_dialog.dart';
import 'package:steadyyes/presentation/screens/consent/consent_settings/widgets/partner_change_confirmation_dialog.dart';
import 'package:steadyyes/presentation/screens/consent/consent_settings/widgets/relationship_header.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/partner_consent_config_service.dart';
import 'package:steadyyes/service/partner_service.dart';
import 'package:steadyyes/service/relationship_milestone_service.dart';

class ConsentSettingsScreen extends StatefulWidget {
  const ConsentSettingsScreen({
    super.key,
    this.currentPartner,
    this.consentMode = 'Complete Consent',
  });

  final PartnerProfile? currentPartner;
  final String consentMode;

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

  void _handlePartnerNameSubmit(String newName, ConsentSettingsBloc bloc) {
    if (newName.isEmpty || newName == _originalPartnerName) {
      _partnerNameController.text = _originalPartnerName ?? '';
      return;
    }

    bloc.add(
      ChangePartnerName(oldName: _originalPartnerName ?? '', newName: newName),
    );
  }

  void _navigateToTopic(
    String topicId,
    ConsentTopicConfig? currentConfig,
    ConsentSettingsBloc bloc,
  ) {
    String routeName;
    Map<String, dynamic> arguments = {
      'currentConfig': currentConfig,
      'partnerId': widget.currentPartner?.partnerId,
      'consentMode': widget.consentMode,
    };

    switch (topicId) {
      case 'birth_control':
        routeName = '/consentBirthControl';
        break;
      case 'std_talk':
        routeName = '/consentStdTalk';
        break;
      case 'recording_consent':
        routeName = '/recordingConsent';
        break;
      case 'safeword_practice':
        routeName = '/safewordRefresher';
        break;
      default:
        return;
    }

    Navigator.of(context).pushNamed(routeName, arguments: arguments).then((
      result,
    ) {
      if (result != null && result is ConsentTopicConfig) {
        bloc.add(UpdateTopicConfiguration(topicId: topicId, config: result));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SteadyYesDatabase>(
      future: SteadyYesDatabase.instance,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const BaseScaffold(
            title: 'Consent Settings',
            canGoBack: true,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final database = snapshot.data!;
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
          ),
        );

        return BlocProvider(
          create: (_) => bloc,
          child: BlocConsumer<ConsentSettingsBloc, ConsentSettingsState>(
            listener: (context, state) {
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
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              return BaseScaffold(
                title: 'Consent Settings',
                canGoBack: true,
                body: _buildBody(context, state, bloc),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ConsentSettingsState state,
    ConsentSettingsBloc bloc,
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
            onPartnerNameSubmit: (name) => _handlePartnerNameSubmit(name, bloc),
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
    BuildContext context,
    ConsentSettingsLoaded state,
    ConsentSettingsBloc bloc,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Birth Control Topic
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
          needsRefresh: state.topicsNeedingRefresh.contains(
            'recording_consent',
          ),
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
          needsRefresh: state.topicsNeedingRefresh.contains(
            'safeword_practice',
          ),
        ),
        const SizedBox(height: 12),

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
              onChanged: (value) {
                bloc.add(TogglePracticeMode(enabled: value));
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showPartnerChangeConfirmation(
    BuildContext context,
    ConsentSettingsPartnerChangeConfirmation state,
    ConsentSettingsBloc bloc,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PartnerChangeConfirmationDialog(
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
    BuildContext context,
    ConsentSettingsFirstKissDateCollection state,
    ConsentSettingsBloc bloc,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => FirstKissDateDialog(
        partnerName: state.partnerName,
        onDateSelected: (date) {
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
          bloc.add(
            ConfirmPartnerChange(
              newName: state.partnerName,
              firstKissDate: null,
            ),
          );
        },
      ),
    );
  }

  void _showMilestoneCelebration(
    BuildContext context,
    ConsentSettingsMilestoneAchieved state,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => MilestoneCelebrationDialog(
        milestone: state.milestone,
        onContinue: () {
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}
