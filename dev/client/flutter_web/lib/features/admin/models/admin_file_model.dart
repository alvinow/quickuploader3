import 'package:json_annotation/json_annotation.dart';

part 'admin_file_model.g.dart';

@JsonSerializable()
class AdminFile {
  @JsonKey(name: '_id')
  final String id;
  final String originalName;
  final String fileName;
  final String filePath;
  final String mimeType;
  final int size;
  final String checksum;
  final bool isStarred;
  final bool isTrashed;
  final String visibility;
  final DateTime createdAt;
  final DateTime updatedAt;
  final AdminFileUser? userId;
  final String? publicShareToken;
  final DateTime? trashedAt;
  final bool? isEncrypted;
  final Map<String, dynamic>? bookMetadata;

  const AdminFile({
    required this.id,
    required this.originalName,
    required this.fileName,
    required this.filePath,
    required this.mimeType,
    required this.size,
    required this.checksum,
    required this.isStarred,
    required this.isTrashed,
    required this.visibility,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.publicShareToken,
    this.trashedAt,
    this.isEncrypted,
    this.bookMetadata,
  });

  factory AdminFile.fromJson(Map<String, dynamic> json) => _$AdminFileFromJson(json);

  Map<String, dynamic> toJson() => _$AdminFileToJson(this);

  String get fileSizeFormatted {
    if (size < 1024) {
      return '${size} B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  String get fileExtension {
    final parts = originalName.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  bool get isPublic => visibility == 'public';

  String get ownerEmail => userId?.email ?? 'Unknown User';

  String get displayName => originalName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminFile && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'AdminFile{id: $id, originalName: $originalName, mimeType: $mimeType}';
}

@JsonSerializable()
class AdminFileUser {
  @JsonKey(name: '_id')
  final String id;
  final String email;

  const AdminFileUser({
    required this.id,
    required this.email,
  });

  factory AdminFileUser.fromJson(Map<String, dynamic> json) => _$AdminFileUserFromJson(json);

  Map<String, dynamic> toJson() => _$AdminFileUserToJson(this);
}

@JsonSerializable()
class AdminFileListResponse {
  final List<AdminFile> files;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;

  const AdminFileListResponse({
    required this.files,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory AdminFileListResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminFileListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminFileListResponseToJson(this);
}