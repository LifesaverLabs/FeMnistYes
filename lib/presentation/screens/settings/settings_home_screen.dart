// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SettingsHomeScreen extends StatelessWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      children: [
        // Prominent feedback card at the top
        Card(
          margin: const EdgeInsets.all(16),
          color: Colors.blue.shade50,
          child: ListTile(
            title: const Text(
              'Send Us Feedback',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Bug reports, feature requests, or anything else',
            ),
            leading: const Icon(Icons.feedback, color: Colors.blue, size: 32),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.pushNamed(context, '/feedback');
            },
          ),
        ),
        const Divider(),
        ListTile(
          title: const Text('Safeword Recognition Self-Test'),
          subtitle: const Text('Study speech detection quality'),
          leading: const Icon(Icons.science, color: Colors.red),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.pushNamed(context, '/sherpaTest');
          },
        ),
        const Divider(),
        ListTile(
          title: const Text('Consent Settings'),
          subtitle: const Text(
            'Manage partner-specific consent configurations',
          ),
          leading: const Icon(Icons.favorite, color: Colors.pink),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.pushNamed(context, '/consentSettings');
          },
        ),
        const Divider(),
        ListTile(
          title: const Text('Preferences'),
          subtitle: const Text('Your lane and how you identify'),
          leading: const Icon(Icons.tune, color: Colors.deepPurple),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.pushNamed(context, '/preferences');
          },
        ),
        const Divider(),
        // Privacy & Legal (APP-310): re-read your agreements, manage
        // optional consents. Honestly fills part of the slot the dead
        // 'Privacy & Security' tile pretended to (removed in APP-309).
        ListTile(
          title: const Text('Privacy & Legal'),
          subtitle: const Text('Your agreements and optional consents'),
          leading: const Icon(Icons.policy_outlined),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.pushNamed(context, '/privacyLegal');
          },
        ),
        const Divider(),
        // Dead placeholder tiles removed (APP-309): a tile that looks
        // tappable but does nothing erodes trust. Biometrics/PIN already
        // live on the Partner & Account tab; General Settings,
        // Notifications, and About return when they actually exist.
        ListTile(
          title: const Text('Open Source Licenses'),
          subtitle: const Text('View licenses for included packages'),
          leading: const Icon(Icons.description),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.pushNamed(context, '/ossLicenses');
          },
        ),
        // Show developer options only in debug mode
        if (kDebugMode) ...[
          const Divider(thickness: 2),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Developer Options',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
          ListTile(
            title: const Text('Database Debug Tool'),
            subtitle: const Text('Query and inspect the encrypted database'),
            leading: const Icon(Icons.storage, color: Colors.red),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.pushNamed(context, '/debugDatabase');
            },
          ),
          const ListTile(
            title: Text('Clear All Data'),
            subtitle: Text('Reset app to initial state'),
            leading: Icon(Icons.delete_forever, color: Colors.red),
            trailing: Icon(Icons.arrow_forward_ios),
          ),
        ],
      ],
    ),
  );
}
