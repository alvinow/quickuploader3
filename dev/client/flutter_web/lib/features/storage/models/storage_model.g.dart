// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StorageInfo _$StorageInfoFromJson(Map<String, dynamic> json) => StorageInfo(
      storageUsed: (json['storageUsed'] as num).toInt(),
      storageLimit: (json['storageLimit'] as num).toInt(),
      storageAvailable: (json['storageAvailable'] as num).toInt(),
      usagePercentage: (json['usagePercentage'] as num).toDouble(),
      formattedUsed: json['formattedUsed'] as String,
      formattedLimit: json['formattedLimit'] as String,
      formattedAvailable: json['formattedAvailable'] as String,
    );

Map<String, dynamic> _$StorageInfoToJson(StorageInfo instance) =>
    <String, dynamic>{
      'storageUsed': instance.storageUsed,
      'storageLimit': instance.storageLimit,
      'storageAvailable': instance.storageAvailable,
      'usagePercentage': instance.usagePercentage,
      'formattedUsed': instance.formattedUsed,
      'formattedLimit': instance.formattedLimit,
      'formattedAvailable': instance.formattedAvailable,
    };

StorageStatistics _$StorageStatisticsFromJson(Map<String, dynamic> json) =>
    StorageStatistics(
      totalUsers: (json['totalUsers'] as num).toInt(),
      totalStorageUsed: (json['totalStorageUsed'] as num).toInt(),
      averageStoragePerUser: (json['averageStoragePerUser'] as num).toInt(),
      formattedTotalUsed: json['formattedTotalUsed'] as String,
      formattedAveragePerUser: json['formattedAveragePerUser'] as String,
    );

Map<String, dynamic> _$StorageStatisticsToJson(StorageStatistics instance) =>
    <String, dynamic>{
      'totalUsers': instance.totalUsers,
      'totalStorageUsed': instance.totalStorageUsed,
      'averageStoragePerUser': instance.averageStoragePerUser,
      'formattedTotalUsed': instance.formattedTotalUsed,
      'formattedAveragePerUser': instance.formattedAveragePerUser,
    };
