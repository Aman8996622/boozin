import 'package:get/get.dart';
import 'package:boozin/app/routes/app_pages.dart';

class SplashController extends GetxController {
  double opacity = 0.0;
  double scale = 0.5;

  @override
  void onInit() {
    super.onInit();
    startAnimation();
  }

  void startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    opacity = 1.0;
    scale = 1.0;
    update();

    await Future.delayed(const Duration(seconds: 3));
    Get.offAllNamed(Routes.HOME);
  }
}
