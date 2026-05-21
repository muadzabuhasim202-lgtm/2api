import 'dart:math';
import 'package:flutter/material.dart';
import 'profile_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Stack(
        children: [
          ..._buildStars(),
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => Opacity(
                opacity: _fadeIn.value,
                child: Transform.scale(
                  scale: _scale.value,
                  child: child,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CustomPaint(
                      painter: _LogoPainter(),
                      size: const Size(200, 200),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTitle(),
                  const SizedBox(height: 12),
                  Text(
                    'Explore the World',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        children: const [
          TextSpan(
            text: 'Edu',
            style: TextStyle(color: Colors.white),
          ),
          TextSpan(
            text: 'Atlas',
            style: TextStyle(color: Color(0xFF4FC3F7)),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStars() {
    final random = Random(42);
    return List.generate(60, (i) {
      final x = random.nextDouble();
      final y = random.nextDouble();
      final size = random.nextDouble() * 2.5 + 0.5;
      final opacity = random.nextDouble() * 0.7 + 0.3;
      return Positioned(
        left: x * MediaQuery.of(context).size.width,
        top: y * MediaQuery.of(context).size.height,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            shape: BoxShape.circle,
          ),
        ),
      );
    });
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final globeRadius = size.width * 0.28;
    final standTopWidth = globeRadius * 0.6;
    final standBottomWidth = globeRadius * 0.9;
    final standHeight = globeRadius * 0.35;

    final globeCenter = Offset(center.dx, center.dy - size.height * 0.05);

    // Golden stand
    final standPaint = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFFFFD54F), const Color(0xFFFFB300), const Color(0xFFFF8F00)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCenter(
        center: Offset(center.dx, globeCenter.dy + globeRadius),
        width: standBottomWidth * 2,
        height: standHeight,
      ));

    final standPath = Path()
      ..moveTo(globeCenter.dx - standTopWidth / 2, globeCenter.dy + globeRadius)
      ..lineTo(globeCenter.dx + standTopWidth / 2, globeCenter.dy + globeRadius)
      ..lineTo(globeCenter.dx + standBottomWidth / 2, globeCenter.dy + globeRadius + standHeight)
      ..lineTo(globeCenter.dx - standBottomWidth / 2, globeCenter.dy + globeRadius + standHeight)
      ..close();
    canvas.drawPath(standPath, standPaint);

    // Stand base arc
    final basePaint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFFD54F), const Color(0xFFFF8F00)],
      ).createShader(Rect.fromCenter(
        center: Offset(center.dx, globeCenter.dy + globeRadius + standHeight),
        width: standBottomWidth,
        height: 8,
      ));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, globeCenter.dy + globeRadius + standHeight),
        width: standBottomWidth,
        height: 8,
      ),
      basePaint,
    );

    // Globe shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(
      Offset(globeCenter.dx + 2, globeCenter.dy + 2),
      globeRadius,
      shadowPaint,
    );

    // Globe base circle (ocean)
    final globePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1976D2),
          const Color(0xFF0D47A1),
          const Color(0xFF0A3D6B),
        ],
        center: const Alignment(0.2, 0.2),
        radius: 1.0,
      ).createShader(Rect.fromCircle(center: globeCenter, radius: globeRadius));
    canvas.drawCircle(globeCenter, globeRadius, globePaint);

    // Continents (simplified shapes)
    final continentPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFB0BEC5),
          const Color(0xFF90A4AE),
          const Color(0xFF78909C),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: globeCenter, radius: globeRadius));

    // Draw simplified continent shapes
    _drawContinent(canvas, continentPaint, globeCenter, globeRadius);

    // Globe highlight
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.25),
          Colors.transparent,
        ],
        center: const Alignment(-0.35, -0.35),
        radius: 0.6,
      ).createShader(Rect.fromCircle(center: globeCenter, radius: globeRadius));
    canvas.drawCircle(globeCenter, globeRadius, highlightPaint);

    // Grid lines (latitude/longitude)
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (var i = 1; i < 5; i++) {
      final r = globeRadius * (i / 5);
      canvas.drawOval(
        Rect.fromCenter(center: globeCenter, width: r * 2, height: r * 2),
        gridPaint,
      );
    }
    canvas.drawLine(
      Offset(globeCenter.dx - globeRadius, globeCenter.dy),
      Offset(globeCenter.dx + globeRadius, globeCenter.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(globeCenter.dx, globeCenter.dy - globeRadius),
      Offset(globeCenter.dx, globeCenter.dy + globeRadius),
      gridPaint,
    );

    // --- Open Book ---
    final bookTop = globeCenter.dy + globeRadius + standHeight * 0.3;
    final bookWidth = size.width * 0.42;
    final bookHeight = bookWidth * 0.28;

    // Book shadow
    final bookShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final bookShadowPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx + 2, bookTop + 2),
          width: bookWidth,
          height: bookHeight,
        ),
        const Radius.circular(3),
      ));
    canvas.drawPath(bookShadowPath, bookShadowPaint);

    // Book cover (blue)
    final coverPaint = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFF1565C0), const Color(0xFF0D47A1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCenter(
        center: Offset(center.dx, bookTop),
        width: bookWidth,
        height: bookHeight,
      ));

    final coverRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, bookTop),
        width: bookWidth,
        height: bookHeight,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(coverRect, coverPaint);

    // Book pages (cream) - two halves
    final pagePaint = Paint()
      ..color = const Color(0xFFFFF8E1);

    final spineX = center.dx;

    // Left page
    final leftPageRect = Rect.fromLTRB(
      center.dx - bookWidth / 2 + 3,
      bookTop - bookHeight / 2 + 3,
      spineX - 1.5,
      bookTop + bookHeight / 2 - 3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(leftPageRect, const Radius.circular(2)),
      pagePaint,
    );

    // Right page
    final rightPageRect = Rect.fromLTRB(
      spineX + 1.5,
      bookTop - bookHeight / 2 + 3,
      center.dx + bookWidth / 2 - 3,
      bookTop + bookHeight / 2 - 3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rightPageRect, const Radius.circular(2)),
      pagePaint,
    );

    // Page lines (subtle text lines)
    final linePaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 0.8;

    final leftMargin = center.dx - bookWidth / 2 + 10;
    final rightMargin = center.dx + bookWidth / 2 - 10;

    for (var i = 0; i < 4; i++) {
      final y = bookTop - bookHeight / 3 + (i * bookHeight / 4.5);
      canvas.drawLine(
        Offset(leftMargin, y),
        Offset(spineX - 5, y),
        linePaint,
      );
      canvas.drawLine(
        Offset(spineX + 5, y),
        Offset(rightMargin, y),
        linePaint,
      );
    }

    // Book spine line
    final spinePaint = Paint()
      ..color = const Color(0xFF0D47A1)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(spineX, bookTop - bookHeight / 2 + 4),
      Offset(spineX, bookTop + bookHeight / 2 - 4),
      spinePaint,
    );

    // Book highlight
    final bookHighlightPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.15),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCenter(
        center: Offset(center.dx, bookTop),
        width: bookWidth,
        height: bookHeight,
      ));
    canvas.drawRRect(coverRect, bookHighlightPaint);
  }

  void _drawContinent(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();

    // Simplified North America
    path.addOval(Rect.fromCenter(
      center: Offset(center.dx - radius * 0.25, center.dy - radius * 0.3),
      width: radius * 0.5,
      height: radius * 0.55,
    ));

    // Simplified South America
    path.addOval(Rect.fromCenter(
      center: Offset(center.dx - radius * 0.2, center.dy + radius * 0.3),
      width: radius * 0.22,
      height: radius * 0.4,
    ));

    // Simplified Europe/Asia
    path.addOval(Rect.fromCenter(
      center: Offset(center.dx + radius * 0.15, center.dy - radius * 0.2),
      width: radius * 0.55,
      height: radius * 0.4,
    ));

    // Simplified Africa
    path.addOval(Rect.fromCenter(
      center: Offset(center.dx + radius * 0.08, center.dy + radius * 0.15),
      width: radius * 0.25,
      height: radius * 0.38,
    ));

    // Simplified Australia
    path.addOval(Rect.fromCenter(
      center: Offset(center.dx + radius * 0.35, center.dy + radius * 0.45),
      width: radius * 0.18,
      height: radius * 0.15,
    ));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
