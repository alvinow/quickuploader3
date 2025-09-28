import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:ui' as ui;
import 'dart:convert';

class WebPdfViewer extends StatefulWidget {
  final Uint8List pdfBytes;
  final String fileName;

  const WebPdfViewer({
    Key? key,
    required this.pdfBytes,
    required this.fileName,
  }) : super(key: key);

  @override
  State<WebPdfViewer> createState() => _WebPdfViewerState();
}

class _WebPdfViewerState extends State<WebPdfViewer> {
  bool _isLoading = true;
  String? _error;
  String? _pdfUrl;
  final String _viewerId = 'web-pdf-viewer-${DateTime.now().millisecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    _initializePdf();
  }

  Future<void> _initializePdf() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Convert PDF bytes to base64 data URL
      final base64String = base64Encode(widget.pdfBytes);
      _pdfUrl = 'data:application/pdf;base64,$base64String';

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load PDF: $e';
        _isLoading = false;
      });
    }
  }


  @override
  void dispose() {
    // No cleanup needed for data URLs
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      return _buildErrorView();
    }

    return Column(
      children: [
        _buildToolbar(),
        Expanded(
          child: _buildPdfView(),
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
            'Error Loading PDF',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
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
                onPressed: () {
                  if (_pdfUrl != null) {
                    html.window.open(_pdfUrl!, '_blank');
                  }
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open in New Tab'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _initializePdf,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.picture_as_pdf,
            size: 20,
            color: Colors.red.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'PDF Preview - ${widget.fileName}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen),
            onPressed: _enterFullscreen,
            tooltip: 'Fullscreen',
            iconSize: 20,
          ),
          IconButton(
            icon: const Icon(Icons.open_in_new, size: 20),
            tooltip: 'Open in New Tab',
            onPressed: () {
              if (_pdfUrl != null) {
                html.window.open(_pdfUrl!, '_blank');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPdfView() {
    if (_pdfUrl == null) {
      return const Center(child: Text('PDF URL not available'));
    }

    return Container(
      margin: const EdgeInsets.only(top: 0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        child: _buildPdfIframe(),
      ),
    );
  }

  Widget _buildPdfIframe() {
    try {
      // Register the HTML view factory for the PDF iframe
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory(_viewerId, (int viewId) {
        // Create an iframe with PDF.js viewer for better controls
        final iframe = html.IFrameElement()
          ..src = 'https://mozilla.github.io/pdf.js/web/viewer.html?file=${Uri.encodeComponent(_pdfUrl!)}'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.border = 'none'
          ..style.borderRadius = '0 0 8px 8px'
          ..allowFullscreen = true;
        
        return iframe;
      });
    } catch (e) {
      // Handle registration conflicts gracefully
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      child: HtmlElementView(viewType: _viewerId),
    );
  }

  void _enterFullscreen() {
    try {
      // Find the iframe and make it fullscreen
      final iframe = html.document.querySelector('iframe[src*="pdf.js"]');
      if (iframe != null) {
        if (iframe.requestFullscreen != null) {
          iframe.requestFullscreen();
        }
      }
    } catch (e) {
      // Error entering fullscreen
      // Fallback: open in new tab
      if (_pdfUrl != null) {
        html.window.open(_pdfUrl!, '_blank');
      }
    }
  }
}