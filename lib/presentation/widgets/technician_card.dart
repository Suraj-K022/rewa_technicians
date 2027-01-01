import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/technician.dart';
import 'service_category_card.dart';

class TechnicianCard extends StatelessWidget {
  final Technician technician;
  final bool isHindi;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;

  const TechnicianCard({
    super.key,
    required this.technician,
    required this.isHindi,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onCall,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    final style = ServiceCategoryStyle.of(technician.categoryId);
    final skillLabel = RewaData.categoryLabel(technician.categoryId, isHindi);
    final expLabel = isHindi
        ? '${technician.experienceYears} वर्ष'
        : '${technician.experienceYears} yrs';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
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
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Hero(
                      tag: 'tech-avatar-${technician.id}',
                      child: Container(
                        width: 46.w,
                        height: 46.w,
                        decoration: BoxDecoration(
                          color: style.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child:
                            Icon(style.icon, color: style.color, size: 24.sp),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  technician.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              if (technician.isVerified) ...[
                                SizedBox(width: 5.w),
                                Icon(
                                  Icons.verified_rounded,
                                  color: Colors.blue,
                                  size: 17.sp,
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: 4.h),
                          Wrap(
                            spacing: 6.w,
                            runSpacing: 4.h,
                            children: [
                              _TagPill(
                                label: skillLabel,
                                color: style.color,
                              ),
                              _TagPill(
                                label: RewaData.localityLabel(
                                  technician.area,
                                  isHindi,
                                ),
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              _TagPill(
                                label: expLabel,
                                color: Colors.amber.shade800,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: isHindi ? 'सहेजें' : 'Save',
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite
                            ? Colors.red
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 22.sp,
                      ),
                      onPressed: onToggleFavorite,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: _ActionPillButton(
                        icon: Icons.call_rounded,
                        label: isHindi ? 'कॉल करें' : 'Call',
                        color: const Color(0xFF16A34A),
                        onTap: onCall,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _ActionPillButton(
                        icon: Icons.chat_rounded,
                        label: 'WhatsApp',
                        color: const Color(0xFF0D9488),
                        onTap: onWhatsApp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;
  final Color color;

  const _TagPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17.sp, color: color),
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TechnicianSkeletonList extends StatefulWidget {
  const TechnicianSkeletonList({super.key});

  @override
  State<TechnicianSkeletonList> createState() => _TechnicianSkeletonListState();
}

class _TechnicianSkeletonListState extends State<TechnicianSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 0.95).animate(_ctrl),
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 16.h),
        itemCount: 4,
        itemBuilder: (_, __) => Container(
          height: 122.h,
          margin: EdgeInsets.only(bottom: 12.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ),
    );
  }
}
