import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_analytics.dart';
import '../../core/utils/launch_helper.dart';
import '../providers/directory_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/technician_card.dart';

@RoutePage()
class TechnicianListScreen extends StatefulWidget {
  const TechnicianListScreen({super.key});

  @override
  State<TechnicianListScreen> createState() => _TechnicianListScreenState();
}

class _TechnicianListScreenState extends State<TechnicianListScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(
      text: context.read<DirectoryProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DirectoryProvider>();
    final items = provider.filteredTechnicians;
    final isHindi = provider.isHindi;
    final offlineBannerColor = AppTheme.amberTextColor(context, strong: true);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isHindi
              ? 'मिस्त्री सूची (${items.length})'
              : 'Technicians (${items.length})',
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 8.h),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchCtrl,
              builder: (_, value, __) => TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: isHindi
                      ? 'नाम या एरिया खोजें...'
                      : 'Filter by name or area...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchCtrl.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                  isDense: true,
                ),
                onChanged: provider.setSearchQuery,
              ),
            ),
          ),
          SizedBox(
            height: 44.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              children: [
                if (provider.selectedCategoryId.isNotEmpty) ...[
                  InputChip(
                    label: Text(
                      RewaData.categoryLabel(
                        provider.selectedCategoryId,
                        isHindi,
                      ),
                    ),
                    selected: true,
                    onDeleted: () => provider.setCategory(''),
                  ),
                  SizedBox(width: 8.w),
                ],
                FilterChip(
                  label: Text(
                    isHindi ? 'सत्यापित (Verified)' : 'Verified Only',
                  ),
                  selected: provider.verifiedOnly,
                  onSelected: (_) => provider.toggleVerifiedOnly(),
                ),
                SizedBox(width: 8.w),
                FilterChip(
                  label: Text(isHindi ? 'पसंदीदा (Saved)' : 'Saved'),
                  selected: provider.favoritesOnly,
                  onSelected: provider.setFavoritesOnly,
                ),
                SizedBox(width: 8.w),
                ...RewaData.localities.map((area) {
                  return Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: ChoiceChip(
                      label: Text(RewaData.localityLabel(area, isHindi)),
                      selected: provider.selectedLocality == area,
                      onSelected: (_) => provider.setLocality(area),
                    ),
                  );
                }),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          if (provider.isOfflineFallback)
            Container(
              margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 8.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 16.sp,
                    color: offlineBannerColor,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      isHindi
                          ? 'ऑफ़लाइन मोड • सहेजे गए नंबर दिख रहे हैं'
                          : 'Offline mode • Showing cached contacts',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: offlineBannerColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: provider.isLoading
                ? const TechnicianSkeletonList()
                : provider.errorMessage != null && items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.wifi_off_rounded,
                        message: provider.errorMessage!,
                        actionLabel: isHindi ? 'पुनः प्रयास करें' : 'Retry',
                        onAction: () =>
                            provider.loadTechnicians(forceRefresh: true),
                      )
                    : items.isEmpty
                        ? EmptyStateView(
                            icon: Icons.search_off_rounded,
                            message: isHindi
                                ? 'इस फ़िल्टर के लिए कोई मिस्त्री नहीं मिला।'
                                : 'No technicians found for this filter.',
                            actionLabel:
                                isHindi ? 'फ़िल्टर हटाएं' : 'Reset Filters',
                            onAction: () {
                              _searchCtrl.clear();
                              provider.resetFilters();
                            },
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                provider.loadTechnicians(forceRefresh: true),
                            child: ListView.builder(
                              padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 16.h),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                final tech = items[index];
                                return TechnicianCard(
                                  technician: tech,
                                  isHindi: isHindi,
                                  isFavorite: provider.isFavorite(tech.id),
                                  onTap: () {
                                    provider.markViewed(tech.id);
                                    context.router.push(
                                      TechnicianDetailRoute(technician: tech),
                                    );
                                  },
                                  onToggleFavorite: () =>
                                      provider.toggleFavorite(tech.id),
                                  onCall: () {
                                    AppAnalytics.logCall(
                                      tech.categoryId,
                                      tech.area,
                                    );
                                    LaunchHelper.callNumber(tech.phone);
                                  },
                                  onWhatsApp: () {
                                    AppAnalytics.logWhatsApp(
                                      tech.categoryId,
                                      tech.area,
                                    );
                                    LaunchHelper.openWhatsApp(
                                      tech.phone,
                                      message:
                                          'Namaste ${tech.name}, Rewa Technician App se aapka number mila hai.',
                                    );
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      ),
    );
  }
}
