import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _pillsController;
  late AnimationController _textController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _pillsController = AnimationController(
        vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
    _textController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    _logoScale = Tween(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.elasticOut));
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.easeIn));
    _textOpacity = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _textController, curve: Curves.easeIn));
    _textSlide = Tween(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _textController, curve: Curves.easeOutCubic));

    _logoController.forward().then((_) => _textController.forward());

    // Navigate after 3 seconds
    Future.delayed(const Duration(milliseconds: 3000), () {
      if (mounted) context.go(AppRoutes.login);
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pillsController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // Floating pills background
          ..._buildFloatingPills(),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (_, __) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: const PillPingLogo(size: 96),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tagline
                AnimatedBuilder(
                  animation: _textController,
                  builder: (_, __) => Opacity(
                    opacity: _textOpacity.value,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Text(
                        'Right Medicine, Right Time',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Continue button
          Positioned(
            bottom: 48,
            left: 32,
            right: 32,
            child: AnimatedBuilder(
              animation: _textController,
              builder: (_, __) => Opacity(
                opacity: _textOpacity.value,
                child: ElevatedButton(
                  onPressed: () => context.go(AppRoutes.login),
                  child: const Text('Continue'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingPills() {
    final rng = Random(42);
    return List.generate(12, (i) {
      final x = rng.nextDouble();
      final y = rng.nextDouble();
      final size = 20.0 + rng.nextDouble() * 28;
      final delay = rng.nextDouble() * 2 * pi;
      final speed = 0.3 + rng.nextDouble() * 0.4;

      return AnimatedBuilder(
        animation: _pillsController,
        builder: (context, _) {
          final screenW = MediaQuery.of(context).size.width;
          final screenH = MediaQuery.of(context).size.height;
          final offsetY = sin((_pillsController.value * 2 * pi * speed) + delay) * 12;
          return Positioned(
            left: screenW * x,
            top: screenH * y + offsetY,
            child: Transform.rotate(
              angle: _pillsController.value * 2 * pi * speed * 0.5,
              child: Icon(
                i.isEven ? Icons.medication_outlined : Icons.local_pharmacy_outlined,
                size: size,
                color: AppColors.primary.withOpacity(0.12 + rng.nextDouble() * 0.1),
              ),
            ),
          );
        },
      );
    });
  }
}
