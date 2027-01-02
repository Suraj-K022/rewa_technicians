import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

class ServiceCategoryStyle {
  final IconData icon;
  final Color color;

  const ServiceCategoryStyle({required this.icon, required this.color});

  static ServiceCategoryStyle of(String categoryId) {
    switch (categoryId) {
      case 'electrician':
        return const ServiceCategoryStyle(
          icon: Icons.electrical_services_rounded,
          color: Color(0xFFD97706),
        );
      case 'plumber':
        return const ServiceCategoryStyle(
          icon: Icons.plumbing_rounded,
          color: Color(0xFF0284C7),
        );
      case 'ac_cooler':
        return const ServiceCategoryStyle(
          icon: Icons.ac_unit_rounded,
          color: Color(0xFF0891B2),
        );
      case 'carpenter':
        return const ServiceCategoryStyle(
          icon: Icons.carpenter_rounded,
          color: Color(0xFF9333EA),
        );
      case 'mechanic':
        return const ServiceCategoryStyle(
          icon: Icons.build_circle_outlined,
          color: Color(0xFFDC2626),
        );
      case 'water_tanker':
        return const ServiceCategoryStyle(
          icon: Icons.water_drop_outlined,
          color: Color(0xFF2563EB),
        );
      case 'painter':
        return const ServiceCategoryStyle(
          icon: Icons.format_paint_rounded,
          color: Color(0xFFDB2777),
        );
      case 'mason':
        return const ServiceCategoryStyle(
          icon: Icons.foundation_rounded,
          color: Color(0xFFB45309),
        );
      case 'ro_purifier':
        return const ServiceCategoryStyle(
          icon: Icons.water_rounded,
          color: Color(0xFF0D9488),
        );
      case 'appliance_repair':
        return const ServiceCategoryStyle(
          icon: Icons.kitchen_rounded,
          color: Color(0xFF4F46E5),
        );
      default:
        return const ServiceCategoryStyle(
          icon: Icons.handyman_outlined,
          color: Color(0xFF4F46E5),
        );
    }
  }
}

class ServiceCategoryCard extends StatelessWidget {
  final String categoryId;
  final String label;
  final int? count;
  final VoidCallback onTap;

  const ServiceCategoryCard({
    super.key,
    required this.categoryId,
    required this.label,
    this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = ServiceCategoryStyle.of(categoryId);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: AppTheme.cardShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: style.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(style.icon, color: style.color, size: 21.sp),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (count != null && count! > 0)
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: style.color,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
