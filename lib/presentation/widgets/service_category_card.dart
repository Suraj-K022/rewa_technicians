import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
  final VoidCallback onTap;

  const ServiceCategoryCard({
    super.key,
    required this.categoryId,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = ServiceCategoryStyle.of(categoryId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(style.icon, color: style.color, size: 20.sp),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
