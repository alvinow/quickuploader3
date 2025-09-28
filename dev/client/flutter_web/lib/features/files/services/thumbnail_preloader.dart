import 'dart:async';
import 'dart:typed_data';
import '../models/file_model.dart';
import 'unified_file_service.dart';

/// Service for preloading thumbnails in the background
class ThumbnailPreloader {
  static final ThumbnailPreloader _instance = ThumbnailPreloader._internal();
  factory ThumbnailPreloader() => _instance;
  ThumbnailPreloader._internal();

  // Cache functionality removed - direct thumbnail loading
  final UnifiedFileService _fileService = UnifiedFileService();
  final Set<String> _preloadingFiles = <String>{};
  final Set<String> _preloadedFiles = <String>{};
  
  /// Preload thumbnails for a list of files
  Future<void> preloadThumbnails(List<FileItem> files) async {
    // Direct thumbnail loading without caching
    
    // Filter files that need preloading (images and PDFs)
    final filesToPreload = files.where((file) => 
      ((file.isImage && file.supportsImagePreview) || file.isPdf) && 
      !_preloadedFiles.contains(file.id) && 
      !_preloadingFiles.contains(file.id)
    ).toList();

    if (filesToPreload.isEmpty) return;

    // Start preloading in batches to avoid overwhelming the server
    const batchSize = 3;
    for (int i = 0; i < filesToPreload.length; i += batchSize) {
      final batch = filesToPreload.skip(i).take(batchSize);
      await Future.wait(
        batch.map((file) => _preloadSingleThumbnail(file)),
        eagerError: false, // Continue even if some fail
      );
      
      // Small delay between batches to be respectful to the server
      if (i + batchSize < filesToPreload.length) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  /// Preload a single thumbnail
  Future<void> _preloadSingleThumbnail(FileItem file) async {
    if (_preloadingFiles.contains(file.id) || _preloadedFiles.contains(file.id)) {
      return;
    }

    _preloadingFiles.add(file.id);

    try {
      // Use different cache keys for PDFs
      String cacheKey = file.id;
      if (file.isPdf) {
        cacheKey = '${file.id}_pdf_thumb';
      }
      
      // Load thumbnail directly (no caching)

      // Download and cache the thumbnail
      Uint8List imageBytes;
      String mimeType;
      
      if (file.isPdf) {
        // Get PDF thumbnail
        imageBytes = await _fileService.getPdfThumbnail(
          file.id,
          width: 300,
          height: 400,
        );
        mimeType = 'image/png'; // PDF thumbnails are always PNG
      } else {
        // Get regular image
        imageBytes = await _fileService.downloadFileBytes(file.id);
        mimeType = file.mimeType;
      }
      
      // Thumbnail loaded successfully (no caching)

      _preloadedFiles.add(file.id);
    } catch (e) {
      // If preloading fails, we'll try again later
    } finally {
      _preloadingFiles.remove(file.id);
    }
  }

  /// Check if a thumbnail is preloaded
  bool isThumbnailPreloaded(String fileId) {
    return _preloadedFiles.contains(fileId);
  }

  /// Clear preload status (useful when files are updated)
  void clearPreloadStatus() {
    _preloadingFiles.clear();
    _preloadedFiles.clear();
  }

  /// Get preloading statistics
  PreloadStats getStats() {
    return PreloadStats(
      preloadedCount: _preloadedFiles.length,
      preloadingCount: _preloadingFiles.length,
    );
  }
}

/// Statistics for thumbnail preloading
class PreloadStats {
  final int preloadedCount;
  final int preloadingCount;

  PreloadStats({
    required this.preloadedCount,
    required this.preloadingCount,
  });
}