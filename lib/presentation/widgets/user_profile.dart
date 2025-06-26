// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/models/user_profile.dart';

class UserProfileWidget extends StatelessWidget {
  final UserProfile profile;

  const UserProfileWidget({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundImage: profile.photoUrl != null
                ? NetworkImage(profile.photoUrl!)
                : null,
            child: profile.photoUrl == null
                ? const Icon(Icons.person, size: 48)
                : null,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            profile.displayName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            'Age: ${profile.age}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        if (profile.affiliation != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                profile.affiliation!,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        const SizedBox(height: 24),
        Text('Achievements', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        if (profile.achievementIcons.isEmpty)
          const Text('No achievements yet.')
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: profile.achievementIcons.map((iconPath) {
              final imagePath =
                  'assets/consent_icons/consent_icon_$iconPath.png';
              return Image.asset(imagePath, width: 64, height: 64);
            }).toList(),
          ),
      ],
    );
  }
}
