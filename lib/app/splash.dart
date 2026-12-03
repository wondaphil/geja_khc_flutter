
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final AnimationController _fadeOutCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scale;
  late final Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    // Logo fade/scale animation
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Page fade-out controller
    _fadeOutCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeIn = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeInOut,
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.2, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 30,
      ),
    ]).animate(_ctrl);

    _fadeOut = CurvedAnimation(
      parent: _fadeOutCtrl,
      curve: Curves.easeOut,
    );

    _playSequence();
  }

  // Check whether the stored JWT exists and has not expired.
  Future<bool> _hasValidToken() async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: 'jwt_token');

    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      final parts = token.split('.');

      if (parts.length != 3) {
        throw const FormatException('Invalid JWT');
      }

      final payload = jsonDecode(
        utf8.decode(
          base64Url.decode(
            base64Url.normalize(parts[1]),
          ),
        ),
      );

      final exp = payload['exp'];

      if (exp is! int) {
        throw const FormatException('Missing JWT expiration');
      }

      // JWT expiration is in seconds since Unix epoch.
      final expiration = DateTime.fromMillisecondsSinceEpoch(
        exp * 1000,
        isUtc: true,
      );

      // Allow a 30-second margin before expiration.
      if (DateTime.now().toUtc().isBefore(expiration)) {
				return true;
			}
    } catch (_) {
      // Invalid or unreadable JWT.
    }

    // Remove expired or invalid session.
    await storage.delete(key: 'jwt_token');
    await storage.delete(key: 'username');

    return false;
  }

  Future<void> _playSequence() async {
    await _ctrl.forward();

    await Future.delayed(
      const Duration(milliseconds: 700),
    );

    // Check actual JWT expiration.
    final loggedIn = await _hasValidToken();

    // Preserve existing fade-out animation.
    await _fadeOutCtrl.forward();

    if (!mounted) return;

    if (loggedIn) {
      context.go('/');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _fadeOutCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeOutCtrl,
      builder: (context, _) {
        return Container(
          color: Colors.white.withOpacity(_fadeOut.value),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                return Center(
                  child: Transform.scale(
                    scale: _scale.value,
                    child: Opacity(
                      opacity: _fadeIn.value,
                      child: const Image(
                        image: AssetImage(
                          'assets/images/logo_splash.png',
                        ),
                        width: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
