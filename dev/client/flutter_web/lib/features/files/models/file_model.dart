import 'package:json_annotation/json_annotation.dart';
import 'book_metadata_model.dart';

part 'file_model.g.dart';

@JsonSerializable()
class FileItem {
  final String id;
  final String originalName;
  final String fileName;
  final String mimeType;
  final int size;
  final String? checksum;
  final DateTime uploadedAt;
  final Map<String, dynamic>? metadata;
  final BookMetadata? bookMetadata;
  final bool isStarred;
  final bool isTrashed;
  final DateTime? trashedAt;
  final bool isEncrypted;
  final Map<String, dynamic>? encryptionMetadata;
  final String? visibility;
  final String? publicShareToken;
  final String? userId;

  const FileItem({
    required this.id,
    required this.originalName,
    required this.fileName,
    required this.mimeType,
    required this.size,
    this.checksum,
    required this.uploadedAt,
    this.metadata,
    this.bookMetadata,
    this.isStarred = false,
    this.isTrashed = false,
    this.trashedAt,
    this.isEncrypted = false,
    this.encryptionMetadata,
    this.visibility,
    this.publicShareToken,
    this.userId,
  });

  factory FileItem.fromJson(Map<String, dynamic> json) =>
      _$FileItemFromJson(json);
      
  Map<String, dynamic> toJson() => _$FileItemToJson(this);

  String get formattedSize {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  bool get isImage => mimeType.startsWith('image/');
  bool get isVideo => mimeType.startsWith('video/');
  bool get isPdf => mimeType == 'application/pdf';
  bool get isText => mimeType.startsWith('text/');
  
  // Specific image type checks
  bool get isJpeg => mimeType == 'image/jpeg' || mimeType == 'image/jpg';
  bool get isPng => mimeType == 'image/png';
  bool get isWebp => mimeType == 'image/webp';
  bool get isSvg => mimeType == 'image/svg+xml';
  bool get isGif => mimeType == 'image/gif';
  
  // Specific video type checks
  bool get isMp4 => mimeType == 'video/mp4';
  bool get isMov => mimeType == 'video/quicktime';
  bool get isMpeg => mimeType == 'video/mpeg';
  bool get isAvi => mimeType == 'video/x-msvideo';
  bool get isMkv => mimeType == 'video/x-matroska';
  bool get isWebm => mimeType == 'video/webm';
  bool get isOgv => mimeType == 'video/ogg';
  
  // Check if image supports preview
  bool get supportsImagePreview => isJpeg || isPng || isWebp || isSvg || isGif;
  
  // Check if video supports streaming/preview (web-compatible formats)
  bool get supportsVideoPreview => isMp4 || isWebm || isOgv;
  
  // Check if video needs streaming (larger formats that benefit from range requests)
  bool get requiresStreaming => isVideo && (isMp4 || isMov || isMpeg || isAvi || isMkv || isWebm || isOgv);
  
  // Check if file supports any kind of preview
  bool get supportsPreview => supportsImagePreview || supportsVideoPreview || isPdf;
  
  // Check if file is public
  bool get isPublic => visibility == 'public';
  
  // Check if file has public share token
  bool get hasPublicShareToken => publicShareToken != null && publicShareToken!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  /// Create a copy of this FileItem with some fields replaced
  FileItem copyWith({
    String? id,
    String? originalName,
    String? fileName,
    String? mimeType,
    int? size,
    String? checksum,
    DateTime? uploadedAt,
    Map<String, dynamic>? metadata,
    BookMetadata? bookMetadata,
    bool? isStarred,
    bool? isTrashed,
    DateTime? trashedAt,
    bool? isEncrypted,
    Map<String, dynamic>? encryptionMetadata,
    String? visibility,
    String? publicShareToken,
    String? userId,
  }) {
    return FileItem(
      id: id ?? this.id,
      originalName: originalName ?? this.originalName,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
      checksum: checksum ?? this.checksum,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      metadata: metadata ?? this.metadata,
      bookMetadata: bookMetadata ?? this.bookMetadata,
      isStarred: isStarred ?? this.isStarred,
      isTrashed: isTrashed ?? this.isTrashed,
      trashedAt: trashedAt ?? this.trashedAt,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      encryptionMetadata: encryptionMetadata ?? this.encryptionMetadata,
      visibility: visibility ?? this.visibility,
      publicShareToken: publicShareToken ?? this.publicShareToken,
      userId: userId ?? this.userId,
    );
  }
}

@JsonSerializable()
class UploadResponse {
  final String id;
  final String originalName;
  final String fileName;
  final String mimeType;
  final int size;
  final String checksum;
  final DateTime uploadedAt;

  const UploadResponse({
    required this.id,
    required this.originalName,
    required this.fileName,
    required this.mimeType,
    required this.size,
    required this.checksum,
    required this.uploadedAt,
  });

  factory UploadResponse.fromJson(Map<String, dynamic> json) =>
      _$UploadResponseFromJson(json);
      
  Map<String, dynamic> toJson() => _$UploadResponseToJson(this);
}

class UploadProgress {
  final String fileName;
  final int bytesUploaded;
  final int totalBytes;
  final bool isCompleted;
  final String? error;

  const UploadProgress({
    required this.fileName,
    required this.bytesUploaded,
    required this.totalBytes,
    this.isCompleted = false,
    this.error,
  });

  double get progress => totalBytes > 0 ? bytesUploaded / totalBytes : 0.0;
  
  bool get hasError => error != null;

  UploadProgress copyWith({
    String? fileName,
    int? bytesUploaded,
    int? totalBytes,
    bool? isCompleted,
    String? error,
  }) {
    return UploadProgress(
      fileName: fileName ?? this.fileName,
      bytesUploaded: bytesUploaded ?? this.bytesUploaded,
      totalBytes: totalBytes ?? this.totalBytes,
      isCompleted: isCompleted ?? this.isCompleted,
      error: error ?? this.error,
    );
  }
}