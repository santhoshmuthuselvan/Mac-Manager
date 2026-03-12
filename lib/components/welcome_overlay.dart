import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/audio_service.dart';
import '../theme/colors.dart';

class WelcomeOverlay extends StatefulWidget {
  const WelcomeOverlay({super.key});

  @override
  State<WelcomeOverlay> createState() => _WelcomeOverlayState();
}

class _WelcomeOverlayState extends State<WelcomeOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _hoverController;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: 10.seconds,
    )..repeat(reverse: true);
    
    // Play entry sound
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AudioService().playBuildingComplete();
    });

    // Auto-dismiss after 6 seconds
    Future.delayed(6.seconds, () {
      if (mounted) {
        final state = context.read<AppState>();
        if (!state.hasSeenWelcome) {
          AudioService().playInitialize();
          state.dismissWelcome();
        }
      }
    });
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Dynamic Procedural 3D Environment
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _hoverController,
              builder: (context, child) {
                return Stack(
                  children: [
                    Container(color: const Color(0xFF0A0A12)), // Deep space/lab floor
                    
                    // Grid Floor with Perspective
                    Center(
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(-math.pi / 2.5)
                          ..multiply(Matrix4.translationValues(0.0, 200.0, 0.0)),
                        alignment: Alignment.center,
                        child: _build3DGrid(),
                      ),
                    ),
                    
                    // Floating Procedural Buildings (COC Style)
                    ...List.generate(5, (index) {
                      final random = math.Random(index);
                      final x = (random.nextDouble() - 0.5) * 800;
                      final y = (random.nextDouble() - 0.5) * 600;
                      final delay = index * 200;
                      
                      return Positioned(
                        left: MediaQuery.of(context).size.width / 2 + x,
                        top: MediaQuery.of(context).size.height / 2 + y,
                        child: _Building3D(
                          height: 100.0 + random.nextDouble() * 200,
                          width: 40.0 + random.nextDouble() * 40,
                          color: AppColors.primary.withAlpha(50 + random.nextInt(100)),
                          delay: delay.ms,
                        ).animate().fadeIn(delay: delay.ms).scale(begin: const Offset(0, 0), curve: Curves.elasticOut, duration: 1.seconds),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
          
          // Glassmorphic Center Content
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withAlpha(180),
                    ],
                    radius: 1.5,
                  ),
                ),
              ),
            ),
          ),
          
          // HUD Elements
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 3D Animated Logo Core
                _AnimatedLogoCore().animate()
                  .fadeIn(duration: 800.ms)
                  .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut, duration: 1200.ms),
                
                const SizedBox(height: 48),
                
                _buildWelcomeHeader(),
                
                const SizedBox(height: 64),
                
                // Start Button with "COC" Pulse
                _buildInitializeButton(context),
              ],
            ),
          ),
          
          _buildSystemHUD(),
        ],
      ),
    );
  }

  Widget _build3DGrid() {
    return Container(
      width: 2000,
      height: 2000,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary.withAlpha(30), width: 1),
      ),
      child: CustomPaint(
        painter: _GridPainter(color: AppColors.primary.withAlpha(20)),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      children: [
        Text(
          'WELCOME TO MAC MANAGER',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -2,
            height: 1,
            shadows: [
              Shadow(color: AppColors.primary.withAlpha(150), blurRadius: 20),
            ],
          ),
        ).animate()
          .fadeIn(delay: 400.ms, duration: 800.ms)
          .slideY(begin: 0.2, curve: Curves.easeOutBack),
        
        const SizedBox(height: 16),
        
        Text(
          'Your base is ready for optimization.',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.white.withAlpha(180),
          ),
        ).animate()
          .fadeIn(delay: 800.ms, duration: 800.ms),
      ],
    );
  }

  Widget _buildInitializeButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        AudioService().playInitialize();
        context.read<AppState>().dismissWelcome();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 20,
        shadowColor: AppColors.primary.withAlpha(150),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'INITIALIZE BASE',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.bolt_rounded),
        ],
      ),
    ).animate()
      .fadeIn(delay: 1200.ms)
      .scale(delay: 1200.ms, curve: Curves.elasticOut)
      .then()
      .animate(onPlay: (controller) => controller.repeat(reverse: true))
      .scale(begin: const Offset(1.0, 1.0), end: const Offset(1.05, 1.05), duration: 1.seconds);
  }

  Widget _buildSystemHUD() {
    return Positioned(
      bottom: 48,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _HUDStat('CPU', 'STABLE', Icons.memory_rounded),
          const SizedBox(width: 48),
          _HUDStat('SYNC', 'READY', Icons.sync_rounded),
          const SizedBox(width: 48),
          _HUDStat('SECURITY', 'MAX', Icons.verified_user_rounded),
        ],
      ).animate().fadeIn(delay: 1500.ms).slideY(begin: 0.5),
    );
  }
}

class _AnimatedLogoCore extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withAlpha(40), width: 2),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing energy rings
          ...List.generate(3, (i) => Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withAlpha(100 - (i * 30)), width: 1),
            ),
          ).animate(onPlay: (c) => c.repeat())
            .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.5, 1.5), duration: (2 + i).seconds, curve: Curves.easeOut)
            .fadeIn(duration: 500.ms)
            .fadeOut(delay: (1.5 + i).seconds, duration: 500.ms)
          ),
          const Icon(Icons.apple_rounded, size: 80, color: Colors.white),
        ],
      ),
    );
  }
}

class _Building3D extends StatelessWidget {
  final double height;
  final double width;
  final Color color;
  final Duration delay;

  const _Building3D({
    required this.height,
    required this.width,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.002)
        ..rotateX(-0.5)
        ..rotateY(0.5),
      alignment: Alignment.bottomCenter,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Front Face
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.white.withAlpha(40)),
            ),
          ),
          // Top Face (Lid)
          Transform(
            transform: Matrix4.identity()
              ..multiply(Matrix4.translationValues(0.0, -height, 0.0))
              ..rotateX(math.pi / 2),
            alignment: Alignment.topCenter,
            child: Container(
              width: width,
              height: width,
              color: Colors.white.withAlpha(60),
            ),
          ),
          // Side Face
          Transform(
            transform: Matrix4.identity()
              ..multiply(Matrix4.translationValues(width / 2, 0.0, -width / 2))
              ..rotateY(math.pi / 2),
            alignment: Alignment.centerLeft,
            child: Container(
              width: width,
              height: height,
              color: color.withAlpha(120),
            ),
          ),
          
          // Data streams (Animations)
          ...List.generate(3, (i) => Positioned(
            bottom: 0,
            child: Container(
              width: width,
              height: 2,
              color: AppColors.primary,
            ).animate(onPlay: (c) => c.repeat())
              .slideY(begin: 0, end: -height / 2, duration: (1 + i).seconds)
              .fadeOut(),
          )),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 1;
    const spacing = 50.0;
    
    for (double i = 0; i <= size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i <= size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HUDStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _HUDStat(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }
}
