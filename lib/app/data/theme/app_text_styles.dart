import 'package:flutter/material.dart';

class AppTextStyles {
  static TextStyle headline(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!.copyWith(
        fontWeight: FontWeight.bold,
        color:
            Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
      );

  static TextStyle subheadline(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
      );

  static TextStyle cardTitle(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!.copyWith(
        color:
            Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
        fontWeight: FontWeight.w400,
        fontSize: 24,
      );

  static TextStyle cardValue(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!.copyWith(
        color:
            Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
        fontWeight: FontWeight.bold,
        fontSize: 24,
      );

  static TextStyle progressLabel(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontWeight: FontWeight.bold,
        color:
            Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black87,
      );
}

extension AppTextStylesExtension on BuildContext {
  TextStyle get headline => AppTextStyles.headline(this);
  TextStyle get subheadline => AppTextStyles.subheadline(this);
  TextStyle get cardTitle => AppTextStyles.cardTitle(this);
  TextStyle get cardValue => AppTextStyles.cardValue(this);
  TextStyle get progressLabel => AppTextStyles.progressLabel(this);
}
