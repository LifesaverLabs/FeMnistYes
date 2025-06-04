import 'package:flutter/material.dart';

class AdamEveAvatars extends StatefulWidget {
  final double size;
  final bool showLabels;
  final bool animate;
  final EdgeInsets padding;

  const AdamEveAvatars({
    super.key,
    this.size = 60,
    this.showLabels = false,
    this.animate = true,
    this.padding = const EdgeInsets.all(0),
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

    _floatAnimation = Tween<double>(
      begin: -5,
      end: 5,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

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
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.translate(
                offset: widget.animate ? Offset(0, _floatAnimation.value) : Offset.zero,
                child: _buildAvatar(
                  name: 'Adam',
                  color: Colors.blue.shade600,
                  glowOpacity: widget.animate ? _glowAnimation.value : 1.0,
                ),
              ),
              SizedBox(width: widget.size * 0.4),
              Transform.translate(
                offset: widget.animate ? Offset(0, -_floatAnimation.value) : Offset.zero,
                child: _buildAvatar(
                  name: 'Eve',
                  color: Colors.pink.shade600,
                  glowOpacity: widget.animate ? _glowAnimation.value : 1.0,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatar({
    required String name,
    required Color color,
    required double glowOpacity,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3 * glowOpacity),
                blurRadius: widget.size * 0.3,
                spreadRadius: widget.size * 0.1,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _AvatarPainter(
              color: color,
              name: name,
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

class _AvatarPainter extends CustomPainter {
  final Color color;
  final String name;

  _AvatarPainter({
    required this.color,
    required this.name,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Gradient background
    final gradient = RadialGradient(
      colors: [
        color.withValues(alpha: 0.3),
        color.withValues(alpha: 0.1),
      ],
      stops: const [0.5, 1.0],
    );

    final gradientPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );

    canvas.drawCircle(center, radius, gradientPaint);

    // Border
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius - 1.5, borderPaint);

    // Inner design - silhouette
    _drawSilhouette(canvas, size, center, radius);
  }

  void _drawSilhouette(Canvas canvas, Size size, Offset center, double radius) {
    final path = Path();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (name == 'Adam') {
      // Adam silhouette - professional male figure
      // Head
      path.addOval(Rect.fromCenter(
        center: Offset(center.dx, center.dy - radius * 0.3),
        width: radius * 0.6,
        height: radius * 0.7,
      ));
      
      // Shoulders and torso (business suit shape)
      path.moveTo(center.dx - radius * 0.4, center.dy);
      path.quadraticBezierTo(
        center.dx - radius * 0.5, center.dy + radius * 0.1,
        center.dx - radius * 0.5, center.dy + radius * 0.4,
      );
      path.lineTo(center.dx + radius * 0.5, center.dy + radius * 0.4);
      path.quadraticBezierTo(
        center.dx + radius * 0.5, center.dy + radius * 0.1,
        center.dx + radius * 0.4, center.dy,
      );
      path.close();
      
      // Tie detail
      final tiePath = Path();
      tiePath.moveTo(center.dx, center.dy - radius * 0.05);
      tiePath.lineTo(center.dx - radius * 0.05, center.dy + radius * 0.3);
      tiePath.lineTo(center.dx + radius * 0.05, center.dy + radius * 0.3);
      tiePath.close();
      
      canvas.drawPath(tiePath, Paint()..color = color.withValues(alpha: 0.7));
    } else {
      // Eve silhouette - professional female figure
      // Head with hair
      path.addOval(Rect.fromCenter(
        center: Offset(center.dx, center.dy - radius * 0.3),
        width: radius * 0.65,
        height: radius * 0.7,
      ));
      
      // Hair waves
      path.moveTo(center.dx - radius * 0.35, center.dy - radius * 0.5);
      path.quadraticBezierTo(
        center.dx - radius * 0.45, center.dy - radius * 0.3,
        center.dx - radius * 0.4, center.dy - radius * 0.1,
      );
      
      path.moveTo(center.dx + radius * 0.35, center.dy - radius * 0.5);
      path.quadraticBezierTo(
        center.dx + radius * 0.45, center.dy - radius * 0.3,
        center.dx + radius * 0.4, center.dy - radius * 0.1,
      );
      
      // Shoulders and torso (professional attire)
      path.moveTo(center.dx - radius * 0.35, center.dy);
      path.quadraticBezierTo(
        center.dx - radius * 0.45, center.dy + radius * 0.1,
        center.dx - radius * 0.45, center.dy + radius * 0.4,
      );
      path.lineTo(center.dx + radius * 0.45, center.dy + radius * 0.4);
      path.quadraticBezierTo(
        center.dx + radius * 0.45, center.dy + radius * 0.1,
        center.dx + radius * 0.35, center.dy,
      );
      path.close();
    }

    // Apply gradient to silhouette
    final silhouetteGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color,
        color.withValues(alpha: 0.8),
      ],
    );

    paint.shader = silhouetteGradient.createShader(
      Rect.fromCircle(center: center, radius: radius),
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AvatarPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.name != name;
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
        Container(
          width: 1,
          height: size * 0.6,
          color: Colors.grey.shade400,
        ),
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
        border: Border.all(
          color: color,
          width: 2,
        ),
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