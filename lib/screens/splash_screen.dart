import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  late AnimationController _morphController;
  late AnimationController _pulseController;
  late AnimationController _waveController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<Color?> _colorAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;
  late Animation<double> _morphAnimation;

  final List<Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    _particleController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();

    _morphController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeInOut),
      ),
    );

    _colorAnimation = ColorTween(
      begin: const Color(0xFF667eea),
      end: const Color(0xFF764ba2),
    ).animate(_particleController);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * pi,
    ).animate(CurvedAnimation(parent: _waveController, curve: Curves.linear));

    _morphAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _morphController, curve: Curves.easeInOut),
    );

    _initializeParticles();
    _mainController.forward();
    _navigateToNextScreen();
  }

  void _initializeParticles() {
    for (int i = 0; i < 50; i++) {
      _particles.add(Particle(_random));
    }
  }

  void _navigateToNextScreen() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    _morphController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0a0e27),
              Color(0xFF1a1a3e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated starfield background
            _buildStarfield(),

            // Morphing geometric shapes
            _buildMorphingShapes(),

            // Particle system
            _buildParticleSystem(),

            // Wave effects
            _buildWaveEffects(),

            // Central glowing core
            _buildGlowingCore(),

            // Main content
            _buildMainContent(),

            // Floating gaming elements
            _buildFloatingElements(),

            // Light rays
            _buildLightRays(),
          ],
        ),
      ),
    );
  }

  Widget _buildStarfield() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: StarfieldPainter(_particleController.value),
        );
      },
    );
  }

  Widget _buildMorphingShapes() {
    return AnimatedBuilder(
      animation: _morphAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Morphing circles
            Positioned(
              left: MediaQuery.of(context).size.width * 0.1,
              top: MediaQuery.of(context).size.height * 0.2,
              child: Transform.rotate(
                angle: _morphAnimation.value * 2 * pi,
                child: CustomPaint(
                  size: const Size(100, 100),
                  painter: MorphingShapePainter(
                    _morphAnimation.value,
                    const Color(0xFF667eea).withOpacity(0.3),
                  ),
                ),
              ),
            ),
            Positioned(
              right: MediaQuery.of(context).size.width * 0.1,
              bottom: MediaQuery.of(context).size.height * 0.2,
              child: Transform.rotate(
                angle: -_morphAnimation.value * 2 * pi,
                child: CustomPaint(
                  size: const Size(120, 120),
                  painter: MorphingShapePainter(
                    _morphAnimation.value,
                    const Color(0xFF764ba2).withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildParticleSystem() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: ParticlePainter(_particles, _particleController.value),
        );
      },
    );
  }

  Widget _buildWaveEffects() {
    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: WavePainter(
                    _waveAnimation.value,
                    const Color(0xFF667eea).withOpacity(0.1),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: WavePainter(
                    _waveAnimation.value + pi,
                    const Color(0xFF764ba2).withOpacity(0.1),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGlowingCore() {
    return Center(
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Container(
            width: 400 * _pulseAnimation.value,
            height: 400 * _pulseAnimation.value,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF667eea).withOpacity(0.4),
                  const Color(0xFF764ba2).withOpacity(0.2),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainContent() {
    return Center(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 3D rotating logo
              AnimatedBuilder(
                animation: _rotationAnimation,
                builder: (context, child) {
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(_rotationAnimation.value * 2 * pi)
                      ..rotateX(_rotationAnimation.value * pi),
                    alignment: Alignment.center,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _colorAnimation.value ?? const Color(0xFF667eea),
                            const Color(0xFF764ba2),
                            const Color(0xFFf093fb),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (_colorAnimation.value ??
                                        const Color(0xFF667eea))
                                    .withOpacity(0.6),
                            blurRadius: 40,
                            spreadRadius: 15,
                          ),
                          BoxShadow(
                            color: const Color(0xFFf093fb).withOpacity(0.3),
                            blurRadius: 60,
                            spreadRadius: 25,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.sports_esports,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 50),

              // Animated title with glow effect
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        const Color(0xFF667eea),
                        const Color(0xFF764ba2),
                        const Color(0xFFf093fb),
                        const Color(0xFFfecfef),
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ).createShader(bounds),
                    child: const Text(
                      'Gamers Arena',
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 4,
                        shadows: [
                          Shadow(
                            color: Color(0xFF667eea),
                            blurRadius: 30,
                            offset: Offset(0, 0),
                          ),
                          Shadow(
                            color: Color(0xFF764ba2),
                            blurRadius: 20,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Animated subtitle
              AnimatedBuilder(
                animation: _mainController,
                builder: (context, child) {
                  final opacity = ((_fadeAnimation.value - 0.6) / 0.4).clamp(
                    0.0,
                    1.0,
                  );
                  return Opacity(
                    opacity: opacity,
                    child: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.8),
                          Colors.white.withOpacity(0.4),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        '⚡ Enter the Ultimate Gaming Dimension ⚡',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 80),

              // Advanced loading animation
              _buildAdvancedLoader(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdvancedLoader() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring
              Transform.rotate(
                angle: _particleController.value * 2 * pi,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: (_colorAnimation.value ?? const Color(0xFF667eea))
                          .withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                ),
              ),
              // Middle ring
              Transform.rotate(
                angle: -_particleController.value * 3 * pi,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF764ba2).withOpacity(0.5),
                      width: 3,
                    ),
                  ),
                ),
              ),
              // Inner core
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _colorAnimation.value ?? const Color(0xFF667eea),
                      const Color(0xFF764ba2),
                    ],
                  ),
                ),
              ),
              // Orbiting particles
              ...List.generate(6, (index) {
                final angle =
                    (index * 60 + _particleController.value * 360) * pi / 180;
                final radius = 35;
                return Positioned(
                  left: 40 + radius * cos(angle),
                  top: 40 + radius * sin(angle),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _colorAnimation.value ?? const Color(0xFF667eea),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (_colorAnimation.value ?? const Color(0xFF667eea))
                                  .withOpacity(0.8),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingElements() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return Stack(
          children: List.generate(12, (index) {
            final progress = ((_particleController.value + index * 0.1) % 1.0);
            final x = sin(progress * 2 * pi + index) * 200;
            final y = cos(progress * 2 * pi + index) * 150;

            return Positioned(
              left: MediaQuery.of(context).size.width / 2 + x,
              top: MediaQuery.of(context).size.height / 2 + y,
              child: Transform.rotate(
                angle: progress * 2 * pi,
                child: Opacity(
                  opacity: 0.6 * (1 - progress * 0.5),
                  child: Text(
                    _getGamingEmoji(index),
                    style: TextStyle(
                      fontSize: 16 + progress * 12,
                      shadows: [
                        Shadow(
                          color:
                              (_colorAnimation.value ?? const Color(0xFF667eea))
                                  .withOpacity(0.8),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildLightRays() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: LightRayPainter(_particleController.value),
        );
      },
    );
  }

  String _getGamingEmoji(int index) {
    final emojis = [
      '🎮',
      '🕹️',
      '🎯',
      '🏆',
      '⭐',
      '🔥',
      '⚡',
      '💎',
      '🎪',
      '🎨',
      '🎭',
      '🌟',
      '💫',
      '✨',
      '🎖️',
      '🥇',
    ];
    return emojis[index % emojis.length];
  }
}

class Particle {
  late double x;
  late double y;
  late double vx;
  late double vy;
  late double size;
  late Color color;
  late double opacity;

  Particle(Random random) {
    x = random.nextDouble() * 400 - 200;
    y = random.nextDouble() * 400 - 200;
    vx = random.nextDouble() * 2 - 1;
    vy = random.nextDouble() * 2 - 1;
    size = random.nextDouble() * 3 + 1;
    color = [
      const Color(0xFF667eea),
      const Color(0xFF764ba2),
      const Color(0xFFf093fb),
    ][random.nextInt(3)];
    opacity = random.nextDouble() * 0.5 + 0.3;
  }

  void update(double progress) {
    x += vx;
    y += vy;

    if (x.abs() > 200) vx *= -1;
    if (y.abs() > 200) vy *= -1;
  }
}

class StarfieldPainter extends CustomPainter {
  final double progress;

  StarfieldPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 1;

    final random = Random(42);

    for (int i = 0; i < 100; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final brightness = (sin(progress * 2 * pi + i) + 1) / 2;

      paint.color = Colors.white.withOpacity(brightness * 0.8);
      canvas.drawCircle(Offset(x, y), random.nextDouble() * 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MorphingShapePainter extends CustomPainter {
  final double progress;
  final Color color;

  MorphingShapePainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2;

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 + progress * 360) * pi / 180;
      final nextAngle = ((i + 1) * 60 + progress * 360) * pi / 180;
      final midAngle = (angle + nextAngle) / 2;

      final x1 = centerX + radius * cos(angle);
      final y1 = centerY + radius * sin(angle);
      final x2 = centerX + radius * cos(nextAngle);
      final y2 = centerY + radius * sin(nextAngle);
      final mx = centerX + radius * 0.7 * cos(midAngle);
      final my = centerY + radius * 0.7 * sin(midAngle);

      if (i == 0) {
        path.moveTo(x1, y1);
      }
      path.quadraticBezierTo(mx, my, x2, y2);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    for (final particle in particles) {
      final updatedParticle = Particle(Random(42));
      updatedParticle.x = particle.x;
      updatedParticle.y = particle.y;
      updatedParticle.vx = particle.vx;
      updatedParticle.vy = particle.vy;
      updatedParticle.size = particle.size;
      updatedParticle.color = particle.color;
      updatedParticle.opacity = particle.opacity;

      updatedParticle.update(progress);

      final paint = Paint()
        ..color = updatedParticle.color.withOpacity(updatedParticle.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        center + Offset(updatedParticle.x, updatedParticle.y),
        updatedParticle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class WavePainter extends CustomPainter {
  final double progress;
  final Color color;

  WavePainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final amplitude = 50;
    final frequency = 0.01;

    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      final y =
          size.height / 2 +
          amplitude *
              sin(frequency * x + progress) *
              cos(frequency * x * 0.5 + progress * 0.7);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class LightRayPainter extends CustomPainter {
  final double progress;

  LightRayPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45 + progress * 30) * pi / 180;
      final gradient = LinearGradient(
        begin: Alignment.center,
        end: Alignment.center,
        colors: [const Color(0xFF667eea).withOpacity(0.3), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: size.width / 2));

      final paint = Paint()
        ..shader = gradient
        ..style = PaintingStyle.fill;

      final path = Path();
      path.moveTo(center.dx, center.dy);

      final rayLength = size.width / 2;
      final rayWidth = 20 + 10 * sin(progress * 2 * pi + i);

      final dx = rayLength * cos(angle);
      final dy = rayLength * sin(angle);

      path.lineTo(
        center.dx + dx - rayWidth * sin(angle),
        center.dy + dy + rayWidth * cos(angle),
      );
      path.lineTo(
        center.dx + dx + rayWidth * sin(angle),
        center.dy + dy - rayWidth * cos(angle),
      );
      path.close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
