import 'package:e_penting/app/utils/consts/app_colors.dart';
import 'package:e_penting/app/utils/enums/stunting_status.dart';
import 'package:flutter/material.dart';
import 'package:remix_icons_flutter/remixicon_ids.dart';

class LatestMeasurementCard extends StatelessWidget {
  const new({
    required this.toddlerName,
    required this.measurementDay,
    required this.measurementDate,
    required this.stuntingStatus,
    this.dataLength = 0,
    this.index = 0,
    this.onTap,
    super.key,
  });

  final String toddlerName;
  final String measurementDay;
  final String measurementDate;
  final String stuntingStatus;
  final int dataLength;
  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = StuntingStatus.fromString(stuntingStatus);

    return Card(
      elevation: 1,
      color: Colors.white,
      clipBehavior: .antiAlias,
      margin: index == (dataLength - 1) ? .zero : const .only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: .circular(10)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const .symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    measurementDay,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    measurementDate,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: .end,
                  children: [
                    Text(
                      toddlerName,
                      maxLines: 1,
                      overflow: .ellipsis,
                      textAlign: .right,
                      style: const TextStyle(fontSize: 13, fontWeight: .w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: .w500,
                        color: status.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Ink(
                padding: const .all(6),
                decoration: const BoxDecoration(
                  shape: .circle,
                  color: AppColors.softBlueColor,
                ),
                child: const Icon(
                  RemixIcon.arrowRightWideLine,
                  size: 16,
                  color: AppColors.blueColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
