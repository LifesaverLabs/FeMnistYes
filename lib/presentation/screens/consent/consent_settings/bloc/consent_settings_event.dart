// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

part of 'consent_settings_bloc.dart';

abstract class ConsentSettingsEvent extends Equatable {
  const ConsentSettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadConsentSettings extends ConsentSettingsEvent {
  const LoadConsentSettings({
    this.partner,
    this.consentMode = 'Complete Consent',
    this.userGender,
  });
  final PartnerProfile? partner;
  final String consentMode;

  /// The phone owner's gender (APP-307), used with the partner's to infer
  /// whether the birth-control topic applies. Null leaves it relevant.
  final String? userGender;

  @override
  List<Object?> get props => [partner, consentMode, userGender];
}

class ChangePartnerName extends ConsentSettingsEvent {
  const ChangePartnerName({required this.oldName, required this.newName});
  final String oldName;
  final String newName;

  @override
  List<Object?> get props => [oldName, newName];
}

class ConfirmPartnerChange extends ConsentSettingsEvent {
  const ConfirmPartnerChange({required this.newName, this.firstKissDate});
  final String newName;
  final DateTime? firstKissDate;

  @override
  List<Object?> get props => [newName, firstKissDate];
}

class CancelPartnerChange extends ConsentSettingsEvent {
  const CancelPartnerChange();
}

class UpdateTopicConfiguration extends ConsentSettingsEvent {
  const UpdateTopicConfiguration({required this.topicId, required this.config});
  final String topicId;
  final ConsentTopicConfig config;

  @override
  List<Object?> get props => [topicId, config];
}

class RemoveTopicConfiguration extends ConsentSettingsEvent {
  const RemoveTopicConfiguration({required this.topicId});
  final String topicId;

  @override
  List<Object> get props => [topicId];
}

class TogglePracticeMode extends ConsentSettingsEvent {
  const TogglePracticeMode({required this.enabled});
  final bool enabled;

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
  const NavigateToTopic({required this.topicId});
  final String topicId;

  @override
  List<Object> get props => [topicId];
}

class CreateConfigurationSnapshot extends ConsentSettingsEvent {
  const CreateConfigurationSnapshot();
}

class LoadConfigurationSnapshot extends ConsentSettingsEvent {
  const LoadConfigurationSnapshot({required this.snapshot});
  final String snapshot;

  @override
  List<Object> get props => [snapshot];
}
