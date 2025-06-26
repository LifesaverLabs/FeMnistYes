// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class SettingsHomeScreen extends StatelessWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const ListTile(
            title: Text('General Settings'),
            subtitle: Text('Configure app preferences'),
            leading: Icon(Icons.settings),
          ),
          const Divider(),
          const ListTile(
            title: Text('Notifications'),
            subtitle: Text('Manage notification preferences'),
            leading: Icon(Icons.notifications),
          ),
          const Divider(),
          const ListTile(
            title: Text('Privacy & Security'),
            subtitle: Text('PIN, biometrics, and data settings'),
            leading: Icon(Icons.security),
          ),
          const Divider(),
          const ListTile(
            title: Text('About'),
            subtitle: Text('App version and information'),
            leading: Icon(Icons.info),
          ),
          // Show developer options only in debug mode
          if (kDebugMode) ...[
            const Divider(thickness: 2),
            const Padding(
              padding: EdgeInsets.all(16.0),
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
              title: Text('Wake Word Test'),
              subtitle: Text('Test wake word detection'),
              leading: Icon(Icons.mic, color: Colors.red),
              trailing: Icon(Icons.arrow_forward_ios),
            ),
            ListTile(
              title: const Text('Sherpa ONNX Test'),
              subtitle: const Text('Experimental ASR and phrase detection'),
              leading: const Icon(Icons.science, color: Colors.red),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pushNamed(context, '/sherpaTest');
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
}
