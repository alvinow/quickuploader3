import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:convert';
import 'dart:ui' as ui;
import '../models/file_model.dart';
import '../providers/file_provider.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_constants.dart';
import 'simple_native_pdf_viewer.dart';
import 'syncfusion_pdf_viewer.dart';
import 'optimized_pdf_viewer.dart';
import '../../../shared/widgets/checkerboard_background.dart';

class FilePreviewDialog extends StatefulWidget {
  final FileItem file;

  const FilePreviewDialog({Key? key, required this.file}) : super(key: key);

  @override
  State<FilePreviewDialog> createState() => _FilePreviewDialogState();
}

class _FilePreviewDialogState extends State<FilePreviewDialog> {
  String? downloadUrl;
  bool isLoading = true;
  String? error;

  // File size limits to prevent memory crashes
  static const int maxInMemoryFileSize = 10 * 1024 * 1024; // 10MB
  static const int maxPreviewFileSize = 50 * 1024 * 1024; // 50MB

  bool get isLargeFile => widget.file.size > maxInMemoryFileSize;
  bool get isVeryLargeFile => widget.file.size > maxPreviewFileSize;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    // Skip loading for very large files to prevent memory issues
    if (isVeryLargeFile) {
      setState(() {
        isLoading = false;
        error = null;
        downloadUrl = null;
      });
      return;
    }

    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final fileProvider = context.read<FileProvider>();
      final url = await fileProvider.getPreviewUrl(widget.file.id);

