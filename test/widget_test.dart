import 'package:flutter_test/flutter_test.dart';
import 'package:rewa_technicians/core/constants/rewa_data.dart';
import 'package:rewa_technicians/data/models/submission.dart';
import 'package:rewa_technicians/data/models/technician.dart';
import 'package:rewa_technicians/data/repositories/technician_repo.dart';
import 'package:rewa_technicians/presentation/providers/directory_provider.dart';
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
  test('RewaData returns bilingual category labels', () {
    expect(RewaData.categoryLabel('electrician', false), 'Electrician');
    expect(RewaData.categoryLabel('electrician', true), 'इलेक्ट्रीशियन');
    expect(RewaData.categoryLabel('unknown', false), 'unknown');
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
}
