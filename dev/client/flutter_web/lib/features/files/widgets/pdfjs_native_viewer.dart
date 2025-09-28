import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:ui' as ui;
import 'dart:js' as js;

class PdfJsNativeViewer extends StatefulWidget {
  final Uint8List pdfBytes;
  final String fileName;

  const PdfJsNativeViewer({
    Key? key,
    required this.pdfBytes,
    required this.fileName,
  }) : super(key: key);

  @override
  State<PdfJsNativeViewer> createState() => _PdfJsNativeViewerState();
}

class _PdfJsNativeViewerState extends State<PdfJsNativeViewer> {
  bool _isLoading = true;
  String? _error;
  String? _pdfUrl;
  int _currentPage = 1;
  int _totalPages = 0;
  double _scale = 1.0;
  final String _viewerId = 'pdfjs-viewer-${DateTime.now().millisecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    _initializePdfJs();
  }

  Future<void> _initializePdfJs() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Create blob URL for the PDF
      final blob = html.Blob([widget.pdfBytes], 'application/pdf');
      _pdfUrl = html.Url.createObjectUrlFromBlob(blob);

      // Load PDF.js if not already loaded
      await _loadPdfJs();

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

  Future<void> _loadPdfJs() async {
    // Check if PDF.js is already loaded
    if (js.context.hasProperty('pdfjsLib')) {
      return;
    }

    // Create script elements to load PDF.js
    final script1 = html.ScriptElement()
      ..src = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js'
      ..type = 'text/javascript';
    
    html.document.head!.children.add(script1);
    
    // Wait for PDF.js to load
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Set worker
    js.context['pdfjsLib']['GlobalWorkerOptions']['workerSrc'] = 
        'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js';
  }

  @override
  void dispose() {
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
            Text('Loading PDF.js...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return _buildErrorView();
    }

    return Column(
      children: [
        _buildCustomToolbar(),
        Expanded(
          child: _buildPdfJsViewer(),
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomToolbar() {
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
              widget.fileName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Navigation controls
          IconButton(
            icon: const Icon(Icons.first_page),
            onPressed: _currentPage > 1 ? () => _goToPage(1) : null,
            tooltip: 'First Page',
            iconSize: 20,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _currentPage > 1 ? _previousPage : null,
            tooltip: 'Previous Page',
            iconSize: 20,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 60),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _totalPages > 0 ? '$_currentPage / $_totalPages' : '-- / --',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _currentPage < _totalPages ? _nextPage : null,
            tooltip: 'Next Page',
            iconSize: 20,
          ),
          IconButton(
            icon: const Icon(Icons.last_page),
            onPressed: _currentPage < _totalPages ? () => _goToPage(_totalPages) : null,
            tooltip: 'Last Page',
            iconSize: 20,
          ),
          const SizedBox(width: 8),
          const VerticalDivider(width: 16),
          // Zoom controls
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: _scale > 0.25 ? _zoomOut : null,
            tooltip: 'Zoom Out',
            iconSize: 20,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 50),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${(_scale * 100).round()}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: _scale < 5.0 ? _zoomIn : null,
            tooltip: 'Zoom In',
            iconSize: 20,
          ),
          IconButton(
            icon: const Icon(Icons.fit_screen),
            onPressed: _fitToWidth,
            tooltip: 'Fit to Width',
            iconSize: 20,
          ),
          IconButton(
            icon: const Icon(Icons.fullscreen),
            onPressed: _enterFullscreen,
            tooltip: 'Fullscreen',
            iconSize: 20,
          ),
          const SizedBox(width: 8),
          const VerticalDivider(width: 16),
          IconButton(
            icon: const Icon(Icons.open_in_new),
            onPressed: () {
              if (_pdfUrl != null) {
                html.window.open(_pdfUrl!, '_blank');
              }
            },
            tooltip: 'Open in New Tab',
            iconSize: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildPdfJsViewer() {
    if (_pdfUrl == null) {
      return const Center(child: Text('PDF URL not available'));
    }

    try {
      // Register the HTML view factory for the PDF.js viewer
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory(_viewerId, (int viewId) {
        final container = html.DivElement()
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.backgroundColor = '#f5f5f5'
          ..style.overflow = 'auto'
          ..style.position = 'relative'
          ..id = 'pdf-container-$viewId';

        final canvas = html.CanvasElement()
          ..style.display = 'block'
          ..style.margin = '0 auto'
          ..style.backgroundColor = 'white'
          ..style.boxShadow = '0 4px 8px rgba(0,0,0,0.1)'
          ..id = 'pdf-canvas-$viewId';

        container.children.add(canvas);

        // Load and render PDF using PDF.js
        _loadPdfWithPdfJs(canvas, viewId);

        return container;
      });
    } catch (e) {
      // PDF.js viewer registration conflict
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        child: HtmlElementView(viewType: _viewerId),
      ),
    );
  }

  void _loadPdfWithPdfJs(html.CanvasElement canvas, int viewId) {
    js.context.callMethod('eval', ['''
      (async function() {
        try {
          const pdfjsLib = window.pdfjsLib;
          if (!pdfjsLib) {
            console.error('PDF.js not loaded');
            return;
          }

          const loadingTask = pdfjsLib.getDocument('$_pdfUrl');
          const pdf = await loadingTask.promise;
          
          // Store PDF reference globally for page navigation
          window.currentPdf_$viewId = pdf;
          window.currentCanvas_$viewId = document.getElementById('pdf-canvas-$viewId');
          window.currentPage_$viewId = 1;
          window.currentScale_$viewId = $_scale;
          
          // Set up Flutter callback for state updates
          window.updateFlutterState_$viewId = function(currentPage, totalPages, scale) {
            try {
              if (window.Flutter && window.Flutter.postMessage) {
                window.Flutter.postMessage(JSON.stringify({
                  type: 'pdf_state_update',
                  viewId: $viewId,
                  currentPage: currentPage,
                  totalPages: totalPages,
                  scale: scale
                }));
              }
            } catch (e) {
              console.log('Flutter callback not available');
            }
          };
          
          // Render first page
          await renderPage_$viewId(1);
          
          // Notify Flutter about total pages
          window.updateFlutterState_$viewId(1, pdf.numPages, $_scale);
          
        } catch (error) {
          console.error('Error loading PDF:', error);
        }
      })();

      async function renderPage_$viewId(pageNumber) {
        const pdf = window.currentPdf_$viewId;
        const canvas = window.currentCanvas_$viewId;
        const scale = window.currentScale_$viewId;
        
        if (!pdf || !canvas) return;
        
        try {
          const page = await pdf.getPage(pageNumber);
          const viewport = page.getViewport({ scale: scale });
          
          canvas.width = viewport.width;
          canvas.height = viewport.height;
          
          const context = canvas.getContext('2d');
          const renderContext = {
            canvasContext: context,
            viewport: viewport
          };
          
          await page.render(renderContext).promise;
          window.currentPage_$viewId = pageNumber;
          
          // Update Flutter state
          if (window.updateFlutterState_$viewId) {
            window.updateFlutterState_$viewId(pageNumber, pdf.numPages, scale);
          }
          
        } catch (error) {
          console.error('Error rendering page:', error);
        }
      }

      window.navigateToPage_$viewId = renderPage_$viewId;
      window.updateScale_$viewId = function(newScale) {
        window.currentScale_$viewId = newScale;
        renderPage_$viewId(window.currentPage_$viewId);
      };
      window.getTotalPages_$viewId = function() {
        return window.currentPdf_$viewId ? window.currentPdf_$viewId.numPages : 0;
      };
    ''']);

    // Set up a timer to get total pages once PDF is loaded
    Future.delayed(const Duration(milliseconds: 1500), () {
      _updatePdfInfo(viewId);
    });
  }

  void _updatePdfInfo(int viewId) {
    try {
      final result = js.context.callMethod('eval', ['window.getTotalPages_$viewId()']);
      final totalPages = result is int ? result : (result is double ? result.toInt() : null);
      if (totalPages != null && totalPages > 0) {
        setState(() {
          _totalPages = totalPages;
        });
      }
    } catch (e) {
      // Error getting PDF info
      // Try again after a longer delay
      Future.delayed(const Duration(milliseconds: 1000), () {
        _updatePdfInfo(viewId);
      });
    }
  }

  void _previousPage() {
    if (_currentPage > 1) {
      _goToPage(_currentPage - 1);
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      _goToPage(_currentPage + 1);
    }
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= _totalPages) {
      try {
        final viewId = _viewerId.split('-').last;
        js.context.callMethod('eval', ['window.navigateToPage_$viewId($page)']);
        setState(() {
          _currentPage = page;
        });
      } catch (e) {
        // Error navigating to page
      }
    }
  }

  void _zoomIn() {
    setState(() {
      _scale = (_scale * 1.25).clamp(0.25, 5.0);
      _updateScale();
    });
  }

  void _zoomOut() {
    setState(() {
      _scale = (_scale / 1.25).clamp(0.25, 5.0);
      _updateScale();
    });
  }

  void _fitToWidth() {
    setState(() {
      _scale = 1.0;
      _updateScale();
    });
  }

  void _enterFullscreen() {
    try {
      final viewId = _viewerId.split('-').last;
      js.context.callMethod('eval', ['''
        const container = document.getElementById('pdf-container-$viewId');
        if (container) {
          if (container.requestFullscreen) {
            container.requestFullscreen();
          } else if (container.webkitRequestFullscreen) {
            container.webkitRequestFullscreen();
          } else if (container.msRequestFullscreen) {
            container.msRequestFullscreen();
          }
        }
      ''']);
    } catch (e) {
      // Error entering fullscreen
    }
  }

  void _updateScale() {
    try {
      final viewId = _viewerId.split('-').last;
      js.context.callMethod('eval', ['window.updateScale_$viewId($_scale)']);
    } catch (e) {
      // Error updating scale
    }
  }
}