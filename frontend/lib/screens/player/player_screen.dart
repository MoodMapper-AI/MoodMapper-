import 'package:flutter/material.dart';
import 'package:moodmapper/screens/faith/faith_screen.dart';
import 'package:moodmapper/screens/notifications/notifications_screen.dart';
import 'package:moodmapper/screens/playlist/playlist_screen.dart';
import 'dart:math' as math;
import 'package:moodmapper/screens/record/listening_screen.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with TickerProviderStateMixin {
  double _sliderValue = 0.5;
  bool _isPlaying = false;
  late AnimationController _animationController;
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;
  int _selectedNavIndex = 1; // Voice is selected by default

  @override
  void initState() {
    super.initState();

    // Visualizer animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Pulse animation for play button
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Fade in animation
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
    _animationController.dispose();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _animationController.repeat();
      } else {
        _animationController.stop();
      }
    });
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
                const SizedBox(height: 20),
                // Top bar with icons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.person, color: Colors.white),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications,
                              color: Colors.white),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Animated circular visualizer
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: _isPlaying
                            ? [
                                BoxShadow(
                                  color:
                                      const Color(0xFFE91E63).withOpacity(0.3),
                                  blurRadius: 50,
                                  spreadRadius: 20,
                                ),
                              ]
                            : [],
                      ),
                      child: CustomPaint(
                        size: const Size(220, 220),
                        painter: CircularVisualizerPainter(
                          color1: const Color(0xFFE91E63),
                          color2: const Color(0xFF9C27B0),
                          animationValue: _animationController.value,
                          isPlaying: _isPlaying,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
                // Subtitle with animation
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1000),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: const Text(
                        'Your emotional companion...',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          letterSpacing: 0.5,
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                // Bottom navigation with enhanced styling
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(Icons.favorite_border, 'Faith', 0),
                      _buildNavItem(Icons.mic, 'Voice', 1),
                      _buildNavItem(Icons.bar_chart, 'Insights', 2),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Enhanced slider with gradient track
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${(_sliderValue * 100).toInt()}%',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const Text(
                            'Volume',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 10),
                          overlayShape:
                              const RoundSliderOverlayShape(overlayRadius: 20),
                          activeTrackColor: const Color(0xFFE91E63),
                          inactiveTrackColor: Colors.white30,
                          thumbColor: Colors.white,
                          overlayColor:
                              const Color(0xFFE91E63).withOpacity(0.2),
                        ),
                        child: Slider(
                          value: _sliderValue,
                          onChanged: (value) =>
                              setState(() => _sliderValue = value),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Media controls with animations
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildControlButton(Icons.queue_music, () {}),
                      _buildControlButton(Icons.skip_previous, () {}),
                      // Animated play/pause button
                      ScaleTransition(
                        scale: _isPlaying
                            ? _pulseAnimation
                            : const AlwaysStoppedAnimation(1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE91E63).withOpacity(0.4),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              color: Colors.white,
                              size: 32,
                            ),
                            onPressed: _togglePlayPause,
                          ),
                        ),
                      ),
                      _buildControlButton(Icons.skip_next, () {}),
                      _buildControlButton(Icons.repeat, () {}),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () {
        // Add navigation logic here
        if (index == 0) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FaithScreen()),
          );
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RecordScreen()),
          );
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PlaylistScreen()),
          );
        }
        setState(() => _selectedNavIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? const Color(0xFFE91E63).withOpacity(0.2)
                    : Colors.transparent,
                border: Border.all(
                  color: isActive ? const Color(0xFFE91E63) : Colors.white30,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                color: isActive ? const Color(0xFFE91E63) : Colors.white70,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white60,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.1),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white70),
        onPressed: onPressed,
      ),
    );
  }
}

class CircularVisualizerPainter extends CustomPainter {
  final Color color1;
  final Color color2;
  final double animationValue;
  final bool isPlaying;

  CircularVisualizerPainter({
    required this.color1,
    required this.color2,
    required this.animationValue,
    required this.isPlaying,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw center circle
    final centerPaint = Paint()
      ..color = const Color(0xFF1A1B3E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.7, centerPaint);

    // Draw waveform bars
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const barCount = 80;
    for (int i = 0; i < barCount; i++) {
      final angle = (i / barCount) * 2 * math.pi;

      // Animate the height when playing
      double height;
      if (isPlaying) {
        final wave = math.sin(
            (i / barCount) * 2 * math.pi * 4 + animationValue * 2 * math.pi);
        final pulse = math.sin(animationValue * 2 * math.pi) * 0.3 + 0.7;
        height = 15 + (wave * 15 * pulse);
      } else {
        height = 8 + math.Random(i).nextDouble() * 12;
      }

      // Color gradient
      final colorPosition = i / barCount;
      paint.color = Color.lerp(color1, color2, colorPosition)!.withOpacity(0.8);

      final startX = center.dx + (radius - height - 5) * math.cos(angle);
      final startY = center.dy + (radius - height - 5) * math.sin(angle);
      final endX = center.dx + (radius - 5) * math.cos(angle);
      final endY = center.dy + (radius - 5) * math.sin(angle);

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }

    // Draw microphone icon in center when not playing
    if (!isPlaying) {
      final iconPaint = Paint()
        ..color = Colors.white54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Simple mic icon representation
      canvas.drawCircle(center, 15, iconPaint);
      canvas.drawLine(
        Offset(center.dx, center.dy + 15),
        Offset(center.dx, center.dy + 30),
        iconPaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
            center: Offset(center.dx, center.dy + 30), width: 20, height: 10),
        0,
        math.pi,
        false,
        iconPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CircularVisualizerPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.isPlaying != isPlaying;
  }
}
