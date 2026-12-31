import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/router/app_router.dart';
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

  @override
  Widget build(BuildContext context) {
    final isHindi = context.select<DirectoryProvider, bool>((p) => p.isHindi);
    final selectedLocality =
        context.select<DirectoryProvider, String>((p) => p.selectedLocality);
    final favCount =
        context.select<DirectoryProvider, int>((p) => p.favoriteCount);

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'रीवा मिस्त्री एवं सेवाएं' : 'Rewa Technicians'),
        actions: [
          IconButton(
            tooltip: isHindi ? 'पसंदीदा नंबर' : 'Saved Contacts',
            icon: Badge(
              isLabelVisible: favCount > 0,
              label: Text('$favCount'),
              child: const Icon(Icons.favorite_border),
            ),
            onPressed: () {
              context
                  .read<DirectoryProvider>()
                  .resetFilters(favoritesOnly: true);
              context.router.push(const TechnicianListRoute());
            },
          ),
          TextButton.icon(
            onPressed: () => context.read<DirectoryProvider>().toggleLanguage(),
            icon: Icon(Icons.translate, size: 18.sp),
            label: Text(isHindi ? 'EN' : 'हिंदी'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.router.push(const SettingsRoute()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context
            .read<DirectoryProvider>()
            .loadTechnicians(forceRefresh: true),
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.shade700,
                    Colors.indigo.shade500,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.handyman_rounded,
                      color: Colors.white,
                      size: 28.sp,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHindi
                              ? 'रीवा के भरोसेमंद मिस्त्री'
                              : 'Trusted Local Technicians',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 16.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          isHindi
                              ? 'सीधे कॉल या WhatsApp करें • बिना लॉगिन'
                              : 'Direct Call & WhatsApp • Zero Login',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            DropdownButtonFormField<String>(
              value: selectedLocality,
              decoration: InputDecoration(
                labelText:
                    isHindi ? 'रीवा का क्षेत्र चुनें' : 'Select Area in Rewa',
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              items: RewaData.localities
                  .map((area) => DropdownMenuItem(value: area, child: Text(area)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  context.read<DirectoryProvider>().setLocality(val);
                }
              },
            ),
            SizedBox(height: 12.h),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchCtrl,
              builder: (_, value, __) => TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: isHindi
                      ? 'नाम, काम या एरिया खोजें...'
                      : 'Search name, skill, or area...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: _searchCtrl.clear,
                        )
                      : null,
                ),
                onSubmitted: (query) {
                  final provider = context.read<DirectoryProvider>();
                  provider.resetFilters();
                  provider.setSearchQuery(query);
                  context.router.push(const TechnicianListRoute());
                },
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              isHindi ? 'सेवा चुनें' : 'Choose a Service',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 12.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: RewaData.categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10.h,
                crossAxisSpacing: 10.w,
                childAspectRatio: 2.25,
              ),
              itemBuilder: (context, index) {
                final cat = RewaData.categories[index];
                return ServiceCategoryCard(
                  categoryId: cat['id']!,
                  label: isHindi ? cat['hi']! : cat['en']!,
                  onTap: () {
                    final provider = context.read<DirectoryProvider>();
                    provider.resetFilters();
                    provider.setCategory(cat['id']!);
                    context.router.push(const TechnicianListRoute());
                  },
                );
              },
            ),
            SizedBox(height: 24.h),
            OutlinedButton.icon(
              onPressed: () {
                context.read<DirectoryProvider>().resetFilters();
                context.router.push(const TechnicianListRoute());
              },
              icon: const Icon(Icons.people_outline),
              label: Text(
                isHindi ? 'सभी मिस्त्री देखें' : 'Browse All Technicians',
              ),
            ),
            SizedBox(height: 12.h),
            FilledButton.icon(
              onPressed: () => context.router.push(const AddTechnicianRoute()),
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(
                isHindi
                    ? 'अपना काम जोड़ें (निःशुल्क पंजीकरण)'
                    : 'List Your Service (Free Registration)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
