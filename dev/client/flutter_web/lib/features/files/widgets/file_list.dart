import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../providers/file_provider.dart';
import '../models/file_model.dart';
import '../../../core/storage/secure_storage.dart';
import 'file_preview_dialog.dart';
import 'file_sharing_dialog.dart';
import '../../sharing/widgets/file_properties_dialog.dart';

class FileList extends StatelessWidget {
  const FileList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<FileProvider>(
      builder: (context, fileProvider, child) {
        if (fileProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (fileProvider.error != null) {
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
                  'Error loading files',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  fileProvider.error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => fileProvider.refreshFiles(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (!fileProvider.hasFiles) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.folder_open_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  'No files uploaded yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload your first file to get started',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          );
        }

        final isMobile = ResponsiveBreakpoints.of(context).isMobile;
        
        return RefreshIndicator(
          onRefresh: fileProvider.refreshFiles,
          child: isMobile
              ? ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: fileProvider.files.length,
                  itemBuilder: (context, index) {
                    final file = fileProvider.files[index];
                    return _MobileFileCard(file: file);
                  },
                )
              : ListView.builder(
                  itemCount: fileProvider.files.length,
                  itemBuilder: (context, index) {
                    final file = fileProvider.files[index];
                    return _FileListItem(file: file);
                  },
                ),
        );
      },
    );
  }
}

class _FileListItem extends StatelessWidget {
  final FileItem file;

  const _FileListItem({required this.file});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: _buildFileIcon(context),
        title: Text(
          file.originalName,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${file.formattedSize} • ${_formatDate(file.uploadedAt)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            Text(
              file.mimeType,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(file.isStarred ? Icons.star : Icons.star_border),
              onPressed: () => _toggleStarred(context, file),
              tooltip: file.isStarred ? 'Remove from starred' : 'Add to starred',
              color: file.isStarred ? Colors.amber : null,
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _showShareDialog(context, file),
              tooltip: 'Share',
              color: Colors.blue,
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showPropertiesDialog(context, file),
              tooltip: 'Properties',
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showRenameDialog(context, file),
              tooltip: 'Rename',
            ),
            if (file.supportsPreview)
              IconButton(
                icon: Icon(file.isVideo ? Icons.play_circle_filled : Icons.visibility),
                onPressed: () => _showPreview(context, file),
                tooltip: file.isVideo ? 'Play Video' : 'Preview',
                color: file.isVideo ? Colors.red.shade600 : null,
              ),
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () => _downloadFile(context, file),
              tooltip: 'Download',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _showMoveToTrashDialog(context, file),
              tooltip: 'Move to trash',
            ),
          ],
        ),
        isThreeLine: true,
        onTap: () => _previewOrDownloadFile(context, file),
      ),
    );
  }

  void _showPreview(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (context) => FilePreviewDialog(file: file),
    );
  }

  Future<void> _downloadFile(BuildContext context, FileItem file) async {
    try {
      final fileProvider = context.read<FileProvider>();

      // Show downloading indicator
      if (context.mounted) {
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
      await fileProvider.fileService.authenticatedDownloadFile(file.id, file.originalName);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download started successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _previewOrDownloadFile(BuildContext context, FileItem file) {
    if (file.supportsPreview) {
      _showPreview(context, file);
    } else {
      _downloadFile(context, file);
    }
  }

  void _showMoveToTrashDialog(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Move to trash?'),
          content: Text('Are you sure you want to move "${file.originalName}" to trash?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await context.read<FileProvider>().moveToTrash(file.id);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success 
                          ? 'File moved to trash'
                          : 'Failed to move file to trash',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Move to trash'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFileIcon(BuildContext context) {
    IconData iconData;
    Color color = Theme.of(context).colorScheme.primary;

    if (file.isImage) {
      iconData = Icons.image;
      color = Colors.blue;
    } else if (file.isVideo) {
      iconData = Icons.video_file;
      color = Colors.red;
    } else if (file.isPdf) {
      iconData = Icons.picture_as_pdf;
      color = Colors.red.shade700;
    } else if (file.isText) {
      iconData = Icons.text_snippet;
      color = Colors.green;
    } else {
      iconData = Icons.insert_drive_file;
    }

    return Stack(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(iconData, color: color),
        ),
        if (file.isPublic)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.public,
                size: 10,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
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
  }

  Future<void> _toggleStarred(BuildContext context, FileItem file) async {
    final success = await context.read<FileProvider>().toggleStarred(file.id);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
              ? (file.isStarred ? 'Removed from starred' : 'Added to starred')
              : 'Failed to update file',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _showRenameDialog(BuildContext context, FileItem file) {
    final controller = TextEditingController(text: file.originalName);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Rename File'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'File name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.isEmpty || newName == file.originalName) {
                  Navigator.of(context).pop();
                  return;
                }
                
                Navigator.of(context).pop();
                final success = await context.read<FileProvider>().renameFile(file.id, newName);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success 
                          ? 'File renamed successfully'
                          : 'Failed to rename file',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Rename'),
            ),
          ],
        );
      },
    );
  }

  void _showShareDialog(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (context) => FileSharingDialog(file: file),
    );
  }

  void _showPropertiesDialog(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (context) => FilePropertiesDialog(file: file),
    );
  }
}

