import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'access_control_model.g.dart';

// Access Level Enum to match backend
enum AccessLevel {
  @JsonValue('view')
  view,
  @JsonValue('download') 
  download,
  @JsonValue('edit')
  edit,
  @JsonValue('share')
  share,
  @JsonValue('owner')
  owner,
}

extension AccessLevelExtension on AccessLevel {
  String get displayName {
    switch (this) {
      case AccessLevel.view:
        return 'View';
      case AccessLevel.download:
        return 'Download';
      case AccessLevel.edit:
        return 'Edit';
      case AccessLevel.share:
        return 'Share';
      case AccessLevel.owner:
        return 'Owner';
    }
  }

  String get description {
    switch (this) {
      case AccessLevel.view:
        return 'Can view files';
      case AccessLevel.download:
        return 'Can view and download files';
      case AccessLevel.edit:
        return 'Can view, download, and edit files';
      case AccessLevel.share:
        return 'Can view, download, edit, and share files';
      case AccessLevel.owner:
        return 'Full control over files';
    }
  }

  IconData get icon {
    switch (this) {
      case AccessLevel.view:
        return Icons.visibility;
      case AccessLevel.download:
        return Icons.download;
      case AccessLevel.edit:
        return Icons.edit;
      case AccessLevel.share:
        return Icons.share;
      case AccessLevel.owner:
        return Icons.admin_panel_settings;
    }
  }

  Color get color {
    switch (this) {
      case AccessLevel.view:
        return Colors.blue;
      case AccessLevel.download:
        return Colors.green;
      case AccessLevel.edit:
        return Colors.orange;
      case AccessLevel.share:
        return Colors.purple;
      case AccessLevel.owner:
        return Colors.red;
    }
  }

  // Permission hierarchy - returns all permissions included in this level
  List<AccessLevel> get includedPermissions {
    switch (this) {
      case AccessLevel.view:
        return [AccessLevel.view];
      case AccessLevel.download:
        return [AccessLevel.view, AccessLevel.download];
      case AccessLevel.edit:
        return [AccessLevel.view, AccessLevel.edit];
      case AccessLevel.share:
        return [AccessLevel.view, AccessLevel.edit, AccessLevel.share];
      case AccessLevel.owner:
        return [AccessLevel.view, AccessLevel.download, AccessLevel.edit, AccessLevel.share, AccessLevel.owner];
    }
  }
}

// File Visibility Enum
enum FileVisibility {
  @JsonValue('private')
  private,
  @JsonValue('public')
  public,
}

extension FileVisibilityExtension on FileVisibility {
  String get displayName {
    switch (this) {
      case FileVisibility.private:
        return 'Private';
      case FileVisibility.public:
        return 'Public';
    }
  }

  String get description {
    switch (this) {
      case FileVisibility.private:
        return 'Only people with access can view';
      case FileVisibility.public:
        return 'Anyone with the link can view';
    }
  }

  IconData get icon {
    switch (this) {
      case FileVisibility.private:
        return Icons.lock;
      case FileVisibility.public:
        return Icons.public;
    }
  }

  Color get color {
    switch (this) {
      case FileVisibility.private:
        return Colors.grey;
      case FileVisibility.public:
        return Colors.green;
    }
  }
}

// File Permission Model
@JsonSerializable()
class FilePermission {
  final String id;
  final String fileId;
  final String userId;
  final String userEmail;
  final String userName;
  final AccessLevel accessLevel;
  final String grantedBy;
  final DateTime grantedAt;
  final DateTime? expiresAt;
  final bool isActive;

  const FilePermission({
    required this.id,
    required this.fileId,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.accessLevel,
    required this.grantedBy,
    required this.grantedAt,
    this.expiresAt,
    this.isActive = true,
  });

  factory FilePermission.fromJson(Map<String, dynamic> json) =>
      _$FilePermissionFromJson(json);

  Map<String, dynamic> toJson() => _$FilePermissionToJson(this);

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isValid => isActive && !isExpired;
}

// File Visibility Info Model
@JsonSerializable()
class FileVisibilityInfo {
  final String id;
  final String originalName;
  final FileVisibility visibility;
  final String? publicShareToken;
  final String? publicShareUrl;

  const FileVisibilityInfo({
    required this.id,
    required this.originalName,
    required this.visibility,
    this.publicShareToken,
    this.publicShareUrl,
  });

  factory FileVisibilityInfo.fromJson(Map<String, dynamic> json) =>
      _$FileVisibilityInfoFromJson(json);

  Map<String, dynamic> toJson() => _$FileVisibilityInfoToJson(this);

  bool get isPublic => visibility == FileVisibility.public;
  bool get hasPublicLink => publicShareToken != null && publicShareUrl != null;
}

// Share File Request Model
@JsonSerializable()
class ShareFileRequest {
  final String userEmail;
  final AccessLevel accessLevel;
  final DateTime? expiresAt;

  const ShareFileRequest({
    required this.userEmail,
    required this.accessLevel,
    this.expiresAt,
  });

  factory ShareFileRequest.fromJson(Map<String, dynamic> json) =>
      _$ShareFileRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ShareFileRequestToJson(this);
}

// Bulk Share Request Model
@JsonSerializable()
class BulkShareRequest {
  final List<ShareFileRequest> shares;

  const BulkShareRequest({
    required this.shares,
  });

  factory BulkShareRequest.fromJson(Map<String, dynamic> json) =>
      _$BulkShareRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BulkShareRequestToJson(this);
}

// Update Visibility Request Model
@JsonSerializable()
class UpdateVisibilityRequest {
  final FileVisibility visibility;
  final bool? generatePublicLink;

  const UpdateVisibilityRequest({
    required this.visibility,
    this.generatePublicLink,
  });

  factory UpdateVisibilityRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateVisibilityRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateVisibilityRequestToJson(this);
}

// Shared File Model (for "Shared With Me" feature)
@JsonSerializable()
class SharedFile {
  final String id;
  final String originalName;
  final String fileName;
  final String mimeType;
  final int size;
  final DateTime uploadedAt;
  final AccessLevel accessLevel;
  final String sharedBy;
  final DateTime sharedAt;
  final bool isStarred;
  final bool isTrashed;

  const SharedFile({
    required this.id,
    required this.originalName,
    required this.fileName,
    required this.mimeType,
    required this.size,
    required this.uploadedAt,
    required this.accessLevel,
    required this.sharedBy,
    required this.sharedAt,
    this.isStarred = false,
    this.isTrashed = false,
  });

  factory SharedFile.fromJson(Map<String, dynamic> json) =>
      _$SharedFileFromJson(json);

  Map<String, dynamic> toJson() => _$SharedFileToJson(this);

  String get formattedSize {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    if (size < 1024 * 1024 * 1024) return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  bool get canEdit => [AccessLevel.edit, AccessLevel.share, AccessLevel.owner].contains(accessLevel);
  bool get canShare => [AccessLevel.share, AccessLevel.owner].contains(accessLevel);
  bool get canDownload => [AccessLevel.download, AccessLevel.edit, AccessLevel.share, AccessLevel.owner].contains(accessLevel);
}