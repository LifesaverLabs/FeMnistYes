// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';

class TestScrollScreen extends StatelessWidget {
  const TestScrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Test Scrolling",
      canGoBack: true,
      body: ListView.builder(
        itemCount: 50,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('Item $index'),
            subtitle: Text('This is a test item to verify scrolling works'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Tapped item $index')),
              );
            },
          );
        },
      ),
    );
  }
}