class _MobileFileCard extends StatelessWidget {
  final FileItem file;

  const _MobileFileCard({required this.file});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildFileIcon(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.originalName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${file.formattedSize} • ${_formatDate(file.uploadedAt)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      Text(
                        file.mimeType,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      value: 'star',
                      child: Row(
                        children: [
                          Icon(
                            file.isStarred ? Icons.star : Icons.star_border, 
                            size: 18,
                            color: file.isStarred ? Colors.amber : null,
                          ),
                          const SizedBox(width: 8),
                          Text(file.isStarred ? 'Remove from starred' : 'Add to starred'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'share',
                      child: const Row(
                        children: [
                          Icon(Icons.share, size: 18, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('Share'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'properties',
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Properties'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'rename',
                      child: const Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Rename'),
                        ],
                      ),
                    ),
                    if (file.supportsPreview)
                      PopupMenuItem<String>(
                        value: 'preview',
                        child: Row(
                          children: [
                            Icon(
                              file.isVideo ? Icons.play_circle_filled : Icons.visibility,
                              size: 18,
                              color: file.isVideo ? Colors.red.shade600 : null,
                            ),
                            const SizedBox(width: 8),
                            Text(file.isVideo ? 'Play Video' : 'Preview'),
                          ],
                        ),
                      ),
                    PopupMenuItem<String>(
                      value: 'download',
                      child: const Row(
                        children: [
                          Icon(Icons.download, size: 18),
                          SizedBox(width: 8),
                          Text('Download'),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      value: 'trash',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: Theme.of(context).colorScheme.error),
                          const SizedBox(width: 8),
                          Text('Move to Trash', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) => _handleMenuAction(context, value),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (file.supportsPreview)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showPreview(context, file),
                      icon: Icon(
                        file.isVideo ? Icons.play_circle_filled : Icons.visibility,
                        color: file.isVideo ? Colors.red.shade600 : null,
                      ),
                      label: Text(file.isVideo ? 'Play Video' : 'Preview'),
                    ),
                  ),
                if (file.supportsPreview) const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadFile(context, file),
                    icon: const Icon(Icons.download),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileIcon(BuildContext context) {
    IconData iconData;
    Color color = Theme.of(context).colorScheme.primary;

    if (file.isImage) {
      iconData = Icons.image;
      color = Colors.blue;
    } else if (file.isVideo) {
      iconData = Icons.video_file;
      color = Colors.red;
    } else if (file.isPdf) {
      iconData = Icons.picture_as_pdf;
      color = Colors.red.shade700;
    } else if (file.isText) {
      iconData = Icons.text_snippet;
      color = Colors.green;
    } else {
      iconData = Icons.insert_drive_file;
    }

    return Stack(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(iconData, color: color),
        ),
        if (file.isPublic)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.public,
                size: 10,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  String _formatDate(DateTime date) {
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
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'star':
        _toggleStarred(context, file);
        break;
      case 'share':
        _showShareDialog(context, file);
        break;
      case 'properties':
        _showPropertiesDialog(context, file);
        break;
      case 'rename':
        _showRenameDialog(context, file);
        break;
      case 'preview':
        _showPreview(context, file);
        break;
      case 'download':
        _downloadFile(context, file);
        break;
      case 'trash':
        _showMoveToTrashDialog(context, file);
        break;
    }
  }

  Future<void> _toggleStarred(BuildContext context, FileItem file) async {
    final success = await context.read<FileProvider>().toggleStarred(file.id);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
              ? (file.isStarred ? 'Removed from starred' : 'Added to starred')
              : 'Failed to update file',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _showRenameDialog(BuildContext context, FileItem file) {
    final controller = TextEditingController(text: file.originalName);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Rename File'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'File name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.isEmpty || newName == file.originalName) {
                  Navigator.of(context).pop();
                  return;
                }
                
                Navigator.of(context).pop();
                final success = await context.read<FileProvider>().renameFile(file.id, newName);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success 
                          ? 'File renamed successfully'
                          : 'Failed to rename file',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Rename'),
            ),
          ],
        );
      },
    );
  }

  void _showMoveToTrashDialog(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Move to trash?'),
          content: Text('Are you sure you want to move "${file.originalName}" to trash?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await context.read<FileProvider>().moveToTrash(file.id);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success 
                          ? 'File moved to trash'
                          : 'Failed to move file to trash',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Move to Trash'),
            ),
          ],
        );
      },
    );
  }

  void _showPreview(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (context) => FilePreviewDialog(file: file),
    );
  }

  Future<void> _downloadFile(BuildContext context, FileItem file) async {
    try {
      final fileProvider = context.read<FileProvider>();

      // Show downloading indicator
      if (context.mounted) {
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
      await fileProvider.fileService.authenticatedDownloadFile(file.id, file.originalName);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download started successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showShareDialog(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (context) => FileSharingDialog(file: file),
    );
  }

  void _showPropertiesDialog(BuildContext context, FileItem file) {
    showDialog(
      context: context,
      builder: (context) => FilePropertiesDialog(file: file),
    );
  }
}