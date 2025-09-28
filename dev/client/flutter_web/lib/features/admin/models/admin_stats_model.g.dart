// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStats _$AdminStatsFromJson(Map<String, dynamic> json) => AdminStats(
      users: UserStats.fromJson(json['users'] as Map<String, dynamic>),
      files: FileStats.fromJson(json['files'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AdminStatsToJson(AdminStats instance) =>
    <String, dynamic>{
      'users': instance.users,
      'files': instance.files,
    };

UserStats _$UserStatsFromJson(Map<String, dynamic> json) => UserStats(
      total: (json['total'] as num).toInt(),
      active: (json['active'] as num).toInt(),
      admins: (json['admins'] as num).toInt(),
      disabled: (json['disabled'] as num).toInt(),
    );

Map<String, dynamic> _$UserStatsToJson(UserStats instance) => <String, dynamic>{
      'total': instance.total,
      'active': instance.active,
      'admins': instance.admins,
      'disabled': instance.disabled,
    };

FileStats _$FileStatsFromJson(Map<String, dynamic> json) => FileStats(
      total: (json['total'] as num).toInt(),
      totalStorageUsed: (json['totalStorageUsed'] as num).toInt(),
    );

Map<String, dynamic> _$FileStatsToJson(FileStats instance) => <String, dynamic>{
      'total': instance.total,
      'totalStorageUsed': instance.totalStorageUsed,
    };
