import 'package:e_penting/app/utils/consts/app_colors.dart';
import 'package:e_penting/app/widgets/base_skeletonizer.dart';
import 'package:flutter/material.dart';

class LatestMeasurementCardLoading extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseSkeletonizer(
      child: Column(
        children: List.generate(5, (index) {
          return Card(
            elevation: 1,
            color: Colors.white,
            clipBehavior: .antiAlias,
            margin: index == 4 ? .zero : const .only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: .circular(10)),
            child: Padding(
              padding: const .symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      const Text(
                        'XXXXXXX',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'XXXXXXXXXXX',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: .end,
                      children: [
                        Text(
                          'XXXXXXXXXXXXXXXXXX',
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: TextStyle(fontSize: 13, fontWeight: .w600),
                        ),
                        SizedBox(height: 2),
                        Text('XXXXXX', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 28,
                    width: 28,
                    foregroundDecoration: const BoxDecoration(
                      shape: .circle,
                      color: AppColors.softBlueColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
