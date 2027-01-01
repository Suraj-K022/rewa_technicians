import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_analytics.dart';
import '../../data/models/technician.dart';
import '../providers/directory_provider.dart';
import '../widgets/service_category_card.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showLocalitySheet(
    BuildContext context,
    String selectedLocality,
    bool isHindi,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    isHindi ? 'रीवा का क्षेत्र चुनें' : 'Select Area in Rewa',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: RewaData.localities.length,
                itemBuilder: (_, index) {
                  final area = RewaData.localities[index];
                  final isSelected = area == selectedLocality;
                  return ListTile(
                    title: Text(
                      RewaData.localityLabel(area, isHindi),
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(ctx).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      context.read<DirectoryProvider>().setLocality(area);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.select<DirectoryProvider, bool>((p) => p.isHindi);
    final selectedLocality =
        context.select<DirectoryProvider, String>((p) => p.selectedLocality);
    final favCount =
        context.select<DirectoryProvider, int>((p) => p.favoriteCount);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context
            .read<DirectoryProvider>()
            .loadTechnicians(forceRefresh: true),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 18.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.deepIndigo, AppTheme.primaryIndigo],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(26.r),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isHindi
                                ? 'रीवा मिस्त्री एवं सेवाएं'
                                : 'Rewa Technicians',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontSize: 20.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        IconButton(
                          tooltip: isHindi ? 'पसंदीदा नंबर' : 'Saved Contacts',
                          icon: Badge(
                            isLabelVisible: favCount > 0,
                            label: Text('$favCount'),
                            child: const Icon(
                              Icons.favorite_border_rounded,
                              color: Colors.white,
                            ),
                          ),
                          onPressed: () {
                            context
                                .read<DirectoryProvider>()
                                .resetFilters(favoritesOnly: true);
                            context.router.push(const TechnicianListRoute());
                          },
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.14),
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            minimumSize: Size(0, 34.h),
                          ),
                          onPressed: () => context
                              .read<DirectoryProvider>()
                              .toggleLanguage(),
                          icon: Icon(Icons.translate_rounded, size: 16.sp),
                          label: Text(isHindi ? 'EN' : 'हिंदी'),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                          ),
                          onPressed: () =>
                              context.router.push(const SettingsRoute()),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      isHindi
                          ? 'सीधे कॉल या WhatsApp करें • बिना लॉगिन'
                          : 'Trusted local contacts • Direct Call & WhatsApp',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    InkWell(
                      borderRadius: BorderRadius.circular(24.r),
                      onTap: () => _showLocalitySheet(
                        context,
                        selectedLocality,
                        isHindi,
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 9.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: AppTheme.accentAmber,
                              size: 18.sp,
                            ),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                RewaData.localityLabel(
                                  selectedLocality,
                                  isHindi,
                                ),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: AppTheme.cardShadow(context),
                      ),
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchCtrl,
                        builder: (_, value, __) => TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: isHindi
                                ? 'नाम, काम या एरिया खोजें...'
                                : 'Search name, skill, or area...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: value.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: _searchCtrl.clear,
                                  )
                                : null,
                          ),
                          onSubmitted: (query) {
                            final provider = context.read<DirectoryProvider>();
                            provider.resetFilters();
                            provider.setSearchQuery(query);
                            AppAnalytics.logSearch(query);
                            context.router.push(const TechnicianListRoute());
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isHindi ? 'सेवा चुनें' : 'Choose a Service',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<DirectoryProvider>().resetFilters();
                            context.router.push(const TechnicianListRoute());
                          },
                          child: Text(isHindi ? 'सभी देखें' : 'See All'),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: RewaData.categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10.h,
                        crossAxisSpacing: 10.w,
                        childAspectRatio: 2.2,
                      ),
                      itemBuilder: (context, index) {
                        final cat = RewaData.categories[index];
                        return Builder(
                          builder: (itemContext) {
                            final count =
                                itemContext.select<DirectoryProvider, int>(
                              (p) => p.countForCategory(cat['id']!),
                            );
                            return ServiceCategoryCard(
                              categoryId: cat['id']!,
                              label: isHindi ? cat['hi']! : cat['en']!,
                              count: count,
                              onTap: () {
                                final provider =
                                    itemContext.read<DirectoryProvider>();
                                provider.resetFilters();
                                provider.setCategory(cat['id']!);
                                AppAnalytics.logCategorySelect(cat['id']!);
                                itemContext.router
                                    .push(const TechnicianListRoute());
                              },
                            );
                          },
                        );
                      },
                    ),
                    SizedBox(height: 18.h),
                    Builder(
                      builder: (recentCtx) {
                        final recents = recentCtx
                            .select<DirectoryProvider, List<Technician>>(
                          (p) => p.recentTechnicians,
                        );
                        if (recents.isEmpty) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isHindi
                                  ? 'हाल ही में देखे गए'
                                  : 'Recently Viewed',
                              style: Theme.of(recentCtx)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            SizedBox(height: 8.h),
                            SizedBox(
                              height: 62.h,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: recents.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(width: 8.w),
                                itemBuilder: (_, idx) {
                                  final tech = recents[idx];
                                  final style =
                                      ServiceCategoryStyle.of(tech.categoryId);
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(12.r),
                                    onTap: () {
                                      recentCtx
                                          .read<DirectoryProvider>()
                                          .markViewed(tech.id);
                                      recentCtx.router.push(
                                        TechnicianDetailRoute(technician: tech),
                                      );
                                    },
                                    child: Container(
                                      width: 170.w,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            Theme.of(recentCtx).cardTheme.color,
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        boxShadow:
                                            AppTheme.cardShadow(recentCtx),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 34.w,
                                            height: 34.w,
                                            decoration: BoxDecoration(
                                              color: style.color
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: Icon(
                                              style.icon,
                                              color: style.color,
                                              size: 18.sp,
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tech.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  tech.area,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    color: Theme.of(recentCtx)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 18.h),
                          ],
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<DirectoryProvider>().resetFilters();
                        context.router.push(const TechnicianListRoute());
                      },
                      icon: const Icon(Icons.people_outline_rounded),
                      label: Text(
                        isHindi
                            ? 'सभी मिस्त्री देखें'
                            : 'Browse All Technicians',
                      ),
                    ),
                    SizedBox(height: 12.h),
                    FilledButton.icon(
                      onPressed: () =>
                          context.router.push(const AddTechnicianRoute()),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(
                        isHindi
                            ? 'अपना काम जोड़ें (निःशुल्क पंजीकरण)'
                            : 'List Your Service (Free Registration)',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
