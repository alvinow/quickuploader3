import 'package:json_annotation/json_annotation.dart';

part 'admin_stats_model.g.dart';

@JsonSerializable()
class AdminStats {
  final UserStats users;
  final FileStats files;

  const AdminStats({
    required this.users,
    required this.files,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) =>
      _$AdminStatsFromJson(json);

  Map<String, dynamic> toJson() => _$AdminStatsToJson(this);
}

@JsonSerializable()
class UserStats {
  final int total;
  final int active;
  final int admins;
  final int disabled;

  const UserStats({
    required this.total,
    required this.active,
    required this.admins,
    required this.disabled,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);

  Map<String, dynamic> toJson() => _$UserStatsToJson(this);
}

@JsonSerializable()
class FileStats {
  final int total;
  final int totalStorageUsed;

  const FileStats({
    required this.total,
    required this.totalStorageUsed,
  });

  factory FileStats.fromJson(Map<String, dynamic> json) =>
      _$FileStatsFromJson(json);

  Map<String, dynamic> toJson() => _$FileStatsToJson(this);
}