// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';

class AdamEveAvatars extends StatefulWidget {
  final double size;
  final bool showLabels;
  final bool animate;
  final EdgeInsets padding;
  final bool showTogether; // New option to show the combined image

  const AdamEveAvatars({
    super.key,
    this.size = 60,
    this.showLabels = false,
    this.animate = true,
    this.padding = const EdgeInsets.all(0),
    this.showTogether = false,
  });

  @override
  State<AdamEveAvatars> createState() => _AdamEveAvatarsState();
}

class _AdamEveAvatarsState extends State<AdamEveAvatars>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _glowController;
  late Animation<double> _floatAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _floatAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    if (widget.animate) {
      _floatController.repeat(reverse: true);
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding,
      child: AnimatedBuilder(
        animation: Listenable.merge([_floatAnimation, _glowAnimation]),
        builder: (context, child) {
          if (widget.showTogether) {
            // Show the combined Adam & Eve image
            return Transform.translate(
              offset: widget.animate
                  ? Offset(0, _floatAnimation.value)
                  : Offset.zero,
              child: _buildTogetherAvatar(),
            );
          } else {
            // Show Adam and Eve separately
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: widget.animate
                      ? Offset(0, _floatAnimation.value)
                      : Offset.zero,
                  child: _buildAvatar(
                    name: 'Adam',
                    imagePath: 'assets/avatars/AdamAvatar200px.png',
                    color: Colors.blue.shade600,
                  ),
                ),
                SizedBox(width: widget.size * 0.4),
                Transform.translate(
                  offset: widget.animate
                      ? Offset(0, -_floatAnimation.value)
                      : Offset.zero,
                  child: _buildAvatar(
                    name: 'Eve',
                    imagePath: 'assets/avatars/EveAvatar200px.png',
                    color: Colors.pink.shade600,
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildTogetherAvatar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: widget.size * 1.6, // Wider for the combined image
          height: widget.size * 1.6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.size * 0.2),
            boxShadow: widget.animate
                ? [
                    BoxShadow(
                      color: Colors.purple.withValues(
                        alpha: 0.3 * _glowAnimation.value,
                      ),
                      blurRadius: widget.size * 0.3,
                      spreadRadius: widget.size * 0.1,
                    ),
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.size * 0.2),
            child: Image.asset(
              'assets/avatars/AdamEveTogetherAvatar200px.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.purple.withValues(alpha: 0.1),
                  child: const Icon(Icons.people, color: Colors.purple),
                );
              },
            ),
          ),
        ),
        if (widget.showLabels) ...[
          const SizedBox(height: 8),
          Text(
            'Adam & Eve',
            style: TextStyle(
              fontSize: widget.size * 0.25,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAvatar({
    required String name,
    required String imagePath,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: widget.animate
                ? [
                    BoxShadow(
                      color: color.withValues(
                        alpha: 0.3 * _glowAnimation.value,
                      ),
                      blurRadius: widget.size * 0.3,
                      spreadRadius: widget.size * 0.1,
                    ),
                  ]
                : [],
          ),
          child: ClipOval(
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to a simple colored circle with initial
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.2),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      name[0],
                      style: TextStyle(
                        color: color,
                        fontSize: widget.size * 0.4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.showLabels) ...[
          const SizedBox(height: 8),
          Text(
            name,
            style: TextStyle(
              fontSize: widget.size * 0.25,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ],
    );
  }
}

// Compact version for inline use
class AdamEveCompactAvatars extends StatelessWidget {
  final double size;
  final Color? adamColor;
  final Color? eveColor;

  const AdamEveCompactAvatars({
    super.key,
    this.size = 30,
    this.adamColor,
    this.eveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildCompactAvatar('A', adamColor ?? Colors.blue.shade600),
        const SizedBox(width: 4),
        Container(width: 1, height: size * 0.6, color: Colors.grey.shade400),
        const SizedBox(width: 4),
        _buildCompactAvatar('E', eveColor ?? Colors.pink.shade600),
      ],
    );
  }

  Widget _buildCompactAvatar(String initial, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.5,
          ),
        ),
      ),
    );
  }
}
