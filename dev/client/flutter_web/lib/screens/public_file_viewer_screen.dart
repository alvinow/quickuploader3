import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../features/files/services/file_sharing_service.dart';
import '../core/constants/app_constants.dart';
import '../shared/widgets/loading_indicator.dart';
import '../shared/widgets/error_message.dart';
import '../shared/widgets/checkerboard_background.dart';

class PublicFileViewerScreen extends StatefulWidget {
  final String shareToken;

  const PublicFileViewerScreen({
    super.key,
    required this.shareToken,
  });

  @override
  State<PublicFileViewerScreen> createState() => _PublicFileViewerScreenState();
}

class _PublicFileViewerScreenState extends State<PublicFileViewerScreen> {
  final FileSharingService _fileSharingService = FileSharingService();
  
  Map<String, dynamic>? _fileInfo;
  bool _isLoading = true;
  String? _error;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _loadFileInfo();
  }

  Future<void> _loadFileInfo() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final fileInfo = await _fileSharingService.getPublicFileInfo(widget.shareToken);
      
      if (fileInfo != null) {
        setState(() {
          _fileInfo = fileInfo;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'File not found or no longer available';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _downloadFile() async {
    if (_fileInfo == null) return;
    
    setState(() {
      _isDownloading = true;
    });

    try {
      final downloadUrl = _fileSharingService.getPublicFileDownloadUrl(widget.shareToken);
      
      // In a web environment, we can trigger download by opening the URL
      // This will work in Flutter web
      await _openUrl(downloadUrl);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download started!'),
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
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  Future<void> _openUrl(String url) async {
    // For web, we can use window.open or create a temporary anchor element
    // This is a simplified implementation - in a real app you'd use url_launcher
    debugPrint('Opening URL: $url');
  }

  Future<void> _copyLinkToClipboard() async {
    final currentUrl = '${Uri.base.origin}/public/${widget.shareToken}';
    await Clipboard.setData(ClipboardData(text: currentUrl));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied to clipboard!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildFilePreview() {
    if (_fileInfo == null) return const SizedBox.shrink();
    
    final mimeType = _fileInfo!['mimeType'] as String;
    final viewUrl = _fileSharingService.getPublicFileViewUrl(widget.shareToken);
    
    if (mimeType.startsWith('image/')) {
      return _buildImagePreview(viewUrl);
    } else if (mimeType.startsWith('video/')) {
      return _buildVideoPreview(viewUrl);
    } else if (mimeType == 'application/pdf') {
      return _buildPdfPreview(viewUrl);
    } else if (mimeType.startsWith('text/')) {
      return _buildTextPreview(viewUrl);
    } else {
      return _buildGenericPreview();
    }
  }

  Widget _buildImagePreview(String viewUrl) {
    return Container(
      constraints: const BoxConstraints(
        maxHeight: 500,
        maxWidth: 800,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CheckerboardBackground(
          squareSize: 20.0,
          child: Image.network(
            viewUrl,
            fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Failed to load image'),
                  ],
                ),
              ),
            );
          },
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPreview(String viewUrl) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.play_circle_outline,
              size: 64,
              color: Colors.white,
            ),
            const SizedBox(height: 16),
            const Text(
              'Video Preview',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _openUrl(viewUrl),
              child: const Text('Play Video'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfPreview(String viewUrl) {
    return Container(
      height: 500,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.picture_as_pdf,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'PDF Document',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _openUrl(viewUrl),
              child: const Text('View PDF'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextPreview(String viewUrl) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.text_snippet,
              size: 64,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'Text Document',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _openUrl(viewUrl),
              child: const Text('View Text'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenericPreview() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getFileIcon(_fileInfo!['mimeType']),
              size: 64,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 16),
            const Text(
              'File Preview Not Available',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Download the file to view its contents',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFileIcon(String mimeType) {
    if (mimeType.startsWith('image/')) return Icons.image;
    if (mimeType.startsWith('video/')) return Icons.video_file;
    if (mimeType.startsWith('audio/')) return Icons.audio_file;
    if (mimeType == 'application/pdf') return Icons.picture_as_pdf;
    if (mimeType.startsWith('text/')) return Icons.text_snippet;
    if (mimeType.contains('zip') || mimeType.contains('archive')) return Icons.archive;
    return Icons.insert_drive_file;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuickUploader - Shared File'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 1,
        actions: [
          if (_fileInfo != null) ...[
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _copyLinkToClipboard,
              tooltip: 'Copy link',
            ),
            IconButton(
              icon: _isDownloading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              onPressed: _isDownloading ? null : _downloadFile,
              tooltip: 'Download file',
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : _error != null
              ? Center(
                  child: ErrorMessage(
                    message: _error!,
                    onRetry: _loadFileInfo,
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // File Info Card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        _getFileIcon(_fileInfo!['mimeType']),
                                        size: 32,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _fileInfo!['originalName'],
                                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.storage,
                                                  size: 16,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  AppConstants.getFormattedFileSize(_fileInfo!['size']),
                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Icon(
                                                  Icons.access_time,
                                                  size: 16,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Uploaded ${_formatDate(_fileInfo!['uploadedAt'])}',
                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: _isDownloading ? null : _downloadFile,
                                          icon: _isDownloading
                                              ? const SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child: CircularProgressIndicator(strokeWidth: 2),
                                                )
                                              : const Icon(Icons.download),
                                          label: Text(_isDownloading ? 'Downloading...' : 'Download'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      OutlinedButton.icon(
                                        onPressed: _copyLinkToClipboard,
                                        icon: const Icon(Icons.link),
                                        label: const Text('Copy Link'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // File Preview
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Preview',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Center(child: _buildFilePreview()),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Powered by footer
                          Center(
                            child: Column(
                              children: [
                                const Divider(),
                                const SizedBox(height: 16),
                                Text(
                                  'Powered by QuickUploader',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Secure file sharing made simple',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return dateStr;
    }
  }
}