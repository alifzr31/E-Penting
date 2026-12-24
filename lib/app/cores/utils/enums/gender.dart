import 'package:e_penting/app/cores/utils/consts/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remix_icons_flutter/remixicon_ids.dart';

enum Gender {
  male(
    label: 'Laki-laki',
    shortLabel: 'L',
    color: AppColors.maleColor,
    icon: RemixIcon.menLine,
  ),
  female(
    label: 'Perempuan',
    shortLabel: 'P',
    color: AppColors.femaleColor,
    icon: RemixIcon.womenLine,
  ),
  unknown(
    label: 'Tidak Diketahui',
    shortLabel: '-',
    color: Colors.black87,
    icon: RemixIcon.questionLine,
  );

  factory Gender.fromLabel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return .unknown;
    }

    return Gender.values.firstWhere(
      (element) => element.label.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => .unknown,
    );
  }

  factory Gender.fromShortLabel(String? value) {
    if (value == null || value.trim().isEmpty) {
      return .unknown;
    }

    return Gender.values.firstWhere(
      (element) =>
          element.shortLabel.toLowerCase() == value.trim().toLowerCase(),
      orElse: () => .unknown,
    );
  }

  String toApi() => shortLabel;

  static List<Gender> get filteredValues => values.where((element) {
    return element.name != 'unknown';
  }).toList();

  final String label;
  final String shortLabel;
  final Color color;
  final IconData icon;

  const new({
    required this.label,
    required this.shortLabel,
    required this.color,
    required this.icon,
  });
}
