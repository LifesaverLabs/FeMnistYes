// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';

class AccountHomeScreenStep1 extends StatefulWidget {
  const AccountHomeScreenStep1({super.key});

  @override
  State<AccountHomeScreenStep1> createState() => _AccountHomeScreenStep1State();
}

class _AccountHomeScreenStep1State extends State<AccountHomeScreenStep1> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    // Step 1: Use BaseScaffold but keep simple ListView
    return BaseScaffold(
      title: 'Account - Step 1',
      canGoBack: true,
      body: ListView.builder(
        itemCount: 50,
        itemBuilder: (final context, final index) {
          if (index == 0) {
            // First item is the test button
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/testScroll');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Test Scrolling Screen'),
              ),
            );
          }

          // Regular list items
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              title: Text('BaseScaffold Item ${index - 1}'),
              subtitle: const Text('Tap to test interaction'),
              onTap: () {
                // print('Tapped on item ${index - 1}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Tapped item ${index - 1}')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
