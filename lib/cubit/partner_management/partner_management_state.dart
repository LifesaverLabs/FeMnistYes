// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:equatable/equatable.dart';
import '../../models/partner_profile.dart';
import '../../models/partner_verification.dart';
import '../../models/partner_device.dart';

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
  final PartnerProfile? currentPartner;
  final List<PartnerProfile> partnerHistory;
  final List<PartnerVerification> verifications;
  final List<PartnerDevice> devices;
  
  const PartnerManagementLoaded({
    this.currentPartner,
    this.partnerHistory = const [],
    this.verifications = const [],
    this.devices = const [],
  });
  
  @override
  List<Object?> get props => [currentPartner, partnerHistory, verifications, devices];
  
  PartnerManagementLoaded copyWith({
    PartnerProfile? currentPartner,
    List<PartnerProfile>? partnerHistory,
    List<PartnerVerification>? verifications,
    List<PartnerDevice>? devices,
  }) {
    return PartnerManagementLoaded(
      currentPartner: currentPartner ?? this.currentPartner,
      partnerHistory: partnerHistory ?? this.partnerHistory,
      verifications: verifications ?? this.verifications,
      devices: devices ?? this.devices,
    );
  }
}

/// State when creating a new partner
class PartnerManagementCreating extends PartnerManagementState {}

/// State when updating an existing partner
class PartnerManagementUpdating extends PartnerManagementState {
  final PartnerProfile? currentPartner;
  final List<PartnerProfile> partnerHistory;
  
  const PartnerManagementUpdating({
    this.currentPartner,
    this.partnerHistory = const [],
  });
  
  @override
  List<Object?> get props => [currentPartner, partnerHistory];
}

/// State when transitioning between partners
class PartnerManagementTransitioning extends PartnerManagementState {
  final PartnerProfile? currentPartner;
  final PartnerProfile? newPartner;
  
  const PartnerManagementTransitioning({
    this.currentPartner,
    this.newPartner,
  });
  
  @override
  List<Object?> get props => [currentPartner, newPartner];
}

/// State when a partner operation fails
class PartnerManagementError extends PartnerManagementState {
  final String message;
  final PartnerProfile? currentPartner;
  final List<PartnerProfile> partnerHistory;
  
  const PartnerManagementError({
    required this.message,
    this.currentPartner,
    this.partnerHistory = const [],
  });
  
  @override
  List<Object?> get props => [message, currentPartner, partnerHistory];
}

/// State when a partner is successfully created
class PartnerManagementCreated extends PartnerManagementState {
  final PartnerProfile partner;
  
  const PartnerManagementCreated({required this.partner});
  
  @override
  List<Object?> get props => [partner];
}

/// State when a partner is successfully updated
class PartnerManagementUpdated extends PartnerManagementState {
  final PartnerProfile partner;
  
  const PartnerManagementUpdated({required this.partner});
  
  @override
  List<Object?> get props => [partner];
}

/// State when a partner transition is complete
class PartnerManagementTransitioned extends PartnerManagementState {
  final PartnerProfile? previousPartner;
  final PartnerProfile? newPartner;
  
  const PartnerManagementTransitioned({
    this.previousPartner,
    this.newPartner,
  });
  
  @override
  List<Object?> get props => [previousPartner, newPartner];
}