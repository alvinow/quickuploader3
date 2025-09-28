import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sharing_model.g.dart';

@JsonSerializable()
class ShareLink {
  final String id;
  final String fileId;
  final String token;
  final String url;
  final SharePermission permission;
  final DateTime? expiresAt;
  final bool isPasswordProtected;
  final DateTime createdAt;
  final DateTime? lastAccessedAt;
  final int accessCount;
  final int? maxAccessCount;
  final bool isActive;

  const ShareLink({
    required this.id,
    required this.fileId,
    required this.token,
    required this.url,
    required this.permission,
    this.expiresAt,
    this.isPasswordProtected = false,
    required this.createdAt,
    this.lastAccessedAt,
    this.accessCount = 0,
    this.maxAccessCount,
    this.isActive = true,
  });

  factory ShareLink.fromJson(Map<String, dynamic> json) =>
      _$ShareLinkFromJson(json);
      
  Map<String, dynamic> toJson() => _$ShareLinkToJson(this);

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  
  bool get hasReachedMaxAccess => maxAccessCount != null && accessCount >= maxAccessCount!;
  
  bool get isUsable => isActive && !isExpired && !hasReachedMaxAccess;

  ShareLink copyWith({
    String? id,
    String? fileId,
    String? token,
    String? url,
    SharePermission? permission,
    DateTime? expiresAt,
    bool? isPasswordProtected,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    int? accessCount,
    int? maxAccessCount,
    bool? isActive,
  }) {
    return ShareLink(
      id: id ?? this.id,
      fileId: fileId ?? this.fileId,
      token: token ?? this.token,
      url: url ?? this.url,
      permission: permission ?? this.permission,
      expiresAt: expiresAt ?? this.expiresAt,
      isPasswordProtected: isPasswordProtected ?? this.isPasswordProtected,
      createdAt: createdAt ?? this.createdAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      accessCount: accessCount ?? this.accessCount,
      maxAccessCount: maxAccessCount ?? this.maxAccessCount,
      isActive: isActive ?? this.isActive,
    );
  }
}

@JsonSerializable()
class AccessLog {
  final String id;
  final String shareLinkId;
  final String? ipAddress;
  final String? userAgent;
  final String? referrer;
  final DateTime accessedAt;
  final bool downloadAttempted;
  final bool downloadSuccessful;

  const AccessLog({
    required this.id,
    required this.shareLinkId,
    this.ipAddress,
    this.userAgent,
    this.referrer,
    required this.accessedAt,
    this.downloadAttempted = false,
    this.downloadSuccessful = false,
  });

  factory AccessLog.fromJson(Map<String, dynamic> json) =>
      _$AccessLogFromJson(json);
      
  Map<String, dynamic> toJson() => _$AccessLogToJson(this);
}

enum SharePermission {
  @JsonValue('view')
  view,
  @JsonValue('download')
  download,
}

extension SharePermissionExtension on SharePermission {
  String get displayName {
    switch (this) {
      case SharePermission.view:
        return 'View Only';
      case SharePermission.download:
        return 'View & Download';
    }
  }

  String get description {
    switch (this) {
      case SharePermission.view:
        return 'Recipients can view the file but cannot download it';
      case SharePermission.download:
        return 'Recipients can view and download the file';
    }
  }

  IconData get icon {
    switch (this) {
      case SharePermission.view:
        return Icons.visibility;
      case SharePermission.download:
        return Icons.download;
    }
  }
}

@JsonSerializable()
class ShareSettings {
  final String? userEmail;
  final SharePermission permission;
  final DateTime? expiresAt;
  final String? password;
  final int? maxAccessCount;
  final bool requirePassword;

  const ShareSettings({
    this.userEmail,
    this.permission = SharePermission.download,
    this.expiresAt,
    this.password,
    this.maxAccessCount,
    this.requirePassword = false,
  });

  factory ShareSettings.fromJson(Map<String, dynamic> json) =>
      _$ShareSettingsFromJson(json);
      
  Map<String, dynamic> toJson() => _$ShareSettingsToJson(this);

  ShareSettings copyWith({
    String? userEmail,
    SharePermission? permission,
    DateTime? expiresAt,
    String? password,
    int? maxAccessCount,
    bool? requirePassword,
  }) {
    return ShareSettings(
      userEmail: userEmail ?? this.userEmail,
      permission: permission ?? this.permission,
      expiresAt: expiresAt ?? this.expiresAt,
      password: password ?? this.password,
      maxAccessCount: maxAccessCount ?? this.maxAccessCount,
      requirePassword: requirePassword ?? this.requirePassword,
    );
  }
}