import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_analytics.dart';
import '../../core/utils/app_toast.dart';
import '../../core/utils/launch_helper.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/technician_repo.dart';
import '../providers/directory_provider.dart';
import '../widgets/info_row_tile.dart';
import '../widgets/service_category_card.dart';

@RoutePage()
class TechnicianDetailScreen extends StatelessWidget {
  final Technician technician;

  const TechnicianDetailScreen({super.key, required this.technician});

  Future<void> _showReportDialog(BuildContext context, bool isHindi) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        titlePadding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
        contentPadding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
        actionsPadding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.flag_rounded,
                color: Colors.red,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                isHindi ? 'रिपोर्ट / नंबर हटाएं' : 'Report / Request Removal',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: isHindi
                ? 'कारण लिखें (गलत नंबर, उपलब्ध नहीं, आदि)'
                : 'Reason (wrong number, remove my number, etc.)',
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(isHindi ? 'रद्द करें' : 'Cancel'),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(isHindi ? 'भेजें' : 'Submit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await context.read<TechnicianRepository>().reportListing(
              technicianId: technician.id,
              technicianName: technician.name,
              reason: controller.text.trim().isEmpty
                  ? 'Removal requested'
                  : controller.text.trim(),
            );
        await AppToast.success(
          isHindi
              ? 'रिपोर्ट दर्ज कर ली गई है।'
              : 'Report submitted. Thank you.',
        );
      } catch (_) {
        await AppToast.error(
          isHindi ? 'रिपोर्ट भेजने में त्रुटि हुई।' : 'Failed to submit report.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.select<DirectoryProvider, bool>((p) => p.isHindi);
    final isFav = context.select<DirectoryProvider, bool>(
      (p) => p.isFavorite(technician.id),
    );
    final style = ServiceCategoryStyle.of(technician.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(technician.name),
        actions: [
          IconButton(
            tooltip: 'Save Contact',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : null,
            ),
            onPressed: () =>
                context.read<DirectoryProvider>().toggleFavorite(technician.id),
          ),
          IconButton(
            tooltip: 'Share Contact',
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              AppAnalytics.logShareTechnician(
                technician.categoryId,
                technician.area,
              );
              LaunchHelper.shareTechnician(technician, isHindi);
            },
          ),
          IconButton(
            tooltip: 'Report Listing',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => _showReportDialog(context, isHindi),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 16.h),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: AppTheme.cardShadow(context),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          children: [
                            Hero(
                              tag: 'tech-avatar-${technician.id}',
                              child: Container(
                                width: 56.w,
                                height: 56.w,
                                decoration: BoxDecoration(
                                  color: style.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Icon(
                                  style.icon,
                                  color: style.color,
                                  size: 28.sp,
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    technician.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Row(
                                    children: [
                                      Text(
                                        technician.phone,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 14.sp,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      SizedBox(width: 4.w),
                                      InkWell(
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                        onTap: () async {
                                          await Clipboard.setData(
                                            ClipboardData(
                                              text: technician.phone,
                                            ),
                                          );
                                          await AppToast.info(
                                            isHindi
                                                ? 'नंबर कॉपी हो गया'
                                                : 'Phone number copied',
                                          );
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.all(4.w),
                                          child: Icon(
                                            Icons.copy_rounded,
                                            size: 16.sp,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (technician.isVerified)
                              Chip(
                                avatar: Icon(
                                  Icons.verified,
                                  size: 16.sp,
                                  color: Colors.blue,
                                ),
                                label: Text(isHindi ? 'सत्यापित' : 'Verified'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: AppTheme.cardShadow(context),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          children: [
                            InfoRowTile(
                              icon: style.icon,
                              label: isHindi ? 'सेवा' : 'Service',
                              value: RewaData.categoryLabel(
                                technician.categoryId,
                                isHindi,
                              ),
                            ),
                            Divider(height: 8.h),
                            InfoRowTile(
                              icon: Icons.location_on_outlined,
                              label: isHindi ? 'क्षेत्र' : 'Area',
                              value: technician.serviceAreas.isEmpty
                                  ? RewaData.localityLabel(
                                      technician.area,
                                      isHindi,
                                    )
                                  : '${RewaData.localityLabel(technician.area, isHindi)} (+ ${technician.serviceAreas.map((a) => RewaData.localityLabel(a, isHindi)).join(', ')})',
                            ),
                            Divider(height: 8.h),
                            InfoRowTile(
                              icon: Icons.work_history_outlined,
                              label: isHindi ? 'अनुभव' : 'Experience',
                              value:
                                  '${technician.experienceYears} ${isHindi ? "वर्ष" : "years"}',
                            ),
                            if (technician.note.isNotEmpty) ...[
                              Divider(height: 8.h),
                              InfoRowTile(
                                icon: Icons.notes_rounded,
                                label: isHindi ? 'विवरण' : 'Details',
                                value: technician.note,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        AppAnalytics.logCall(
                          technician.categoryId,
                          technician.area,
                        );
                        LaunchHelper.callNumber(technician.phone);
                      },
                      icon: const Icon(Icons.call),
                      label: Text(isHindi ? 'कॉल करें' : 'Call Now'),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        AppAnalytics.logWhatsApp(
                          technician.categoryId,
                          technician.area,
                        );
                        LaunchHelper.openWhatsApp(
                          technician.phone,
                          message:
                              'Namaste ${technician.name}, Rewa Technician App se aapka number mila hai.',
                        );
                      },
                      icon: const Icon(Icons.chat),
                      label: const Text('WhatsApp'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
