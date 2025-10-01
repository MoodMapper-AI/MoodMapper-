import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:moodmapper/screens/scripture/scripture_screen.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _pulseController;
  late AnimationController _dotController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pulseController.dispose();
    _dotController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _navigateToScripture() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ScriptureScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // Animated chat bubble
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Opacity(
                        opacity: value,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 18),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFFE91E63), width: 2),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE91E63).withOpacity(0.2),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: AnimatedBuilder(
                            animation: _dotController,
                            builder: (context, child) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(3, (index) {
                                  final delay = index * 0.3;
                                  final animation =
                                      (_dotController.value + delay) % 1.0;
                                  final scale = 1.0 +
                                      (math.sin(animation * 2 * math.pi) * 0.3);

                                  return Container(
                                    margin: EdgeInsets.only(
                                        left: index > 0 ? 10 : 0),
                                    child: Transform.scale(
                                      scale: scale,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE91E63)
                                              .withOpacity(0.7 + (scale - 1.0)),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // Triangle
                CustomPaint(
                  size: const Size(20, 12),
                  painter: TrianglePainter(),
                ),
                const SizedBox(height: 50),
                // Waveform with container
                Container(
                  height: 120,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: AppleMusicWaveformPainter(
                          animation: _waveController.value,
                          isRecording: _isRecording,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 40),
                // Status text
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _isRecording ? 'LISTENING' : 'TAP TO RECORD',
                    key: ValueKey(_isRecording),
                    style: const TextStyle(
                      color: Color(0xFFE91E63),
                      fontSize: 20,
                      letterSpacing: 6,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
                const Spacer(),
                // Record button with pulse animation
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isRecording = !_isRecording;
                    });
                    if (_isRecording) {
                      _navigateToScripture();
                    }
                  },
                  child: ScaleTransition(
                    scale: _isRecording
                        ? _pulseAnimation
                        : const AlwaysStoppedAnimation(1.0),
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFE91E63),
                            Color(0xFF9C27B0),
                          ],
                        ),
                        boxShadow: _isRecording
                            ? [
                                BoxShadow(
                                  color:
                                      const Color(0xFFE91E63).withOpacity(0.6),
                                  blurRadius: 40,
                                  spreadRadius: 15,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color:
                                      const Color(0xFFE91E63).withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                      ),
                      child: Icon(
                        _isRecording ? Icons.stop : Icons.circle,
                        color: Colors.white,
                        size: _isRecording ? 32 : 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // Question text
                const Text(
                  'How are you feeling today?',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE91E63)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width / 2 - 8, 0)
      ..lineTo(size.width / 2 + 8, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppleMusicWaveformPainter extends CustomPainter {
  final double animation;
  final bool isRecording;

  AppleMusicWaveformPainter({
    required this.animation,
    required this.isRecording,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    const barWidth = 4.0;
    const spacing = 4.0;
    final barCount = (size.width / (barWidth + spacing)).floor();
    final centerIndex = barCount / 2;

    for (int i = 0; i < barCount; i++) {
      final distanceFromCenter = (i - centerIndex).abs() / centerIndex;
      final normalizedPosition = i / barCount;

      // Apple Music-style wave with multiple harmonics
      final wave1 = math
          .sin((normalizedPosition * 8 * math.pi) + (animation * 2 * math.pi));
      final wave2 = math.sin(
              (normalizedPosition * 4 * math.pi) + (animation * 3 * math.pi)) *
          0.5;
      final wave3 = math.sin((normalizedPosition * 12 * math.pi) +
              (animation * 1.5 * math.pi)) *
          0.3;
      final combinedWave = (wave1 + wave2 + wave3) / 1.8;

      // Height calculation with smoother center emphasis
      final centerBoost = 1.0 - (distanceFromCenter * distanceFromCenter * 0.5);
      final baseHeight = centerBoost * 0.6;

      final animatedHeight = isRecording
          ? baseHeight * (0.4 + (combinedWave * 0.5 + 0.5) * 0.6)
          : baseHeight * 0.15;

      final barHeight = size.height * animatedHeight;

      // Smooth gradient from pink to purple to blue
      Color barColor;
      if (normalizedPosition < 0.5) {
        barColor = Color.lerp(
          const Color(0xFFE91E63),
          const Color(0xFF9C27B0),
          normalizedPosition * 2,
        )!;
      } else {
        barColor = Color.lerp(
          const Color(0xFF9C27B0),
          const Color(0xFF2196F3),
          (normalizedPosition - 0.5) * 2,
        )!;
      }

      // Add opacity variation for depth
      final opacity =
          isRecording ? (0.7 + (combinedWave * 0.5 + 0.5) * 0.3) : 0.5;
      paint.color = barColor.withOpacity(opacity);

      final x = i * (barWidth + spacing);
      final y = (size.height - barHeight) / 2;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          const Radius.circular(2.5),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
