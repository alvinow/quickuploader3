// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'access_control_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilePermission _$FilePermissionFromJson(Map<String, dynamic> json) =>
    FilePermission(
      id: json['id'] as String,
      fileId: json['fileId'] as String,
      userId: json['userId'] as String,
      userEmail: json['userEmail'] as String,
      userName: json['userName'] as String,
      accessLevel: $enumDecode(_$AccessLevelEnumMap, json['accessLevel']),
      grantedBy: json['grantedBy'] as String,
      grantedAt: DateTime.parse(json['grantedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$FilePermissionToJson(FilePermission instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fileId': instance.fileId,
      'userId': instance.userId,
      'userEmail': instance.userEmail,
      'userName': instance.userName,
      'accessLevel': _$AccessLevelEnumMap[instance.accessLevel]!,
      'grantedBy': instance.grantedBy,
      'grantedAt': instance.grantedAt.toIso8601String(),
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'isActive': instance.isActive,
    };

const _$AccessLevelEnumMap = {
  AccessLevel.view: 'view',
  AccessLevel.download: 'download',
  AccessLevel.edit: 'edit',
  AccessLevel.share: 'share',
  AccessLevel.owner: 'owner',
};

FileVisibilityInfo _$FileVisibilityInfoFromJson(Map<String, dynamic> json) =>
    FileVisibilityInfo(
      id: json['id'] as String,
      originalName: json['originalName'] as String,
      visibility: $enumDecode(_$FileVisibilityEnumMap, json['visibility']),
      publicShareToken: json['publicShareToken'] as String?,
      publicShareUrl: json['publicShareUrl'] as String?,
    );

Map<String, dynamic> _$FileVisibilityInfoToJson(FileVisibilityInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'originalName': instance.originalName,
      'visibility': _$FileVisibilityEnumMap[instance.visibility]!,
      'publicShareToken': instance.publicShareToken,
      'publicShareUrl': instance.publicShareUrl,
    };

const _$FileVisibilityEnumMap = {
  FileVisibility.private: 'private',
  FileVisibility.public: 'public',
};

ShareFileRequest _$ShareFileRequestFromJson(Map<String, dynamic> json) =>
    ShareFileRequest(
      userEmail: json['userEmail'] as String,
      accessLevel: $enumDecode(_$AccessLevelEnumMap, json['accessLevel']),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$ShareFileRequestToJson(ShareFileRequest instance) =>
    <String, dynamic>{
      'userEmail': instance.userEmail,
      'accessLevel': _$AccessLevelEnumMap[instance.accessLevel]!,
      'expiresAt': instance.expiresAt?.toIso8601String(),
    };

BulkShareRequest _$BulkShareRequestFromJson(Map<String, dynamic> json) =>
    BulkShareRequest(
      shares: (json['shares'] as List<dynamic>)
          .map((e) => ShareFileRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$BulkShareRequestToJson(BulkShareRequest instance) =>
    <String, dynamic>{
      'shares': instance.shares,
    };

UpdateVisibilityRequest _$UpdateVisibilityRequestFromJson(
        Map<String, dynamic> json) =>
    UpdateVisibilityRequest(
      visibility: $enumDecode(_$FileVisibilityEnumMap, json['visibility']),
      generatePublicLink: json['generatePublicLink'] as bool?,
    );

Map<String, dynamic> _$UpdateVisibilityRequestToJson(
        UpdateVisibilityRequest instance) =>
    <String, dynamic>{
      'visibility': _$FileVisibilityEnumMap[instance.visibility]!,
      'generatePublicLink': instance.generatePublicLink,
    };

SharedFile _$SharedFileFromJson(Map<String, dynamic> json) => SharedFile(
      id: json['id'] as String,
      originalName: json['originalName'] as String,
      fileName: json['fileName'] as String,
      mimeType: json['mimeType'] as String,
      size: (json['size'] as num).toInt(),
      uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      accessLevel: $enumDecode(_$AccessLevelEnumMap, json['accessLevel']),
      sharedBy: json['sharedBy'] as String,
      sharedAt: DateTime.parse(json['sharedAt'] as String),
      isStarred: json['isStarred'] as bool? ?? false,
      isTrashed: json['isTrashed'] as bool? ?? false,
    );

Map<String, dynamic> _$SharedFileToJson(SharedFile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'originalName': instance.originalName,
      'fileName': instance.fileName,
      'mimeType': instance.mimeType,
      'size': instance.size,
      'uploadedAt': instance.uploadedAt.toIso8601String(),
      'accessLevel': _$AccessLevelEnumMap[instance.accessLevel]!,
      'sharedBy': instance.sharedBy,
      'sharedAt': instance.sharedAt.toIso8601String(),
      'isStarred': instance.isStarred,
      'isTrashed': instance.isTrashed,
    };
