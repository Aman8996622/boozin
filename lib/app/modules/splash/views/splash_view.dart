import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:boozin/app/data/constants/image_constants.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GetBuilder<SplashController>(
          builder: (controller) {
            final isDarkMode = Theme.of(context).brightness == Brightness.dark;

            return AnimatedOpacity(
              duration: const Duration(milliseconds: 1500),
              opacity: controller.opacity,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 1500),
                scale: controller.scale,
                curve: Curves.easeOutBack,
                child: Image.asset(
                  isDarkMode == false
                      ? ImageConstants.lightThemeAppLogo
                      : ImageConstants.logo,
                  width: 250,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
