import 'package:freezed_annotation/freezed_annotation.dart';

part 'submission.freezed.dart';
part 'submission.g.dart';

@freezed
class TechnicianSubmission with _$TechnicianSubmission {
  const factory TechnicianSubmission({
    required String name,
    required String phone,
    required String categoryId,
    required String area,
    @Default(<String>[]) List<String> serviceAreas,
    @Default(0) int experienceYears,
    @Default('') String note,
    required bool consentGiven,
    @Default('pending') String status,
    required DateTime submittedAt,
  }) = _TechnicianSubmission;

  factory TechnicianSubmission.fromJson(Map<String, dynamic> json) =>
      _$TechnicianSubmissionFromJson(json);
}
