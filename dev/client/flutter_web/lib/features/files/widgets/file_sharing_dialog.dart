import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../models/file_model.dart';
import '../providers/file_provider.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/custom_dialog.dart';

class FileSharingDialog extends StatefulWidget {
  final FileItem file;

  const FileSharingDialog({
    super.key,
    required this.file,
  });

  @override
  State<FileSharingDialog> createState() => _FileSharingDialogState();
}

class _FileSharingDialogState extends State<FileSharingDialog> {
  bool _isLoading = false;
  bool _isPublic = false;
  String? _publicShareToken;
  String? _publicShareUrl;

  @override
  void initState() {
    super.initState();
    _isPublic = widget.file.visibility == 'public';
    _publicShareToken = widget.file.publicShareToken;
    if (_publicShareToken != null) {
      _publicShareUrl = '${AppConstants.baseUrl.replaceAll('/api', '')}/public/share/$_publicShareToken';
    }
  }

  Future<void> _updateFileVisibility(bool makePublic) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fileProvider = Provider.of<FileProvider>(context, listen: false);
      
      final result = await fileProvider.updateFileVisibility(
        widget.file.id, 
        makePublic ? 'public' : 'private'
      );

      if (result != null) {
        setState(() {
          _isPublic = makePublic;
          _publicShareToken = result['publicShareToken'];
          if (_publicShareToken != null) {
            _publicShareUrl = '${AppConstants.baseUrl.replaceAll('/api', '')}/public/share/$_publicShareToken';
          } else {
            _publicShareUrl = null;
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(makePublic 
                ? 'File is now public and shareable!' 
                : 'File is now private'
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating file visibility: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied to clipboard!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'Share File',
      child: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // File Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _getFileIcon(widget.file.mimeType),
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.file.originalName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppConstants.getFormattedFileSize(widget.file.size),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Public Sharing Toggle
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isPublic ? Icons.public : Icons.lock,
                          color: _isPublic ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Public Sharing',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Switch(
                          value: _isPublic,
                          onChanged: _isLoading ? null : (value) => _updateFileVisibility(value),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isPublic
                        ? 'This file is publicly accessible. Anyone with the link can view and download it.'
                        : 'This file is private. Only you can access it.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Public Link Section
            if (_isPublic && _publicShareUrl != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.link, color: Colors.blue),
                          const SizedBox(width: 12),
                          Text(
                            'Public Link',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _publicShareUrl!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontFamily: 'monospace',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.copy),
                              onPressed: () => _copyToClipboard(_publicShareUrl!),
                              tooltip: 'Copy link',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _copyToClipboard(_publicShareUrl!),
                              icon: const Icon(Icons.copy),
                              label: const Text('Copy Link'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openShareDialog(),
                              icon: const Icon(Icons.share),
                              label: const Text('Share'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
                const SizedBox(width: 8),
                if (_isLoading)
                  const LoadingButton(
                    text: 'Updating...',
                  )
                else
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
              ],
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
    return Icons.insert_drive_file;
  }

  void _openShareDialog() {
    showDialog(
      context: context,
      builder: (context) => _ShareOptionsDialog(shareUrl: _publicShareUrl!),
    );
  }
}

class _ShareOptionsDialog extends StatelessWidget {
  final String shareUrl;

  const _ShareOptionsDialog({required this.shareUrl});

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'Share Options',
      child: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy Link'),
              subtitle: const Text('Copy the public link to clipboard'),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: shareUrl));
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Link copied to clipboard!')),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Share via Email'),
              subtitle: const Text('Open email client with link'),
              onTap: () {
                // This would open email client in a real web environment
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email sharing would open here')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code),
              title: const Text('Generate QR Code'),
              subtitle: const Text('Create QR code for easy sharing'),
              onTap: () {
                Navigator.of(context).pop();
                _showQrCodeDialog(context, shareUrl);
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showQrCodeDialog(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (context) => CustomDialog(
        title: 'QR Code',
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text('QR Code\n(Would be generated here)', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Scan this QR code to access the file',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}