      if (url != null) {
        setState(() {
          downloadUrl = url;
        });
      } else {
        setState(() {
          error = 'Failed to get preview URL';
        });
      }
    } catch (e) {
      setState(() {
        error = 'Failed to load preview: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildPreviewContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getFileIcon(),
            color: _getFileColor(),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.file.originalName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${widget.file.formattedSize} • ${widget.file.mimeType}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Download',
            onPressed: _downloadFile,
          ),
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null || downloadUrl == null) {
      return _buildErrorView();
    }

    // Check if the file type is supported for preview
    if (widget.file.isImage) {
      return _buildImagePreview();
    } else if (widget.file.supportsVideoPreview) {
      return _buildVideoPreview();
    } else if (widget.file.isPdf) {
      return _buildPdfPreview();
    } else {
      return _buildUnsupportedPreview();
    }
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Preview not available',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            error ?? 'Unable to load file preview',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _downloadFile,
            icon: const Icon(Icons.download),
            label: const Text('Download File'),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    // For very large files, show warning instead of preview
    if (isVeryLargeFile) {
      return _buildLargeFileWarning();
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Show warning for large files
          if (isLargeFile) _buildLargeFileWarningBanner(),
          Expanded(
            child: InteractiveViewer(
              minScale: 0.1,
              maxScale: 5.0,
              child: Center(
                child: _buildAuthenticatedImage(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthenticatedImage() {
    return FutureBuilder<String>(
      future: isLargeFile
          ? _getStreamingImageUrl()
          : _getAuthenticatedImageBlobUrl(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                isLargeFile ? 'Preparing large image...' : 'Loading image...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          );
        }

        if (snapshot.hasError) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.broken_image,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load image',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                snapshot.error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _openInNewTab(snapshot.data),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open in New Tab'),
              ),
            ],
          );
        }

        if (snapshot.hasData) {
          return CheckerboardBackground(
            squareSize: 20.0,
            child: Image.network(
              snapshot.data!,
              fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isLargeFile
                          ? 'Streaming large image (${_formatBytes(loadingProgress.cumulativeBytesLoaded)}/${_formatBytes(loadingProgress.expectedTotalBytes ?? widget.file.size)})'
                          : 'Loading...',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load image',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The image may be too large or the format is not supported',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _openInNewTab(snapshot.data),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Open in Tab'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _downloadFile,
                        icon: const Icon(Icons.download),
                        label: const Text('Download'),
                      ),
                    ],
                  ),
                ],
              );
            },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildVideoPreview() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _buildVideoPlayer(),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return FutureBuilder<String>(
      future: _getAuthenticatedStreamingUrl(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading video...'),
            ],
          );
        }
        
        if (snapshot.hasError) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load video',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                snapshot.error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          );
        }

        if (snapshot.hasData) {
          return Container(
            constraints: const BoxConstraints(
              maxWidth: 800,
              maxHeight: 600,
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildHtmlVideoElement(snapshot.data!),
                ),
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHtmlVideoElement(String videoUrl) {
    // Create a unique ID for the video element with timestamp to avoid conflicts 
    final videoId = 'video-${widget.file.id}-${DateTime.now().millisecondsSinceEpoch}';
    
    // Register the HTML view factory for the video element
    try {
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory(videoId, (int viewId) {
        final videoElement = html.VideoElement()
          ..src = videoUrl
          ..controls = true
          ..autoplay = false
          ..preload = 'metadata'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.objectFit = 'contain'
          ..style.borderRadius = '8px'
          ..style.backgroundColor = 'black';
        
        return videoElement;
      });
    } catch (e) {
      // Handle registration conflicts gracefully
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: HtmlElementView(viewType: videoId),
      ),
    );
  }

  Widget _buildPdfPreview() {
    // For very large files, show warning instead of preview
    if (isVeryLargeFile) {
      return _buildLargeFileWarning();
    }

    // Show warning for large files with optimized viewer option
    if (isLargeFile) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildLargeFileWarningBanner(),
            // Add optimized viewer button for large files
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: ElevatedButton.icon(
                onPressed: () => _openOptimizedPdfViewer(),
                icon: const Icon(Icons.speed),
                label: const Text('Open Optimized Viewer (Max 250KB per page)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: SyncfusionPdfViewer(
                file: widget.file,
                downloadUrl: downloadUrl!,
              ),
            ),
          ],
        ),
      );
    }

    // For normal sized files, show both options
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Add optimized viewer button for normal files too
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: ElevatedButton.icon(
              onPressed: () => _openOptimizedPdfViewer(),
              icon: const Icon(Icons.speed),
              label: const Text('Open Optimized Viewer (Faster loading)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: SyncfusionPdfViewer(
              file: widget.file,
              downloadUrl: downloadUrl!,
            ),
          ),
        ],
      ),
    );
  }

  void _openOptimizedPdfViewer() async {
    final token = await SecureStorage.getToken();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OptimizedPdfViewer(
          fileId: widget.file.id,
          fileName: widget.file.originalName,
          token: token,
        ),
      ),
    );
  }

  Widget _buildNativePdfViewer() {
    return FutureBuilder<Uint8List>(
      future: _getAuthenticatedPdfBytes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading PDF...'),
              ],
            ),
          );
        }
        
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load PDF',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _openPdfInNewTab,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open in New Tab'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _downloadFile,
                      icon: const Icon(Icons.download),
                      label: const Text('Download'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        if (snapshot.hasData) {
          return SimpleNativePdfViewer(
            pdfBytes: snapshot.data!,
            fileName: widget.file.originalName,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Future<Uint8List> _getAuthenticatedPdfBytes() async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final dioClient = DioClient.instance;
      final response = await dioClient.dio.get(
        '/upload/${widget.file.id}/download',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return Uint8List.fromList(response.data);
      } else {
        throw Exception('Failed to download PDF: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load PDF: $e');
    }
  }

  Widget _buildUnsupportedPreview() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getFileIcon(),
            size: 96,
            color: _getFileColor(),
          ),
          const SizedBox(height: 24),
          Text(
            'Preview not available',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'This file type is not supported for preview',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            widget.file.mimeType,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _downloadFile,
            icon: const Icon(Icons.download),
            label: const Text('Download File'),
          ),
        ],
      ),
    );
  }

  Future<String> _getAuthenticatedImageBlobUrl() async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final dioClient = DioClient.instance;
      final response = await dioClient.dio.get(
        '/upload/${widget.file.id}/download',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final bytes = Uint8List.fromList(response.data);
        final blob = html.Blob([bytes], widget.file.mimeType);
        final url = html.Url.createObjectUrlFromBlob(blob);
        return url;
      } else {
        throw Exception('Failed to download image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load image: $e');
    }
  }

  String _getStreamingUrl() {
    return '${AppConstants.baseUrl}/upload/${widget.file.id}/stream';
  }

  Future<String> _getAuthenticatedToken() async {
    final token = await SecureStorage.getToken();
    if (token == null) {
      throw Exception('No authentication token available');
    }
    return token;
  }

  Future<String> _getAuthenticatedStreamingUrl() async {
    try {
      final fileProvider = context.read<FileProvider>();
      final streamingUrl = await fileProvider.getStreamingUrl(widget.file.id);
      
      if (streamingUrl != null) {
        return streamingUrl;
      } else {
        throw Exception('Failed to get streaming URL');
      }
    } catch (e) {
      throw Exception('Failed to get streaming URL: $e');
    }
  }

  void _openVideoInNewTab(String videoUrl) {
    html.window.open(videoUrl, '_blank');
  }

  IconData _getFileIcon() {
    if (widget.file.isImage) {
      return Icons.image;
    } else if (widget.file.isVideo) {
      return Icons.video_file;
    } else if (widget.file.isPdf) {
      return Icons.picture_as_pdf;
    } else if (widget.file.isText) {
      return Icons.text_snippet;
    } else {
      return Icons.insert_drive_file;
    }
  }

  Color _getFileColor() {
    if (widget.file.isImage) {
      return Colors.blue;
    } else if (widget.file.isVideo) {
      return Colors.red;
    } else if (widget.file.isPdf) {
      return Colors.red.shade700;
    } else if (widget.file.isText) {
      return Colors.green;
    } else {
      return Theme.of(context).colorScheme.primary;
    }
  }

  Future<void> _downloadFile() async {
    try {
      final fileProvider = context.read<FileProvider>();

      // Show downloading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Downloading file...'),
              ],
            ),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Use authenticated download method
      await fileProvider.fileService.authenticatedDownloadFile(
        widget.file.id,
        widget.file.originalName
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download started successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _openPdfInNewTab() async {
    if (downloadUrl != null) {
      html.window.open(downloadUrl!, '_blank');
    }
  }

  // Helper methods for large file handling
  Future<String> _getStreamingImageUrl() async {
    try {
      final fileProvider = context.read<FileProvider>();
      final streamingUrl = await fileProvider.getStreamingUrl(widget.file.id);

      if (streamingUrl != null) {
        return streamingUrl;
      } else {
        // Fallback to download URL with headers
        final token = await SecureStorage.getToken();
        final baseUrl = '${AppConstants.baseUrl}/upload/${widget.file.id}/stream';
        return '$baseUrl?token=$token';
      }
    } catch (e) {
      throw Exception('Failed to get streaming URL: $e');
    }
  }

  Widget _buildLargeFileWarningBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.orange, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Large file (${_formatBytes(widget.file.size)}) - Loading may take time',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.orange.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeFileWarning() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.warning_amber,
            size: 96,
            color: Colors.orange,
          ),
          const SizedBox(height: 24),
          Text(
            'File Too Large for Preview',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            'This file is ${_formatBytes(widget.file.size)} in size.\nPreview is disabled to prevent memory issues.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Maximum preview size: ${_formatBytes(maxPreviewFileSize)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              ElevatedButton.icon(
                onPressed: () => _openInNewTab(downloadUrl),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open in New Tab'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _downloadFile,
                icon: const Icon(Icons.download),
                label: const Text('Download File'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  void _openInNewTab(String? url) {
    if (url != null) {
      html.window.open(url, '_blank');
    } else if (downloadUrl != null) {
      html.window.open(downloadUrl!, '_blank');
    }
  }
}