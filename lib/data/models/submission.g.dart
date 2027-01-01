// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submission.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TechnicianSubmissionImpl _$$TechnicianSubmissionImplFromJson(
        Map<String, dynamic> json) =>
    _$TechnicianSubmissionImpl(
      name: json['name'] as String,
      phone: json['phone'] as String,
      categoryId: json['categoryId'] as String,
      area: json['area'] as String,
      serviceAreas: (json['serviceAreas'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      note: json['note'] as String? ?? '',
      consentGiven: json['consentGiven'] as bool,
      status: json['status'] as String? ?? 'pending',
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );

Map<String, dynamic> _$$TechnicianSubmissionImplToJson(
        _$TechnicianSubmissionImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'phone': instance.phone,
      'categoryId': instance.categoryId,
      'area': instance.area,
      'serviceAreas': instance.serviceAreas,
      'experienceYears': instance.experienceYears,
      'note': instance.note,
      'consentGiven': instance.consentGiven,
      'status': instance.status,
      'submittedAt': instance.submittedAt.toIso8601String(),
    };
