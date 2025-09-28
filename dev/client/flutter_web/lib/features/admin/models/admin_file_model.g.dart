// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_file_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminFile _$AdminFileFromJson(Map<String, dynamic> json) => AdminFile(
      id: json['_id'] as String,
      originalName: json['originalName'] as String,
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      mimeType: json['mimeType'] as String,
      size: (json['size'] as num).toInt(),
      checksum: json['checksum'] as String,
      isStarred: json['isStarred'] as bool,
      isTrashed: json['isTrashed'] as bool,
      visibility: json['visibility'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      userId: json['userId'] == null
          ? null
          : AdminFileUser.fromJson(json['userId'] as Map<String, dynamic>),
      publicShareToken: json['publicShareToken'] as String?,
      trashedAt: json['trashedAt'] == null
          ? null
          : DateTime.parse(json['trashedAt'] as String),
      isEncrypted: json['isEncrypted'] as bool?,
      bookMetadata: json['bookMetadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$AdminFileToJson(AdminFile instance) => <String, dynamic>{
      '_id': instance.id,
      'originalName': instance.originalName,
      'fileName': instance.fileName,
      'filePath': instance.filePath,
      'mimeType': instance.mimeType,
      'size': instance.size,
      'checksum': instance.checksum,
      'isStarred': instance.isStarred,
      'isTrashed': instance.isTrashed,
      'visibility': instance.visibility,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'userId': instance.userId,
      'publicShareToken': instance.publicShareToken,
      'trashedAt': instance.trashedAt?.toIso8601String(),
      'isEncrypted': instance.isEncrypted,
      'bookMetadata': instance.bookMetadata,
    };

AdminFileUser _$AdminFileUserFromJson(Map<String, dynamic> json) =>
    AdminFileUser(
      id: json['_id'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$AdminFileUserToJson(AdminFileUser instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'email': instance.email,
    };

AdminFileListResponse _$AdminFileListResponseFromJson(
        Map<String, dynamic> json) =>
    AdminFileListResponse(
      files: (json['files'] as List<dynamic>)
          .map((e) => AdminFile.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$AdminFileListResponseToJson(
        AdminFileListResponse instance) =>
    <String, dynamic>{
      'files': instance.files,
      'total': instance.total,
      'page': instance.page,
      'pageSize': instance.pageSize,
      'totalPages': instance.totalPages,
    };
