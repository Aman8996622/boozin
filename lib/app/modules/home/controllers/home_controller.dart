import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health/health.dart';
import 'package:boozin/app/data/constants/image_constants.dart';

class HomeController extends GetxController {
  final steps = 0.obs;
  final calories = 0.0.obs;
  final stepGoal = 15000.obs;
  final calorieGoal = 2000.0.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkPermissionsAndFetch();
  }

  Future<void> checkPermissionsAndFetch() async {
    Health health = Health();
    var types = [HealthDataType.STEPS, HealthDataType.ACTIVE_ENERGY_BURNED];

    bool? hasPermissions = await health.hasPermissions(types);

    if (hasPermissions == true) {
      fetchHealthData();
    } else {
      Future.delayed(const Duration(milliseconds: 500), () {
        showPermissionDialog();
      });
    }
  }

  void showPermissionDialog() {
    Get.dialog(const HealthPermissionDialog(), barrierDismissible: false);
  }

  Future<void> fetchHealthData() async {
    isLoading.value = true;
    try {
      Health health = Health();
      var types = [HealthDataType.STEPS, HealthDataType.ACTIVE_ENERGY_BURNED];

      // 1. On Android, check if Health Connect is installed
      if (GetPlatform.isAndroid) {
        var status = await health.getHealthConnectSdkStatus();
        if (status != HealthConnectSdkStatus.sdkAvailable) {
          Get.snackbar(
            'Health Connect Required',
            'Please install or update Health Connect from the Play Store to sync your data.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.withOpacity(0.8),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            mainButton: TextButton(
              onPressed: () async {
                await health.installHealthConnect();
              },
              child: const Text(
                'Install',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
          isLoading.value = false;
          return;
        }
      }

      // 2. Request Health Authorization
      var permissions = types.map((e) => HealthDataAccess.READ).toList();

      bool requested = false;
      try {
        requested = await health.requestAuthorization(
          types,
          permissions: permissions,
        );
      } catch (e) {
        print("Authorization error: $e");
      }

      // Re-verify permission status. Sometimes requested is false if user didn't grant ALL,
      // but the app can still work with the partial data.
      bool? hasPermissions = await health.hasPermissions(
        types,
        permissions: permissions,
      );

      if (requested || hasPermissions == true) {
        // Fetch data for today
        DateTime now = DateTime.now();
        DateTime midnight = DateTime(now.year, now.month, now.day);

        List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
          startTime: midnight,
          endTime: now,
          types: types,
        );

        // Sum up the data
        int totalSteps = 0;
        double totalCalories = 0.0;

        for (var p in healthData) {
          if (p.type == HealthDataType.STEPS) {
            totalSteps += (p.value as NumericHealthValue).numericValue.toInt();
          } else if (p.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
            totalCalories +=
                (p.value as NumericHealthValue).numericValue.toDouble();
          }
        }

        steps.value = totalSteps;
        calories.value = totalCalories;
      } else {
        Get.snackbar(
          'Permission Denied',
          'Please grant all health permissions in settings to see your activity summary.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withOpacity(0.8),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      print('Error fetching health data: $e');
      Get.snackbar('Error', 'Failed to fetch health data. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}

class HealthPermissionDialog extends StatelessWidget {
  const HealthPermissionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  ImageConstants.fitness,
                  height: 80,
                  width: 80,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Connect Health Data',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'To track your daily steps and calories accurately, we need access to your health data.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Not Now',
                        style: TextStyle(
                          color: theme.textTheme.bodySmall?.color?.withOpacity(
                            0.5,
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.find<HomeController>().fetchHealthData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Connect',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
