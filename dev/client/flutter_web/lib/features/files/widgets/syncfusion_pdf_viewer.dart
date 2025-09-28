import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:dio/dio.dart';
import 'dart:typed_data';
import 'dart:async';
import 'dart:isolate';
import '../models/file_model.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/network/dio_client.dart';

class SyncfusionPdfViewer extends StatefulWidget {
  final FileItem file;
  final String downloadUrl;

  const SyncfusionPdfViewer({
    Key? key,
    required this.file,
    required this.downloadUrl,
  }) : super(key: key);

  @override
  State<SyncfusionPdfViewer> createState() => _SyncfusionPdfViewerState();
}

class _SyncfusionPdfViewerState extends State<SyncfusionPdfViewer> {
  final PdfViewerController _pdfViewerController = PdfViewerController();
  String? _error;
  bool _isLoading = true;
  int _currentPageNumber = 1;
  int _totalPages = 0;
  Uint8List? _pdfBytes;
  double _downloadProgress = 0.0;
  int _bytesReceived = 0;
  int _totalBytes = 0;
  bool _useStreaming = false;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    _loadPdfWithAuth();
  }

  Future<void> _loadPdfWithAuth() async {
    _cancelToken = CancelToken();

    try {
      setState(() {
        _isLoading = true;
        _error = null;
        _downloadProgress = 0.0;
        _bytesReceived = 0;
        _totalBytes = 0;
      });

      final token = await SecureStorage.getToken();
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final dioClient = DioClient.instance;

      // Check file size first to determine if streaming is needed
      final headResponse = await dioClient.dio.head(
        '/upload/${widget.file.id}/download',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
        cancelToken: _cancelToken,
      );

      final contentLength = int.tryParse(headResponse.headers.value('content-length') ?? '0') ?? 0;
      _useStreaming = contentLength > 50 * 1024 * 1024; // Use streaming for files > 50MB

      if (_useStreaming) {
        await _loadPdfWithStreaming(token, contentLength);
      } else {
        await _loadPdfDirectly(token);
      }

    } catch (e) {
      if (!_cancelToken!.isCancelled) {
        setState(() {
          _error = 'Failed to load PDF: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadPdfDirectly(String token) async {
    final dioClient = DioClient.instance;
    final response = await dioClient.dio.get(
      '/upload/${widget.file.id}/download',
      options: Options(
        responseType: ResponseType.bytes,
        headers: {
          'Authorization': 'Bearer $token',
        },
        receiveTimeout: const Duration(minutes: 10), // Increased timeout
      ),
      cancelToken: _cancelToken,
      onReceiveProgress: (received, total) {
        if (total != -1) {
          setState(() {
            _downloadProgress = received / total;
            _bytesReceived = received;
            _totalBytes = total;
          });
        }
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        _pdfBytes = Uint8List.fromList(response.data);
        _isLoading = false;
        _downloadProgress = 1.0;
      });
    } else {
      throw Exception('Failed to download PDF: ${response.statusCode}');
    }
  }

  Future<void> _loadPdfWithStreaming(String token, int contentLength) async {
    final dioClient = DioClient.instance;
    final chunks = <Uint8List>[];

    setState(() {
      _totalBytes = contentLength;
    });

    final response = await dioClient.dio.get<ResponseBody>(
      '/upload/${widget.file.id}/download',
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'Authorization': 'Bearer $token',
        },
        receiveTimeout: const Duration(minutes: 15), // Extended timeout for large files
      ),
      cancelToken: _cancelToken,
    );

    if (response.statusCode == 200) {
      final stream = response.data!.stream;

      await for (final chunk in stream) {
        if (_cancelToken!.isCancelled) break;

        chunks.add(Uint8List.fromList(chunk));
        _bytesReceived += chunk.length;

        setState(() {
          _downloadProgress = _bytesReceived / _totalBytes;
        });

        // Allow UI to update during streaming
        await Future.delayed(const Duration(milliseconds: 1));
      }

      if (!_cancelToken!.isCancelled) {
        // Combine all chunks efficiently
        final totalLength = chunks.fold<int>(0, (sum, chunk) => sum + chunk.length);
        final combined = Uint8List(totalLength);
        int offset = 0;

        for (final chunk in chunks) {
          combined.setRange(offset, offset + chunk.length, chunk);
          offset += chunk.length;
        }

        setState(() {
          _pdfBytes = combined;
          _isLoading = false;
          _downloadProgress = 1.0;
        });
      }
    } else {
      throw Exception('Failed to stream PDF: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildToolbar(),
        Expanded(
          child: _buildPdfViewer(),
        ),
      ],
    );
  }

  Widget _buildToolbar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              widget.file.originalName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          // Zoom controls
          IconButton(
            icon: const Icon(Icons.zoom_out),
            tooltip: 'Zoom Out',
            onPressed: () {
              _pdfViewerController.zoomLevel =
                  (_pdfViewerController.zoomLevel - 0.25).clamp(0.25, 3.0);
            },
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in),
            tooltip: 'Zoom In',
            onPressed: () {
              _pdfViewerController.zoomLevel =
                  (_pdfViewerController.zoomLevel + 0.25).clamp(0.25, 3.0);
            },
          ),
          IconButton(
            icon: const Icon(Icons.fit_screen),
            tooltip: 'Fit Width',
            onPressed: () {
              _pdfViewerController.zoomLevel = 1.0;
            },
          ),
          const VerticalDivider(),
          // Page navigation
          IconButton(
            icon: const Icon(Icons.first_page),
            tooltip: 'First Page',
            onPressed: _currentPageNumber > 1
                ? () => _pdfViewerController.jumpToPage(1)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.navigate_before),
            tooltip: 'Previous Page',
            onPressed: _currentPageNumber > 1
                ? () => _pdfViewerController.previousPage()
                : null,
          ),
          // Page number display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
            ),
            child: Text(
              '$_currentPageNumber / $_totalPages',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.navigate_next),
            tooltip: 'Next Page',
            onPressed: _currentPageNumber < _totalPages
                ? () => _pdfViewerController.nextPage()
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.last_page),
            tooltip: 'Last Page',
            onPressed: _currentPageNumber < _totalPages
                ? () => _pdfViewerController.jumpToPage(_totalPages)
                : null,
          ),
        ],
      ),
    );
  }


  Widget _buildPdfViewer() {
    if (_error != null) {
      return _buildErrorView();
    }

    if (_pdfBytes == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [
        SfPdfViewer.memory(
          _pdfBytes!,
          controller: _pdfViewerController,
          enableDoubleTapZooming: true,
          enableTextSelection: true,
          canShowScrollHead: true,
          canShowScrollStatus: false,
          canShowPaginationDialog: true,
          pageLayoutMode: PdfPageLayoutMode.continuous,
          scrollDirection: PdfScrollDirection.vertical,
          pageSpacing: 4,
          initialZoomLevel: 1.0,
          interactionMode: PdfInteractionMode.pan,
          enableDocumentLinkAnnotation: false, // Reduce memory usage
          enableHyperlinkNavigation: false, // Reduce memory usage
          onDocumentLoaded: (PdfDocumentLoadedDetails details) {
            setState(() {
              _totalPages = details.document.pages.count;
              _isLoading = false;
            });
          },
          onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
            setState(() {
              _error = details.error;
              _isLoading = false;
            });
          },
          onPageChanged: (PdfPageChangedDetails details) {
            setState(() {
              _currentPageNumber = details.newPageNumber;
            });
          },
          onTextSelectionChanged: (PdfTextSelectionChangedDetails details) {
            if (details.selectedText != null && details.selectedText!.isNotEmpty) {
              // Could add copy to clipboard functionality here
            }
          },
        ),
        if (_isLoading)
          Container(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    child: LinearProgressIndicator(
                      value: _downloadProgress,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _useStreaming
                        ? 'Streaming PDF... ${(_downloadProgress * 100).toStringAsFixed(1)}%'
                        : 'Loading PDF... ${(_downloadProgress * 100).toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_totalBytes > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_formatBytes(_bytesReceived)} / ${_formatBytes(_totalBytes)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      _cancelToken?.cancel('User cancelled download');
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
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
            'Failed to load PDF',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? 'Unknown error occurred',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _error = null;
                _isLoading = true;
              });
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  @override
  void dispose() {
    _cancelToken?.cancel('Widget disposed');
    _pdfViewerController.dispose();
    // Clear PDF bytes to free memory
    _pdfBytes = null;
    super.dispose();
  }
}