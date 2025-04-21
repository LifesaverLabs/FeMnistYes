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
    final safewords = [
      "Yes! Yes!! Yes!!!",
      "Yes Yes!",
      "Pineapple",
      "Green Light",
      "Yellow Light",
      "Red Light",
      "Red Flag",
      "Start Recording",
      "Stop Recording"
    ];

    final safewordColors = {
      "Yes! Yes!! Yes!!!": Colors.green,
      "Yes Yes!": Colors.green,
      "Pineapple": Colors.yellow,
      "Green Light": Colors.green,
      "Yellow Light": Colors.yellow,
      "Red Light": Colors.red,
      "Red Flag": Color(0xFFFF6347),
      "Start Recording": Colors.red,
      "Stop Recording": Colors.green
    };

    return AlertDialog(
      title: Text('Active Safewords'),
      content: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: safewords.map((word) {
          final isActive = widget.activeWords.contains(word);
          final activeColor = safewordColors[word] ?? Colors.greenAccent;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 1.0, end: isActive ? 1.1 : 1.0),
            duration: Duration(milliseconds: 300),
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: child,
            ),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isActive ? activeColor : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isActive
                    ? [BoxShadow(color: activeColor.withOpacity(0.7), blurRadius: 15)]
                    : [],
              ),
              child: Text(
                word,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.black : Colors.black87,
                ),
              ),
            ),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Close"),
        ),
      ],
    );
  }
}
