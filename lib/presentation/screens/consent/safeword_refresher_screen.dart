import 'package:flutter/material.dart';

class SafewordRefresherScreen extends StatelessWidget {
  final String consentMode;
  final bool practiceMode;
  const SafewordRefresherScreen({
    Key? key,
    required this.consentMode,
    required this.practiceMode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Safeword Refresher'),
        backgroundColor: Colors.deepPurpleAccent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'The Most Important Safewords',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                _SafewordCard(
                  title: '“Yes Yes” & “Yes Yes Yes”',
                  subtitle: 'Enthusiastic and Orgasmic Yes',
                  description: 'Use “Yes Yes” for enthusiastic consent and “Yes Yes Yes” for orgasmic consent. Enthusiastic communication is sexy and clear!',
                  icon: Icons.favorite,
                  color: Colors.pinkAccent,
                ),
                _SafewordCard(
                  title: 'Safeword Stop Light',
                  subtitle: '“Green Light“, “Yellow Light“, “Red Light“',
                  description: '“Green Light” = Go!\n“Yellow Light” = Slow down, check in.\n“Red Light” = Stop immediately.',
                  icon: Icons.traffic,
                  color: Colors.green,
                ),
                _SafewordCard(
                  title: '“Timeout“',
                  subtitle: 'Pause & Talk',
                  description: 'Say “Timeout“ to pause everything. There is no score change—just take your time to talk and reconnect.',
                  icon: Icons.pause_circle_filled,
                  color: Colors.amber,
                ),
                _SafewordCard(
                  title: '“Code Red“ or “Drop and Roll“',
                  subtitle: 'Emergency Stop',
                  description: 'Say “Code Red“ or “Drop and Roll“ for an emergency stop. All action must stop immediately, no questions asked. If you hear Drop and Roll, drop out of bed, get dressed, and get ready to go.',
                  icon: Icons.warning,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed(
                      '/listening',
                      arguments: {
                        'consentMode': consentMode,
                        'practiceMode': practiceMode,
                      },
                    );
                  },
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SafewordCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;

  const _SafewordCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 36),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: color.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
