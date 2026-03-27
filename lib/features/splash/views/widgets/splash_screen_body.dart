import 'package:dive_connect/core/app_route/initial_route.dart';
import 'package:dive_connect/core/utilies/assets/images/app_images.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/features/splash/views/widgets/next_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SpalshScreenBody extends StatefulWidget {
  const SpalshScreenBody({super.key});

  @override
  State<SpalshScreenBody> createState() => _SpalshScreenBodyState();
}

class _SpalshScreenBodyState extends State<SpalshScreenBody> {
  static const _minSplashDuration = Duration(milliseconds: 800);
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _prepareAndNavigate(respectMinSplash: true));
  }

  Future<void> _prepareAndNavigate({required bool respectMinSplash}) async {
    if (_navigated) return;
    final start = DateTime.now();
    final route = await resolveLaunchRoute();

    if (respectMinSplash) {
      final elapsed = DateTime.now().difference(start);
      if (elapsed < _minSplashDuration) {
        await Future<void>.delayed(_minSplashDuration - elapsed);
      }
    }

    if (!mounted || _navigated) return;
    _navigated = true;
    if (!mounted) return;
    context.pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.screenWidth,
      height: context.screenHeight,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.splashImage),
          fit: BoxFit.fill,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.screenWidth * 0.05,
            vertical: context.screenHeight * 0.02,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(AppImages.titleWithLogoImage).animate().slideY(
                  begin: -1, end: 0, curve: Curves.easeOut, duration: 800.ms),
              NextButton(
                onPressed: () =>
                    _prepareAndNavigate(respectMinSplash: false),
              ).animate().slideY(
                  begin: 1, end: 0, curve: Curves.easeOut, duration: 800.ms),
            ],
          ),
        ),
      ),
    );
  }
}
