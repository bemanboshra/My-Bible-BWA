import 'dart:async';
import 'package:flutter/material.dart';

import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  final Future<void>? initFuture;

  const SplashScreen({super.key, this.initFuture});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _startTimerAndNavigate();
  }

  void _startTimerAndNavigate() async {
    final minDelayFuture = Future.delayed(const Duration(milliseconds: 1000));
    if (widget.initFuture != null) {
      try {
        await Future.wait([minDelayFuture, widget.initFuture!]);
      } catch (_) {
        await minDelayFuture;
      }
    } else {
      await minDelayFuture;
    }

    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, _, __) => const HomeScreen(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      const AssetImage('assets/images/coptic_bg.jpg'),
      context,
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/app_icon_original.png',
          width: 175,
          height: 175,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
