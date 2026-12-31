import 'package:flutter_test/flutter_test.dart';
import 'package:rewa_technicians/core/constants/rewa_data.dart';
import 'package:rewa_technicians/data/models/technician.dart';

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
}
