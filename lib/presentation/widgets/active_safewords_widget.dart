import 'dart:async';

import 'package:flutter/material.dart';

class ActiveSafewordsDialog extends StatefulWidget {
  final Set<String> activeWords;

  const ActiveSafewordsDialog({super.key, required this.activeWords});

  @override
  _ActiveSafewordsDialogState createState() => _ActiveSafewordsDialogState();
}

class _ActiveSafewordsDialogState extends State<ActiveSafewordsDialog> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    // Poll every 200ms to refresh
    _timer = Timer.periodic(Duration(milliseconds: 200), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Active Safewords'),
      content: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: widget.activeWords.map((word) {
          final isActive = widget.activeWords.contains(word);
          return AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isActive ? Colors.greenAccent : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isActive
                  ? [BoxShadow(color: Colors.green, blurRadius: 10)]
                  : [],
            ),
            child: Text(word, style: TextStyle(fontWeight: FontWeight.bold)),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          child: Text('Close'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
