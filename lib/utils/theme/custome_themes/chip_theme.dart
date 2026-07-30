import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class APPChipTheme {
  APPChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: Colors.grey.withAlpha((0.4 * 255).toInt()),
    labelStyle: const TextStyle(color: Colors.black),
    selectedColor: APPColors.primary,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
    checkmarkColor: Colors.white,
  );

  static ChipThemeData darkChipTheme = ChipThemeData(
    disabledColor: Colors.grey.withAlpha((0.4 * 255).toInt()),
    labelStyle: const TextStyle(color: Colors.white),
    selectedColor: APPColors.primary,
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
    checkmarkColor: Colors.white,
  );
}
