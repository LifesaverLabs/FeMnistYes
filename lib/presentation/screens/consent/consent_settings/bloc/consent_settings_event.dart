// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'consent_settings_bloc.dart';

abstract class ConsentSettingsEvent extends Equatable {
  const ConsentSettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadConsentSettings extends ConsentSettingsEvent {
  final PartnerProfile? partner;
  final String consentMode;

  const LoadConsentSettings({
    this.partner,
    this.consentMode = 'Complete Consent',
  });

  @override
  List<Object?> get props => [partner, consentMode];
}

class ChangePartnerName extends ConsentSettingsEvent {
  final String oldName;
  final String newName;

  const ChangePartnerName({required this.oldName, required this.newName});

  @override
  List<Object?> get props => [oldName, newName];
}

class ConfirmPartnerChange extends ConsentSettingsEvent {
  final String newName;
  final DateTime? firstKissDate;

  const ConfirmPartnerChange({required this.newName, this.firstKissDate});

  @override
  List<Object?> get props => [newName, firstKissDate];
}

class CancelPartnerChange extends ConsentSettingsEvent {
  const CancelPartnerChange();
}

class UpdateTopicConfiguration extends ConsentSettingsEvent {
  final String topicId;
  final ConsentTopicConfig config;

  const UpdateTopicConfiguration({required this.topicId, required this.config});

  @override
  List<Object?> get props => [topicId, config];
}

class RemoveTopicConfiguration extends ConsentSettingsEvent {
  final String topicId;

  const RemoveTopicConfiguration({required this.topicId});

  @override
  List<Object> get props => [topicId];
}

class TogglePracticeMode extends ConsentSettingsEvent {
  final bool enabled;

  const TogglePracticeMode({required this.enabled});

  @override
  List<Object> get props => [enabled];
}

class CheckMilestones extends ConsentSettingsEvent {
  const CheckMilestones();
}

class RefreshTopicsNeeded extends ConsentSettingsEvent {
  const RefreshTopicsNeeded();
}

class NavigateToTopic extends ConsentSettingsEvent {
  final String topicId;

  const NavigateToTopic({required this.topicId});

  @override
  List<Object> get props => [topicId];
}

class CreateConfigurationSnapshot extends ConsentSettingsEvent {
  const CreateConfigurationSnapshot();
}

class LoadConfigurationSnapshot extends ConsentSettingsEvent {
  final String snapshot;

  const LoadConfigurationSnapshot({required this.snapshot});

  @override
  List<Object> get props => [snapshot];
}
