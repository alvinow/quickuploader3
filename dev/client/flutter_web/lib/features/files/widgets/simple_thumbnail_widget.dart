import 'package:flutter/material.dart';
import '../models/file_model.dart';
import '../services/file_service.dart';
import '../../../core/cache/cache_manager.dart';
import '../../../shared/widgets/checkerboard_background.dart';
import 'dart:typed_data';

class SimpleThumbnailWidget extends StatefulWidget {
  final FileItem file;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SimpleThumbnailWidget({
    Key? key,
    required this.file,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  }) : super(key: key);

  @override
  State<SimpleThumbnailWidget> createState() => _SimpleThumbnailWidgetState();
}

class _SimpleThumbnailWidgetState extends State<SimpleThumbnailWidget> {
  final CacheManager _cacheManager = CacheManager();
  String? _cacheKey;

  // Cache futures to prevent recreating them on every rebuild
  Future<Uint8List>? _cachedImageFuture;
  Future<Uint8List>? _cachedPdfFuture;

  @override
  void initState() {
    super.initState();
    _generateCacheKey();
  }

  @override
  void didUpdateWidget(covariant SimpleThumbnailWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Clear cache if file ID changed
    if (oldWidget.file.id != widget.file.id) {
      _cachedImageFuture = null;
      _cachedPdfFuture = null;
      _generateCacheKey();
    }
  }

  void _generateCacheKey() {
    _cacheKey = '${widget.file.id}_thumbnail';
  }

  /// Force refresh by clearing cache and regenerating cache key
  void forceRefresh() {
    setState(() {
      _cacheKey = '${widget.file.id}_${DateTime.now().millisecondsSinceEpoch}';
      // Clear cached futures to force reload
      _cachedImageFuture = null;
      _cachedPdfFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // For images, show the actual image using the streaming API
    if (widget.file.isImage && widget.file.supportsImagePreview) {
      return _buildImageThumbnail();
    }

    // For PDFs, try to get the PDF thumbnail
    if (widget.file.isPdf) {
      return _buildPdfThumbnail();
    }

    // For other file types, show icon
    return _buildFileIcon();
  }

  Widget _buildImageThumbnail() {
    // Cache the future to prevent recreating it on rebuilds
    _cachedImageFuture ??= _loadImageThumbnail();

    return FutureBuilder<Uint8List>(
      future: _cachedImageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: widget.width,
            height: widget.height,
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _buildFileIcon();
        }

        return Container(
          width: widget.width,
          height: widget.height,
          child: Center(
            child: CheckerboardBackground(
              squareSize: 16.0,
              child: Image.memory(
                snapshot.data!,
                fit: widget.fit,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPdfThumbnail() {
    // Cache the future to prevent recreating it on rebuilds (fixes flickering on hover!)
    _cachedPdfFuture ??= _loadPdfThumbnail();

    return FutureBuilder<Uint8List>(
      future: _cachedPdfFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: widget.width,
            height: widget.height,
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _buildFileIcon();
        }

        return Container(
          width: widget.width,
          height: widget.height,
          child: Center(
            child: CheckerboardBackground(
              squareSize: 16.0,
              child: Image.memory(
                snapshot.data!,
                fit: widget.fit,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<Uint8List> _loadImageThumbnail() async {
    print('Loading image thumbnail for file: ${widget.file.id}');
    final fileService = FileService();
    return await fileService.downloadFileBytes(widget.file.id, bustCache: false);
  }

  Future<Uint8List> _loadPdfThumbnail() async {
    print('Loading PDF thumbnail for file: ${widget.file.id}');
    final fileService = FileService();
    return await fileService.getPdfThumbnail(
      widget.file.id,
      width: 300,
      height: 400,
      bustCache: false,
    );
  }

  Widget _buildFileIcon() {
    IconData iconData;
    Color color = Colors.grey[600]!;

    if (widget.file.isPdf) {
      iconData = Icons.picture_as_pdf;
      color = Colors.red[600]!;
    } else if (widget.file.isImage) {
      iconData = Icons.image;
      color = Colors.blue[600]!;
    } else if (widget.file.isVideo) {
      iconData = Icons.video_file;
      color = Colors.purple[600]!;
    } else if (widget.file.isText) {
      iconData = Icons.text_snippet;
      color = Colors.orange[600]!;
    } else {
      iconData = Icons.description;
      color = Colors.grey[600]!;
    }

    return Container(
      width: widget.width,
      height: widget.height,
      child: Center(
        child: Icon(
          iconData,
          size: 48,
          color: color,
        ),
      ),
    );
  }

}