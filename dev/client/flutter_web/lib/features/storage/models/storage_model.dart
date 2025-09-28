import 'package:json_annotation/json_annotation.dart';

part 'storage_model.g.dart';

@JsonSerializable()
class StorageInfo {
  final int storageUsed;
  final int storageLimit;
  final int storageAvailable;
  final double usagePercentage;
  final String formattedUsed;
  final String formattedLimit;
  final String formattedAvailable;

  const StorageInfo({
    required this.storageUsed,
    required this.storageLimit,
    required this.storageAvailable,
    required this.usagePercentage,
    required this.formattedUsed,
    required this.formattedLimit,
    required this.formattedAvailable,
  });

  factory StorageInfo.fromJson(Map<String, dynamic> json) =>
      _$StorageInfoFromJson(json);

  Map<String, dynamic> toJson() => _$StorageInfoToJson(this);

  bool get isNearLimit => usagePercentage >= 80.0;
  bool get isAtLimit => usagePercentage >= 95.0;
  bool get hasSpace => storageAvailable > 0;

  String get warningMessage {
    if (isAtLimit) {
      return 'Storage almost full! Only ${formattedAvailable} remaining.';
    } else if (isNearLimit) {
      return 'Storage is ${usagePercentage.toStringAsFixed(1)}% full.';
    }
    return '';
  }
}

@JsonSerializable()
class StorageStatistics {
  final int totalUsers;
  final int totalStorageUsed;
  final int averageStoragePerUser;
  final String formattedTotalUsed;
  final String formattedAveragePerUser;

  const StorageStatistics({
    required this.totalUsers,
    required this.totalStorageUsed,
    required this.averageStoragePerUser,
    required this.formattedTotalUsed,
    required this.formattedAveragePerUser,
  });

  factory StorageStatistics.fromJson(Map<String, dynamic> json) =>
      _$StorageStatisticsFromJson(json);

  Map<String, dynamic> toJson() => _$StorageStatisticsToJson(this);
}