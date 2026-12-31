import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/rewa_data.dart';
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
        title: Text(
          isHindi ? 'रिपोर्ट / नंबर हटाएं' : 'Report / Request Removal',
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: isHindi
                ? 'कारण लिखें (गलत नंबर, उपलब्ध नहीं, आदि)'
                : 'Reason (wrong number, remove my number, etc.)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isHindi ? 'रद्द करें' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isHindi ? 'भेजें' : 'Submit'),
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
        await AppToast.error('Failed to submit report.');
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
            onPressed: () => LaunchHelper.shareTechnician(technician, isHindi),
          ),
          IconButton(
            tooltip: 'Report Listing',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => _showReportDialog(context, isHindi),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: style.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              style.icon,
                              color: style.color,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  technician.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  technician.phone,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Colors.grey.shade700,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (technician.isVerified)
                            const Chip(
                              avatar: Icon(
                                Icons.verified,
                                size: 16,
                                color: Colors.blue,
                              ),
                              label: Text('Verified'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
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
                          const Divider(height: 8),
                          InfoRowTile(
                            icon: Icons.location_on_outlined,
                            label: isHindi ? 'क्षेत्र' : 'Area',
                            value: technician.area,
                          ),
                          const Divider(height: 8),
                          InfoRowTile(
                            icon: Icons.work_history_outlined,
                            label: isHindi ? 'अनुभव' : 'Experience',
                            value:
                                '${technician.experienceYears} ${isHindi ? "वर्ष" : "years"}',
                          ),
                          if (technician.note.isNotEmpty) ...[
                            const Divider(height: 8),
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => LaunchHelper.callNumber(technician.phone),
                    icon: const Icon(Icons.call),
                    label: Text(isHindi ? 'कॉल करें' : 'Call Now'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => LaunchHelper.openWhatsApp(
                      technician.phone,
                      message:
                          'Namaste ${technician.name}, Rewa Technician App se aapka number mila hai.',
                    ),
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
