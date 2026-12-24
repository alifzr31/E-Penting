import 'package:e_penting/app/cores/utils/consts/app_colors.dart';
import 'package:e_penting/app/widgets/base_skeletonizer.dart';
import 'package:material_ui/material_ui.dart';

class MeasurementCardLoading extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseSkeletonizer(
      child: ListView.builder(
        padding: const .all(16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 20,
        itemBuilder: (context, index) {
          return Card(
            elevation: 1,
            color: Colors.white,
            clipBehavior: .antiAlias,
            margin: const .only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: .circular(10)),
            child: Padding(
              padding: const .all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            const Text(
                              'XXXXXXXXXXXXXXXXXXXXXXXX',
                              maxLines: 1,
                              overflow: .ellipsis,
                              style: TextStyle(fontSize: 14, fontWeight: .w500),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'XXXXXX, XXXXXXXXXXX',
                              maxLines: 1,
                              overflow: .ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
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
                  Padding(
                    padding: const .symmetric(vertical: 6),
                    child: Divider(height: 6, color: Colors.grey.shade300),
                  ),
                  Container(
                    height: 24,
                    width: .infinity,
                    padding: const .symmetric(vertical: 4, horizontal: 10),
                    foregroundDecoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: .circular(20),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
