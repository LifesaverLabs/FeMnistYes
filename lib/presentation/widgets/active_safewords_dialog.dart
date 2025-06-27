// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';

class Safeword {

  const Safeword(
    this.name,
    this.color,
    this.description,
    this.effectDescription,
    this.whenToUse,
  );
  final String name;
  final Color color;
  final String description;
  final String effectDescription;
  final String whenToUse;
}

class ActiveSafewordsDialog extends StatefulWidget {

  const ActiveSafewordsDialog({required this.activeWords, super.key});
  final Set<String> activeWords;

  @override
  ActiveSafewordsDialogState createState() => ActiveSafewordsDialogState();
}

class ActiveSafewordsDialogState extends State<ActiveSafewordsDialog> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  final List<Safeword> safewords = const [
    Safeword(
      'Game on!',
      Colors.green,
      'Signals enthusiastic consent.',
      'Pumps up the consent score.',
      'When you want to take your clothes off 😊',
    ),
    Safeword(
      'Yes! Yes! Yes!',
      Colors.green,
      'Ecstasy and extreme enthusiasm.',
      'Pumps up the consent score beyond the ceiling.',
      'In moments of peak pleasure 🎉',
    ),
    Safeword(
      'Yes! Yes!!',
      Colors.green,
      'Expresses strong agreement.',
      'Pumps up the consent score.',
      'To reward awesome bedroom activities!',
    ),
    Safeword(
      'Green Light',
      Colors.green,
      'Signals clear consent.',
      'Pumps up the consent score.',
      'Grant permission or start sex again after a timeout, yellow light, or red light',
    ),
    Safeword(
      'Yellow Light',
      Colors.yellow,
      'Signals caution or discomfort.',
      'Reduces the consent score.',
      "If you're unsatisfied and want to pause, say yellow light",
    ),
    Safeword(
      'Stop',
      Colors.yellow,
      "Requests immediate cessation of activity, but it's context-dependent.",
      "Doesn't reduce the consent score because you might be saying 'Stop using so much lube'. Nonemergency, unless you clarify or hit the emergency call button, or unless you fall below a C score.",
      "Stop is a nonemergency safeword that's contextually ambiguous. Make sure you make clear exactly what you mean: stop what, for how long, and why",
    ),
    Safeword(
      'Red Light',
      Colors.red,
      'Signals immediate stop needed.',
      'Reduces the consent score down to red zone. Nonemergency, unless you fall below a C score.',
      'For nonemergency stop, say red light',
    ),
    Safeword(
      'Red Flag',
      Color(0xFFFF6347),
      'Indicates serious safety concern.',
      'Reduces the consent score down to red zone. Nonemergency unless you fall below a C score.',
      "When you want a hard stop and a timeout but don't want to stop everything.",
    ),
    Safeword(
      'Code Red',
      Color(0xFFFF6347),
      'Signals emergency situation.',
      'Reduces the consent score down to red zone and transitions to emergency mode.',
      'Use in an emergency when you want to someone to talk to and even someone to come help. We treat this like another kind of Drop and Roll.',
    ),
    Safeword(
      'Just Testing!',
      Colors.green,
      'Used for practice or testing to reverse whatever the last safeword was',
      'Reverses whatever the last safeword was',
      'Only use sincerely to cancel a test or mistaken activation.',
    ),
    //    Safeword('Nailing it!', Colors.green, 'Indicates everything is going well.', 'Pumps up the consent score.', 'High praise for her or him hitting the spot'),
    //    Safeword('Timeout', Colors.yellow, 'Requests a break in activity.', 'No effect on score.', 'Whenever you want to take a minute to talk'),
    //    Safeword('UAG Stop', Colors.red, "The universal stop codon in biology - signals strong, permanent, final, nondebateable stop. Way more clear and unambiguous to us than simple 'Stop' alone. Nonemergency, unless you fall below a C score.', 'Reduces the consent score down to red zone.', 'Use when you want a hard stop, Works best with biology students."),
    //    Safeword('Drop and Roll!', Color(0xFFFF6347), 'Emergency safety protocol.', 'Reduces the consent score down to red zone and transitions to emergency mode.', 'When you want him or her to get out of bed immediately. We treat this lke another kind of Code Red.'),
    //    Safeword('Start Recording Conflict (Audio)', Colors.red, 'Begins audio conflict recording', 'No effect on score.', "When you want a private record of what's audible in the room."),
    //    Safeword('Stop Recording Conflict (Audio)', Colors.green, 'Ends audio conflict recording', 'No effect on score.', "Let's you stop and save a conflict recording that started earlier, or dissent on recording."),
  ];

  @override
  Widget build(final BuildContext context) => AlertDialog(
      title: const Text('Active Safewords'),
      content: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: safewords.map((final word) {
          final isActive = widget.activeWords.contains(word.name);
          final activeColor = word.color;

          return GestureDetector(
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (final context) => AlertDialog(
                  title: Text(word.name),
                  content: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black),
                      children: <TextSpan>[
                        TextSpan(text: '${word.description}\n\n'),
                        const TextSpan(
                          text: 'Score Effect\n',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: '${word.effectDescription}\n\n'),
                        const TextSpan(
                          text: 'When to Use\n',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: word.whenToUse),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: isActive ? 1.1 : 1.0),
              duration: const Duration(milliseconds: 300),
              builder: (final context, final scale, final child) =>
                  Transform.scale(scale: scale, child: child),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? activeColor : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: activeColor.withAlpha((0.7 * 255).round()),
                            blurRadius: 15,
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  word.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.black : Colors.black87,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
}
