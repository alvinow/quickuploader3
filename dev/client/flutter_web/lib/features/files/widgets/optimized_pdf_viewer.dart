import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/unified_file_service.dart';
import '../../../core/config/app_config.dart';

class OptimizedPdfViewer extends StatefulWidget {
  final String fileId;
  final String fileName;
  final String? token;

  const OptimizedPdfViewer({
    super.key,
    required this.fileId,
    required this.fileName,
    this.token,
  });

  @override
  State<OptimizedPdfViewer> createState() => _OptimizedPdfViewerState();
}

class _OptimizedPdfViewerState extends State<OptimizedPdfViewer> {
  final UnifiedFileService _fileService = UnifiedFileService();
  final PageController _pageController = PageController();

  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = true;
  String? _error;
  double _scale = 1.0;
  final double _minScale = 0.5;
  final double _maxScale = 3.0;

  @override
  void initState() {
    super.initState();
    _loadPdfInfo();
  }

  Future<void> _loadPdfInfo() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Get PDF information to determine total pages
      final pdfInfo = await _fileService.getPdfInfo(widget.fileId);

      setState(() {
        _totalPages = pdfInfo['pageCount'] ?? 1;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load PDF: $e';
        _isLoading = false;
      });
    }
  }

  String _buildPageImageUrl(int pageNumber) {
    final baseUrl = AppConfig.instance.baseUrl;
    final width = (MediaQuery.of(context).size.width * _scale).round();
    final height = (MediaQuery.of(context).size.height * _scale).round();

    return '$baseUrl/thumbnail/pdf/${widget.fileId}/pages/$pageNumber'
        '?width=$width&height=$height&quality=80';
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      setState(() {
        _currentPage++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= _totalPages) {
      setState(() {
        _currentPage = page;
      });
      _pageController.animateToPage(
        page - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _zoomIn() {
    setState(() {
      _scale = (_scale * 1.2).clamp(_minScale, _maxScale);
    });
  }

  void _zoomOut() {
    setState(() {
      _scale = (_scale / 1.2).clamp(_minScale, _maxScale);
    });
  }

  void _resetZoom() {
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fileName),
        backgroundColor: Colors.grey[800],
        foregroundColor: Colors.white,
        actions: [
          // Zoom controls
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: _scale > _minScale ? _zoomOut : null,
            tooltip: 'Zoom Out',
          ),
          Text(
            '${(_scale * 100).round()}%',
            style: const TextStyle(fontSize: 14),
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: _scale < _maxScale ? _zoomIn : null,
            tooltip: 'Zoom In',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetZoom,
            tooltip: 'Reset Zoom',
          ),
        ],
      ),
      body: Column(
        children: [
          // PDF Content
          Expanded(
            child: _buildPdfContent(),
          ),
          // Navigation Controls
          _buildNavigationControls(),
        ],
      ),
    );
  }

  Widget _buildPdfContent() {
    if (_isLoading) {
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

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Colors.red[300]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPdfInfo,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Container(
      color: Colors.grey[200],
      child: PageView.builder(
        controller: _pageController,
        itemCount: _totalPages,
        onPageChanged: (page) {
          setState(() {
            _currentPage = page + 1;
          });
        },
        itemBuilder: (context, index) {
          final pageNumber = index + 1;
          return _buildPdfPage(pageNumber);
        },
      ),
    );
  }

  Widget _buildPdfPage(int pageNumber) {
    return InteractiveViewer(
      minScale: _minScale,
      maxScale: _maxScale,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: CachedNetworkImage(
            imageUrl: _buildPageImageUrl(pageNumber),
            httpHeaders: widget.token != null
                ? {'Authorization': 'Bearer ${widget.token}'}
                : null,
            placeholder: (context, url) => Container(
              width: 300,
              height: 400,
              color: Colors.white,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Loading page...'),
                  ],
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              width: 300,
              height: 400,
              color: Colors.grey[100],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load page $pageNumber',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationControls() {
    return Container(
      color: Colors.grey[800],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous page button
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: _currentPage > 1 ? _previousPage : null,
            tooltip: 'Previous Page',
          ),

          // Page indicator and input
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Page ',
                  style: TextStyle(color: Colors.white),
                ),
                SizedBox(
                  width: 60,
                  child: TextFormField(
                    initialValue: _currentPage.toString(),
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    onFieldSubmitted: (value) {
                      final page = int.tryParse(value);
                      if (page != null) {
                        _goToPage(page);
                      }
                    },
                  ),
                ),
                Text(
                  ' of $_totalPages',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          // Next page button
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: _currentPage < _totalPages ? _nextPage : null,
            tooltip: 'Next Page',
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}