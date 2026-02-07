import 'package:boozin/app/data/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:boozin/app/data/constants/image_constants.dart';
import 'package:boozin/app/data/theme/app_text_styles.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => controller.fetchHealthData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          // padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 60),
                Container(
                  padding: EdgeInsets.only(left: 10),
                  child: Text('Hi, !', style: context.headline),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(
                    'Here is your health summary for today',
                    style: context.subheadline,
                  ),
                ),
                const SizedBox(height: 32),

                // Stats Cards
                _buildHealthCard(
                  context: context,
                  title: 'Steps',
                  value: controller.steps,
                  unit: '',
                  imagePath: ImageConstants.footStep,
                  goal: controller.stepGoal.value.toDouble(),
                  color: Colors.black,
                ),
                const SizedBox(height: 16),
                _buildHealthCard(
                  context: context,
                  title: 'Calories',
                  value: controller.calories,
                  unit: 'kcal',
                  imagePath: ImageConstants.calories,
                  goal: controller.calorieGoal.value,
                  color: Colors.black,
                ),

                const SizedBox(height: 32),

                // Health Connection Status
                Container(
                  padding: EdgeInsets.all(20),
                  // padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color:
                        isDarkMode
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.watch, color: Colors.blue),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Google Fit Connected',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Data synced from your watch',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.textTheme.bodySmall?.color
                                      ?.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Decorative element
                Center(
                  child: Opacity(
                    opacity: 0.3,
                    child: Image.asset(ImageConstants.fitness, width: 200),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHealthCard({
    required BuildContext context,
    required String title,
    required Rx value,
    required String unit,
    required String imagePath,
    required double goal,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Obx(() {
      final double currentVal = (value.value as num).toDouble();
      final progress = (currentVal / goal).clamp(0.0, 1.0);
      final formatter = NumberFormat("#,###");

      String displayValue;
      if (value is RxDouble) {
        displayValue = value.value.toStringAsFixed(1);
      } else {
        displayValue = formatter.format(value.value);
      }

      return Container(
        height: 122,

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color:
              isDarkMode
                  ? Colors.white.withOpacity(0.08)
                  : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(24),
          border:
              isDarkMode
                  ? Border.all(color: Colors.white.withOpacity(0.1))
                  : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: context.cardTitle,
                      children: [
                        TextSpan(
                          text: '$title: ',
                          style: context.cardTitle.copyWith(fontSize: 16),
                        ),
                        TextSpan(
                          text:
                              '$displayValue${unit.isNotEmpty ? ' $unit' : ''}',
                          style: context.cardValue.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Progress Bar
                  Stack(
                    children: [
                      Container(
                        height: 16,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.white10 : Colors.black12,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return Container(
                            height: 16,
                            width: constraints.maxWidth * progress,
                            decoration: BoxDecoration(
                              color:
                                  isDarkMode
                                      ? context.darkTextColor
                                      : Colors.black,
                              borderRadius: BorderRadius.circular(13),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '0',
                        style: context.progressLabel.copyWith(fontSize: 10),
                      ),
                      Text(
                        'Goal: ${formatter.format(goal.toInt())}',
                        style: context.progressLabel.copyWith(
                          fontSize: 10,
                          color: isDarkMode ? Colors.white : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Image.asset(
              imagePath,
              width: 52,
              height: 52,
              fit: BoxFit.contain,
              color: isDarkMode ? context.darkTextColor : Colors.black,
            ),
          ],
        ),
      );
    });
  }
}
