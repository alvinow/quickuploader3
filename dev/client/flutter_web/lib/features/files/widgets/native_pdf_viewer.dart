import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:ui' as ui;

class NativePdfViewer extends StatefulWidget {
  final Uint8List pdfBytes;
  final String fileName;

  const NativePdfViewer({
    Key? key,
    required this.pdfBytes,
    required this.fileName,
  }) : super(key: key);

  @override
  State<NativePdfViewer> createState() => _NativePdfViewerState();
}

class _NativePdfViewerState extends State<NativePdfViewer> {
  bool _isLoading = true;
  String? _error;
  String? _pdfUrl;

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

      // Create blob URL for the PDF
      final blob = html.Blob([widget.pdfBytes], 'application/pdf');
      _pdfUrl = html.Url.createObjectUrlFromBlob(blob);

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
    // Cleanup blob URL
    if (_pdfUrl != null) {
      html.Url.revokeObjectUrl(_pdfUrl!);
    }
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
          ],
        ),
      );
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

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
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
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _buildNativePdfElement(),
      ),
    );
  }

  Widget _buildNativePdfElement() {
    // Create a unique ID for the PDF object element
    final pdfViewerId = 'native-pdf-viewer-${widget.fileName.hashCode}-${DateTime.now().millisecondsSinceEpoch}';
    
    try {
      // Register the HTML view factory for the PDF object element
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory(pdfViewerId, (int viewId) {
        // Use object element for better PDF integration
        final objectElement = html.ObjectElement()
          ..data = _pdfUrl!
          ..type = 'application/pdf'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.border = 'none'
          ..style.borderRadius = '8px';
        
        // Add fallback for browsers that don't support object
        objectElement.children.add(
          html.EmbedElement()
            ..src = _pdfUrl!
            ..type = 'application/pdf'
            ..style.width = '100%'
            ..style.height = '100%'
            ..style.border = 'none',
        );
        
        return objectElement;
      });
    } catch (e) {
      // Handle registration conflicts gracefully
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      child: HtmlElementView(viewType: pdfViewerId),
    );
  }
}