import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:rewa_technicians/core/constants/rewa_data.dart';
import 'package:rewa_technicians/core/theme/app_theme.dart';
import 'package:rewa_technicians/core/utils/deep_link_handler.dart';
import 'package:rewa_technicians/core/utils/notification_service.dart';
import 'package:rewa_technicians/data/models/submission.dart';
import 'package:rewa_technicians/data/models/technician.dart';
import 'package:rewa_technicians/data/repositories/technician_repo.dart';
import 'package:rewa_technicians/presentation/providers/directory_provider.dart';
import 'package:rewa_technicians/presentation/screens/settings_screen.dart';
import 'package:rewa_technicians/presentation/screens/technician_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTechnicianRepository implements TechnicianRepository {
  final List<Technician> items;
  _FakeTechnicianRepository(this.items);

  @override
  bool get isUsingCachedFallback => false;

  @override
  DateTime? get lastSyncTime => null;

  @override
  Future<List<Technician>> getTechnicians({bool forceRefresh = false}) async =>
      items;

  @override
  Future<void> reportListing({
    required String technicianId,
    required String technicianName,
    required String reason,
  }) async {}

  @override
  Future<void> submitTechnician(TechnicianSubmission submission) async {}
}

void main() {
  test('RewaData returns bilingual category and locality labels', () {
    expect(RewaData.categoryLabel('electrician', false), 'Electrician');
    expect(RewaData.categoryLabel('electrician', true), 'इलेक्ट्रीशियन');
    expect(RewaData.categoryLabel('ro_purifier', true), 'आरओ रिपेयर');
    expect(RewaData.categoryLabel('unknown', false), 'unknown');
    expect(RewaData.localityLabel('Civil Lines', false), 'Civil Lines');
    expect(RewaData.localityLabel('Civil Lines', true), 'सिविल लाइंस');
  });

  test('Technician model serializes to and from JSON', () {
    const tech = Technician(
      id: 't1',
      name: 'Ramesh Sharma',
      phone: '9876543210',
      categoryId: 'electrician',
      area: 'Civil Lines',
      experienceYears: 5,
    );

    final json = tech.toJson();
    final restored = Technician.fromJson(json);

    expect(restored, tech);
    expect(restored.isVerified, isTrue);
    expect(restored.isActive, isTrue);
  });

  test('DirectoryProvider filters by locality, category, verified, and search',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeTechnicianRepository([
      const Technician(
        id: '1',
        name: 'Ramesh Sharma',
        phone: '9876543210',
        categoryId: 'electrician',
        area: 'Civil Lines',
        searchKeywords: ['बिजली', 'electrician'],
        isVerified: true,
      ),
      const Technician(
        id: '2',
        name: 'Suresh Verma',
        phone: '9876543211',
        categoryId: 'plumber',
        area: 'Sirmaur Chauraha',
        serviceAreas: ['Nehru Nagar', 'Boda Bag'],
        searchKeywords: ['नल', 'plumber'],
        isVerified: false,
      ),
    ]);

    final provider = DirectoryProvider(repo: fakeRepo, prefs: prefs);
    await provider.loadTechnicians();

    expect(provider.filteredTechnicians.length, 2);
    expect(provider.countForCategory('electrician'), 1);

    provider.setLocality('Civil Lines');
    expect(provider.filteredTechnicians.map((e) => e.id), ['1']);
    expect(provider.countForCategory('plumber'), 0);

    provider.setLocality('Nehru Nagar');
    expect(provider.filteredTechnicians.map((e) => e.id), ['2']);
    expect(provider.countForCategory('plumber'), 1);

    provider.setLocality('All Rewa');
    provider.toggleVerifiedOnly();
    expect(provider.filteredTechnicians.map((e) => e.id), ['1']);

    provider.resetFilters();
    provider.setSearchQuery('नल');
    expect(provider.filteredTechnicians.map((e) => e.id), ['2']);

    await provider.toggleFavorite('1');
    provider.resetFilters(favoritesOnly: true);
    expect(provider.filteredTechnicians.map((e) => e.id), ['1']);

    await provider.markViewed('2');
    await provider.markViewed('1');
    expect(provider.recentTechnicians.map((e) => e.id), ['1', '2']);
  });

  test('DeepLinkHandler parses custom scheme and HTTPS app links', () {
    final customList = DeepLinkHandler.parseUri(
      Uri.parse('rewatech://technicians?category=electrician&area=Civil%20Lines'),
    );
    expect(customList.target, DeepLinkTarget.technicians);
    expect(customList.categoryId, 'electrician');
    expect(customList.locality, 'Civil Lines');

    final httpsList = DeepLinkHandler.parseUri(
      Uri.parse('https://suraj-k022.github.io/rewa_technicians/technicians?q=ramesh'),
    );
    expect(httpsList.target, DeepLinkTarget.technicians);
    expect(httpsList.query, 'ramesh');

    expect(
      DeepLinkHandler.parseUri(Uri.parse('rewatech://add')).target,
      DeepLinkTarget.add,
    );
    expect(
      DeepLinkHandler.parseUri(Uri.parse('rewatech://settings')).target,
      DeepLinkTarget.settings,
    );
    expect(
      DeepLinkHandler.parseUri(Uri.parse('rewatech://unknown')).target,
      DeepLinkTarget.home,
    );
  });

  test('NotificationService extracts route URIs from push payloads', () {
    final direct = NotificationService.extractRouteUri({
      'route': 'rewatech://add',
    });
    expect(direct.toString(), 'rewatech://add');

    final filtered = NotificationService.extractRouteUri({
      'category': 'plumber',
      'area': 'Sirmaur Chauraha',
    });
    expect(filtered?.host, 'technicians');
    expect(filtered?.queryParameters['category'], 'plumber');
    expect(filtered?.queryParameters['area'], 'Sirmaur Chauraha');

    expect(NotificationService.extractRouteUri({}), isNull);
  });

  testWidgets('TechnicianListScreen renders cleanly in light and dark themes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeTechnicianRepository([
      const Technician(
        id: '1',
        name: 'Ramesh Sharma',
        phone: '9876543210',
        categoryId: 'electrician',
        area: 'Civil Lines',
        experienceYears: 5,
        isVerified: true,
      ),
    ]);
    final provider = DirectoryProvider(repo: fakeRepo, prefs: prefs);
    await provider.loadTechnicians();

    for (final isDark in [false, true]) {
      await tester.pumpWidget(
        ChangeNotifierProvider<DirectoryProvider>.value(
          value: provider,
          child: ScreenUtilInit(
            designSize: const Size(360, 800),
            minTextAdapt: true,
            builder: (_, __) => MaterialApp(
              theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: const TechnicianListScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ramesh Sharma'), findsOneWidget);
      expect(find.text('5 yrs'), findsOneWidget);
    }
  });

  testWidgets('SettingsScreen displays version from PackageInfo',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    PackageInfo.setMockInitialValues(
      appName: 'Rewa Technicians',
      packageName: 'com.rewa.technicians',
      version: '1.0.9',
      buildNumber: '9',
      buildSignature: '',
    );
    final provider = DirectoryProvider(
      repo: _FakeTechnicianRepository(const []),
      prefs: prefs,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<DirectoryProvider>.value(
        value: provider,
        child: ScreenUtilInit(
          designSize: const Size(360, 800),
          builder: (_, __) => MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current version: v1.0.9'), findsOneWidget);
  });
}
