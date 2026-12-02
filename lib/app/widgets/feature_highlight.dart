import 'package:e_penting/app/utils/consts/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

/// One-time coach-mark guide per feature. Replace SharedPreferences with the
/// existing prefs instance if this grows beyond three screens.
Future<void> showFeatureHighlight({
  required BuildContext context,
  required String featureKey,
  required List<TargetFocus> targets,
}) async {
  // Bump this when the guide layout changes so old flags cannot hide it.
  const version = 'v3';
  final prefKey = 'guide_${version}_$featureKey';

  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(prefKey) ?? false) return;
  if (!context.mounted) return;

  // Mark before showing so a killed app does not repeat the guide forever.
  await prefs.setBool(prefKey, true);

  TutorialCoachMark(
    targets: targets,
    hideSkip: true,
    paddingFocus: 6,
  ).show(context: context);
}

TargetFocus featureTarget({
  required String identify,
  required GlobalKey key,
  required String title,
  required String description,
}) {
  return TargetFocus(
    identify: identify,
    keyTarget: key,
    shape: ShapeLightFocus.RRect,
    radius: 8,
    paddingFocus: 6,
    borderSide: const BorderSide(color: AppColors.orangeColor, width: 3),
    contents: [
      TargetContent(
        align: ContentAlign.bottom,
        builder: (context, controller) {
          return Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: .w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: .centerLeft,
                child: OutlinedButton.icon(
                  onPressed: controller.next,
                  icon: const Icon(Icons.check, size: 18, color: Colors.white),
                  label: const Text(
                    'Mengerti',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: .w600,
                      color: Colors.white,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: .circular(8),
                    ),
                    padding: const .symmetric(horizontal: 14, vertical: 8),
                    minimumSize: .zero,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ],
  );
}
