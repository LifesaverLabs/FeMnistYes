// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../cubit/partner_management/partner_management_cubit.dart';
import '../../../cubit/partner_management/partner_management_state.dart';
import '../../../models/partner_profile.dart';
import '../../../models/partner_verification.dart';
import '../../../models/partner_device.dart';
import 'create_partner_dialog.dart';

/// Screen for viewing and managing the current partner profile
class PartnerProfileScreen extends StatelessWidget {
  const PartnerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Partner Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreatePartnerDialog(context),
            tooltip: 'Add New Partner',
          ),
        ],
      ),
      body: BlocBuilder<PartnerManagementCubit, PartnerManagementState>(
        builder: (context, state) {
          if (state is PartnerManagementLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is PartnerManagementError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<PartnerManagementCubit>().loadPartnerData();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          
          if (state is PartnerManagementLoaded) {
            if (state.currentPartner == null) {
              return _buildNoPartnerView(context);
            }
            
            return _buildPartnerProfile(context, state);
          }
          
          return const Center(child: Text('No partner data available'));
        },
      ),
    );
  }
  
  Widget _buildNoPartnerView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_add, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'No Current Partner',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Add a partner to start tracking consent'),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreatePartnerDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Partner'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPartnerProfile(BuildContext context, PartnerManagementLoaded state) {
    final partner = state.currentPartner!;
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: partner.profilePhotoUrl != null
                        ? NetworkImage(partner.profilePhotoUrl!)
                        : null,
                    child: partner.profilePhotoUrl == null
                        ? Text(
                            partner.displayName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(fontSize: 32),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          partner.displayName,
                          style: theme.textTheme.headlineSmall,
                        ),
                        if (partner.age != null)
                          Text(
                            'Age: ${partner.age}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        _buildVerificationBadge(partner.verificationLevel),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showEditPartnerDialog(context, partner),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Relationship Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Relationship',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow('Type', partner.relationshipType),
                  _buildInfoRow('Status', partner.relationshipStatus.displayName),
                  if (partner.relationshipStartDate != null)
                    _buildInfoRow(
                      'Started',
                      DateFormat.yMMMd().format(partner.relationshipStartDate!),
                    ),
                  if (partner.emergencyContact)
                    _buildInfoRow('Emergency Contact', 'Yes'),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Verification Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Verification',
                        style: theme.textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddVerificationDialog(context),
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.verifications.isEmpty)
                    const Text('No verifications yet')
                  else
                    ...state.verifications.map((v) => _buildVerificationItem(v)),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Devices Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Trusted Devices',
                        style: theme.textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddDeviceDialog(context),
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.devices.isEmpty)
                    const Text('No devices registered')
                  else
                    ...state.devices.map((d) => _buildDeviceItem(d)),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showTransitionPartnerDialog(context),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Change Partner'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.orange,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDeletePartner(context, partner),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildVerificationBadge(VerificationLevel level) {
    Color color;
    String text;
    
    switch (level) {
      case VerificationLevel.unverified:
        color = Colors.grey;
        text = 'Unverified';
        break;
      case VerificationLevel.basic:
        color = Colors.blue;
        text = 'Basic';
        break;
      case VerificationLevel.standard:
        color = Colors.green;
        text = 'Standard';
        break;
      case VerificationLevel.enhanced:
        color = Colors.orange;
        text = 'Enhanced';
        break;
      case VerificationLevel.premium:
        color = Colors.purple;
        text = 'Premium';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12),
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value),
        ],
      ),
    );
  }
  
  Widget _buildVerificationItem(PartnerVerification verification) {
    return ListTile(
      leading: Icon(
        verification.isValid ? Icons.verified : Icons.pending,
        color: verification.isValid ? Colors.green : Colors.orange,
      ),
      title: Text(verification.verificationType.displayName),
      subtitle: Text(verification.verificationStatus.displayName),
      trailing: verification.verifiedAt != null
          ? Text(DateFormat.MMMd().format(verification.verifiedAt!))
          : null,
    );
  }
  
  Widget _buildDeviceItem(PartnerDevice device) {
    return ListTile(
      leading: Text(device.deviceType.icon, style: const TextStyle(fontSize: 24)),
      title: Text(device.displayName),
      subtitle: Text('Trust: ${device.trustLevel.trustLevelDescription}'),
      trailing: device.isRecentlyActive
          ? const Icon(Icons.circle, color: Colors.green, size: 12)
          : const Icon(Icons.circle, color: Colors.grey, size: 12),
    );
  }
  
  void _showCreatePartnerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreatePartnerDialog(),
    );
  }
  
  void _showEditPartnerDialog(BuildContext context, PartnerProfile partner) {
    // TODO: Implement edit partner dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit partner dialog not implemented')),
    );
  }
  
  void _showAddVerificationDialog(BuildContext context) {
    // TODO: Implement add verification dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add verification dialog not implemented')),
    );
  }
  
  void _showAddDeviceDialog(BuildContext context) {
    // TODO: Implement add device dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add device dialog not implemented')),
    );
  }
  
  void _showTransitionPartnerDialog(BuildContext context) {
    // TODO: Implement partner transition dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partner transition dialog not implemented')),
    );
  }
  
  void _confirmDeletePartner(BuildContext context, PartnerProfile partner) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Partner?'),
        content: Text('Are you sure you want to delete ${partner.displayName}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<PartnerManagementCubit>().deletePartner(partner.partnerId);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// Extension for display helpers
extension RelationshipStatusExtension on RelationshipStatus {
  String get displayName {
    switch (this) {
      case RelationshipStatus.active:
        return 'Active';
      case RelationshipStatus.paused:
        return 'Paused';
      case RelationshipStatus.ended:
        return 'Ended';
      case RelationshipStatus.blocked:
        return 'Blocked';
    }
  }
}