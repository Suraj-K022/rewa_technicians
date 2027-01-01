// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technician.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TechnicianImpl _$$TechnicianImplFromJson(Map<String, dynamic> json) =>
    _$TechnicianImpl(
      id: json['id'] as String,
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
      searchKeywords: (json['searchKeywords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      isVerified: json['isVerified'] as bool? ?? true,
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$$TechnicianImplToJson(_$TechnicianImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'categoryId': instance.categoryId,
      'area': instance.area,
      'serviceAreas': instance.serviceAreas,
      'experienceYears': instance.experienceYears,
      'note': instance.note,
      'searchKeywords': instance.searchKeywords,
      'isVerified': instance.isVerified,
      'isActive': instance.isActive,
    };
