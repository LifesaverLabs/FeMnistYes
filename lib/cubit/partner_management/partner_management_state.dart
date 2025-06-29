// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:steadyyes/models/partner_device.dart';
import 'package:steadyyes/models/partner_profile.dart';
import 'package:steadyyes/models/partner_verification.dart';

/// Base state for partner management
abstract class PartnerManagementState extends Equatable {
  const PartnerManagementState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any partner data is loaded
class PartnerManagementInitial extends PartnerManagementState {}

/// Loading state while fetching partner data
class PartnerManagementLoading extends PartnerManagementState {}

/// State when partner data is successfully loaded
class PartnerManagementLoaded extends PartnerManagementState {
  const PartnerManagementLoaded({
    this.currentPartner,
    this.partnerHistory = const [],
    this.verifications = const [],
    this.devices = const [],
  });
  final PartnerProfile? currentPartner;
  final List<PartnerProfile> partnerHistory;
  final List<PartnerVerification> verifications;
  final List<PartnerDevice> devices;

  @override
  List<Object?> get props => [
    currentPartner,
    partnerHistory,
    verifications,
    devices,
  ];

  PartnerManagementLoaded copyWith({
    final PartnerProfile? currentPartner,
    final List<PartnerProfile>? partnerHistory,
    final List<PartnerVerification>? verifications,
    final List<PartnerDevice>? devices,
  }) => PartnerManagementLoaded(
    currentPartner: currentPartner ?? this.currentPartner,
    partnerHistory: partnerHistory ?? this.partnerHistory,
    verifications: verifications ?? this.verifications,
    devices: devices ?? this.devices,
  );
}

/// State when creating a new partner
class PartnerManagementCreating extends PartnerManagementState {}

/// State when updating an existing partner
class PartnerManagementUpdating extends PartnerManagementState {
  const PartnerManagementUpdating({
    this.currentPartner,
    this.partnerHistory = const [],
  });
  final PartnerProfile? currentPartner;
  final List<PartnerProfile> partnerHistory;

  @override
  List<Object?> get props => [currentPartner, partnerHistory];
}

/// State when transitioning between partners
class PartnerManagementTransitioning extends PartnerManagementState {
  const PartnerManagementTransitioning({this.currentPartner, this.newPartner});
  final PartnerProfile? currentPartner;
  final PartnerProfile? newPartner;

  @override
  List<Object?> get props => [currentPartner, newPartner];
}

/// State when a partner operation fails
class PartnerManagementError extends PartnerManagementState {
  const PartnerManagementError({
    required this.message,
    this.currentPartner,
    this.partnerHistory = const [],
  });
  final String message;
  final PartnerProfile? currentPartner;
  final List<PartnerProfile> partnerHistory;

  @override
  List<Object?> get props => [message, currentPartner, partnerHistory];
}

/// State when a partner is successfully created
class PartnerManagementCreated extends PartnerManagementState {
  const PartnerManagementCreated({required this.partner});
  final PartnerProfile partner;

  @override
  List<Object?> get props => [partner];
}

/// State when a partner is successfully updated
class PartnerManagementUpdated extends PartnerManagementState {
  const PartnerManagementUpdated({required this.partner});
  final PartnerProfile partner;

  @override
  List<Object?> get props => [partner];
}

/// State when a partner transition is complete
class PartnerManagementTransitioned extends PartnerManagementState {
  const PartnerManagementTransitioned({this.previousPartner, this.newPartner});
  final PartnerProfile? previousPartner;
  final PartnerProfile? newPartner;

  @override
  List<Object?> get props => [previousPartner, newPartner];
}
