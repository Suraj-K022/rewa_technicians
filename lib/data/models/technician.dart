import 'package:freezed_annotation/freezed_annotation.dart';

part 'technician.freezed.dart';
part 'technician.g.dart';

@freezed
class Technician with _$Technician {
  const factory Technician({
    required String id,
    required String name,
    required String phone,
    required String categoryId,
    required String area,
    @Default(<String>[]) List<String> serviceAreas,
    @Default(0) int experienceYears,
    @Default('') String note,
    @Default(<String>[]) List<String> searchKeywords,
    @Default(true) bool isVerified,
    @Default(true) bool isActive,
  }) = _Technician;

  factory Technician.fromJson(Map<String, dynamic> json) =>
      _$TechnicianFromJson(json);
}
