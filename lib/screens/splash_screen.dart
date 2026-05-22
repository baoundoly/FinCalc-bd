import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import 'shell_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ShellScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ));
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
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.g1),
        child: Center(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _controller, curve: Curves.easeIn),
            child: ScaleTransition(
              scale: Tween(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack)),
              child: Column(mainAxisSize: MainAxisSize.min, children: const [
                Icon(Icons.show_chart_rounded, color: Colors.white, size: 64),
                SizedBox(height: 14),
                Text('FinCalc BD', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('Smart Financial Tools for Bangladesh', style: TextStyle(color: Colors.white70)),
                SizedBox(height: 24),
                SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
