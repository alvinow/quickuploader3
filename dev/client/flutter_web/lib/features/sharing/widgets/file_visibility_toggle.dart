import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/access_control_model.dart';
import '../providers/access_control_provider.dart';

class FileVisibilityToggle extends StatefulWidget {
  final String fileId;
  final FileVisibilityInfo? initialVisibility;
  final VoidCallback? onVisibilityChanged;

  const FileVisibilityToggle({
    Key? key,
    required this.fileId,
    this.initialVisibility,
    this.onVisibilityChanged,
  }) : super(key: key);

  @override
  State<FileVisibilityToggle> createState() => _FileVisibilityToggleState();
}

class _FileVisibilityToggleState extends State<FileVisibilityToggle> {
  FileVisibilityInfo? _visibilityInfo;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _visibilityInfo = widget.initialVisibility;
    if (_visibilityInfo == null) {
      _loadVisibilityInfo();
    }
  }

  Future<void> _loadVisibilityInfo() async {
    final provider = context.read<AccessControlProvider>();
    await provider.loadFileVisibility(widget.fileId);
    setState(() {
      _visibilityInfo = provider.currentFileVisibility;
    });
  }

  Future<void> _updateVisibility(FileVisibility newVisibility) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    final provider = context.read<AccessControlProvider>();
    final success = await provider.updateFileVisibility(widget.fileId, newVisibility);

    if (success) {
      setState(() {
        _visibilityInfo = provider.currentFileVisibility;
      });
      widget.onVisibilityChanged?.call();
      
      if (newVisibility == FileVisibility.public && _visibilityInfo?.hasPublicLink == true) {
        _showPublicLinkDialog();
      }
    } else {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to update visibility'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() {
      _isUpdating = false;
    });
  }

  void _showPublicLinkDialog() {
    if (_visibilityInfo?.publicShareUrl == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.public, color: Colors.green),
            SizedBox(width: 8),
            Text('File is now public'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Anyone with this link can view the file:'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _visibilityInfo!.publicShareUrl!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _copyToClipboard(_visibilityInfo!.publicShareUrl!),
                    icon: const Icon(Icons.copy, size: 18),
                    tooltip: 'Copy link',
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_visibilityInfo == null) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _visibilityInfo!.visibility.color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _visibilityInfo!.visibility.icon,
            size: 16,
            color: _visibilityInfo!.visibility.color,
          ),
          const SizedBox(width: 6),
          Text(
            _visibilityInfo!.visibility.displayName,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: _visibilityInfo!.visibility.color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          if (_isUpdating)
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            )
          else
            PopupMenuButton<FileVisibility>(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.arrow_drop_down,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              tooltip: 'Change visibility',
              itemBuilder: (context) => FileVisibility.values.map((visibility) {
                final isSelected = visibility == _visibilityInfo!.visibility;
                return PopupMenuItem<FileVisibility>(
                  value: visibility,
                  child: Row(
                    children: [
                      Icon(
                        visibility.icon,
                        size: 16,
                        color: isSelected 
                          ? visibility.color 
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              visibility.displayName,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                color: isSelected 
                                  ? visibility.color 
                                  : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              visibility.description,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check,
                          size: 16,
                          color: visibility.color,
                        ),
                    ],
                  ),
                );
              }).toList(),
              onSelected: (visibility) {
                if (visibility != _visibilityInfo!.visibility) {
                  _updateVisibility(visibility);
                }
              },
            ),
        ],
      ),
    );
  }
}

// Compact version for use in file lists
class CompactFileVisibilityIndicator extends StatelessWidget {
  final FileVisibility visibility;
  final VoidCallback? onTap;

  const CompactFileVisibilityIndicator({
    Key? key,
    required this.visibility,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: visibility.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: visibility.color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                visibility.icon,
                size: 12,
                color: visibility.color,
              ),
              const SizedBox(width: 4),
              Text(
                visibility.displayName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: visibility.color,
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}