// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sharing_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareLink _$ShareLinkFromJson(Map<String, dynamic> json) => ShareLink(
      id: json['id'] as String,
      fileId: json['fileId'] as String,
      token: json['token'] as String,
      url: json['url'] as String,
      permission: $enumDecode(_$SharePermissionEnumMap, json['permission']),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      isPasswordProtected: json['isPasswordProtected'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastAccessedAt: json['lastAccessedAt'] == null
          ? null
          : DateTime.parse(json['lastAccessedAt'] as String),
      accessCount: (json['accessCount'] as num?)?.toInt() ?? 0,
      maxAccessCount: (json['maxAccessCount'] as num?)?.toInt(),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$ShareLinkToJson(ShareLink instance) => <String, dynamic>{
      'id': instance.id,
      'fileId': instance.fileId,
      'token': instance.token,
      'url': instance.url,
      'permission': _$SharePermissionEnumMap[instance.permission]!,
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'isPasswordProtected': instance.isPasswordProtected,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastAccessedAt': instance.lastAccessedAt?.toIso8601String(),
      'accessCount': instance.accessCount,
      'maxAccessCount': instance.maxAccessCount,
      'isActive': instance.isActive,
    };

const _$SharePermissionEnumMap = {
  SharePermission.view: 'view',
  SharePermission.download: 'download',
};

AccessLog _$AccessLogFromJson(Map<String, dynamic> json) => AccessLog(
      id: json['id'] as String,
      shareLinkId: json['shareLinkId'] as String,
      ipAddress: json['ipAddress'] as String?,
      userAgent: json['userAgent'] as String?,
      referrer: json['referrer'] as String?,
      accessedAt: DateTime.parse(json['accessedAt'] as String),
      downloadAttempted: json['downloadAttempted'] as bool? ?? false,
      downloadSuccessful: json['downloadSuccessful'] as bool? ?? false,
    );

Map<String, dynamic> _$AccessLogToJson(AccessLog instance) => <String, dynamic>{
      'id': instance.id,
      'shareLinkId': instance.shareLinkId,
      'ipAddress': instance.ipAddress,
      'userAgent': instance.userAgent,
      'referrer': instance.referrer,
      'accessedAt': instance.accessedAt.toIso8601String(),
      'downloadAttempted': instance.downloadAttempted,
      'downloadSuccessful': instance.downloadSuccessful,
    };

ShareSettings _$ShareSettingsFromJson(Map<String, dynamic> json) =>
    ShareSettings(
      userEmail: json['userEmail'] as String?,
      permission:
          $enumDecodeNullable(_$SharePermissionEnumMap, json['permission']) ??
              SharePermission.download,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      password: json['password'] as String?,
      maxAccessCount: (json['maxAccessCount'] as num?)?.toInt(),
      requirePassword: json['requirePassword'] as bool? ?? false,
    );

Map<String, dynamic> _$ShareSettingsToJson(ShareSettings instance) =>
    <String, dynamic>{
      'userEmail': instance.userEmail,
      'permission': _$SharePermissionEnumMap[instance.permission]!,
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'password': instance.password,
      'maxAccessCount': instance.maxAccessCount,
      'requirePassword': instance.requirePassword,
    };
