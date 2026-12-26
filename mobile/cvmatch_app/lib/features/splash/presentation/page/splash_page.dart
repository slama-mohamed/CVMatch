import 'dart:async';

import 'package:cvmatch_app/core/constants/asset_constant.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// First page of the app: shows the logo, then opens the login page
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const _duration = Duration(seconds: 3);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_duration, () => context.goNamed(RouteName.loginPageName));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // The logo appears softly while growing to its normal size
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOut,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.85 + 0.15 * value, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AssetConstant.logo, width: 130, height: 130),
              const SizedBox(height: 22),
              const Text(
                'CVMatch',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Find the jobs that fit your CV',
                style: TextStyle(fontSize: 14, color: AppColors.mutedText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
