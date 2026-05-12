import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _textController;
  late final AnimationController _progressController;

  late final Animation<double> _fadeAnimation;
  late final Animation<double> _progressAnimation;

  String displayedText = '';
  final String fullText = "CraftPro";

  @override
  void initState() {
    super.initState();

    // TEXT FADE ANIMATION
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _textController,
      curve: Curves.easeIn,
    );

    // PROGRESS BAR ANIMATION (5 seconds)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..forward();

    _progressAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // TYPEWRITER EFFECT
    _startTyping();

    // Navigate after exactly 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) context.go('/role');
    });
  }

  void _startTyping() async {
    for (int i = 0; i < fullText.length; i++) {
      await Future.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
      setState(() {
        displayedText += fullText[i];
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Brand Name
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                displayedText,
                style: GoogleFonts.dmSans(
                  color: AppColors.pink,
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Tagline
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                "PREMIUM SERVICE MARKETPLACE",
                style: GoogleFonts.dmSans(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  letterSpacing: 3,
                ),
              ),
            ),

            const SizedBox(height: 50),

            // Thin Progress Line
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80),
              child: AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return LinearProgressIndicator(
                    value: _progressAnimation.value,
                    backgroundColor: Colors.white10,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.pink),
                    minHeight: 3,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}