import 'package:json_annotation/json_annotation.dart';

part 'admin_user_model.g.dart';

enum UserRole {
  @JsonValue('user')
  user,
  @JsonValue('admin')
  admin,
}

enum UserStatus {
  @JsonValue('active')
  active,
  @JsonValue('disabled')
  disabled,
}

@JsonSerializable()
class AdminUser {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final UserRole role;
  final UserStatus status;
  final int storageUsed;
  final int storageLimit;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AdminUser({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    required this.role,
    required this.status,
    required this.storageUsed,
    required this.storageLimit,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) =>
      _$AdminUserFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserToJson(this);

  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else {
      return email.split('@')[0];
    }
  }

  String get storageUsedFormatted {
    if (storageUsed == 0) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = storageUsed.toDouble();

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(size < 10 ? 2 : 1)} ${units[unitIndex]}';
  }

  String get storageLimitFormatted {
    if (storageLimit == 0) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = storageLimit.toDouble();

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(size < 10 ? 2 : 1)} ${units[unitIndex]}';
  }

  double get storageUsagePercentage {
    if (storageLimit == 0) return 0.0;
    return (storageUsed / storageLimit * 100).clamp(0.0, 100.0);
  }
}

@JsonSerializable()
class AdminUsersList {
  final List<AdminUser> users;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const AdminUsersList({
    required this.users,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory AdminUsersList.fromJson(Map<String, dynamic> json) =>
      _$AdminUsersListFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUsersListToJson(this);
}

@JsonSerializable()
class CreateUserDto {
  final String email;
  final String password;
  final String? firstName;
  final String? lastName;
  final UserRole? role;
  final UserStatus? status;
  final int? storageLimit;

  const CreateUserDto({
    required this.email,
    required this.password,
    this.firstName,
    this.lastName,
    this.role,
    this.status,
    this.storageLimit,
  });

  factory CreateUserDto.fromJson(Map<String, dynamic> json) =>
      _$CreateUserDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserDtoToJson(this);
}

@JsonSerializable()
class UpdateUserDto {
  final String? email;
  final String? password;
  final String? firstName;
  final String? lastName;
  final UserRole? role;
  final UserStatus? status;
  final int? storageLimit;

  const UpdateUserDto({
    this.email,
    this.password,
    this.firstName,
    this.lastName,
    this.role,
    this.status,
    this.storageLimit,
  });

  factory UpdateUserDto.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateUserDtoToJson(this);
}