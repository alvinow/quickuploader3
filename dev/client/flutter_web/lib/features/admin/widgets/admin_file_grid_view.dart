import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'dart:html' as html;
import '../providers/admin_file_provider.dart';
import '../../files/models/file_model.dart';
import '../../../core/storage/secure_storage.dart';
import '../../upload/providers/upload_provider.dart';
import '../../upload/widgets/web_file_picker.dart';
import '../../files/widgets/file_preview_dialog.dart';
import '../../files/widgets/book_metadata_dialog.dart';
import '../../sharing/widgets/share_link_generator.dart';
import '../../sharing/widgets/permission_management_dialog.dart';
import '../../files/widgets/simple_thumbnail_widget.dart';

class AdminFileGridView extends StatelessWidget {
  const AdminFileGridView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminFileProvider>(
      builder: (context, adminFileProvider, child) {
        if (adminFileProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (adminFileProvider.error != null) {
          return _buildErrorState(context, adminFileProvider);
        }

        if (!adminFileProvider.hasFiles) {
          return _buildEmptyState(context);
        }

        return _buildGridView(context, adminFileProvider.files);
      },
    );
  }

  Widget _buildErrorState(BuildContext context, AdminFileProvider adminFileProvider) {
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
            'Error loading admin files',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            adminFileProvider.error!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => adminFileProvider.refreshFiles(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(
              Icons.admin_panel_settings,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No files found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'No files have been uploaded by any users yet',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(BuildContext context, List<FileItem> files) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final crossAxisCount = isMobile ? 2 : (ResponsiveBreakpoints.of(context).isTablet ? 3 : 4);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 326 / 500, // 326:500 ratio = 0.652
      ),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return AdminFileGridCard(file: file);
      },
    );
  }
}

class AdminFileGridCard extends StatefulWidget {
  final FileItem file;

  const AdminFileGridCard({Key? key, required this.file}) : super(key: key);

  @override
  State<AdminFileGridCard> createState() => _AdminFileGridCardState();
}

class _AdminFileGridCardState extends State<AdminFileGridCard> {
  bool _isHovered = false;
  bool _isSelected = false;

  @override
  Widget build(BuildContext context) {
    return ContextMenuRegion(
      contextMenu: ContextMenu(
        entries: [
          MenuItem(
            label: 'Download',
            icon: Icons.download,
            onSelected: () => _handleMenuAction('download'),
          ),
          MenuItem(
            label: 'Metadata',
            icon: Icons.info_outline,
            onSelected: () => _handleMenuAction('metadata'),
          ),
          MenuItem(
            label: 'Admin Actions',
            icon: Icons.admin_panel_settings,
            onSelected: () => _handleMenuAction('admin'),
          ),
          MenuItem(
            label: 'Move to Trash',
            icon: Icons.delete,
            onSelected: () => _handleMenuAction('delete'),
          ),
        ],
      ),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: () {
            if (widget.file.supportsPreview) {
              _showPreview();
            } else {
              setState(() => _isSelected = !_isSelected);
            }
          },
          onDoubleTap: () => _previewOrDownloadFile(context, widget.file),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _isSelected
                  ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
                  : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isSelected
                    ? Theme.of(context).colorScheme.primary
                    : (_isHovered
                        ? Theme.of(context).colorScheme.outline.withOpacity(0.5)
                        : Theme.of(context).colorScheme.outline.withOpacity(0.2)),
                width: _isSelected ? 2 : 1,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: Theme.of(context).shadowColor.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: _getFileColor(widget.file).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  // Full-sized image covering the entire container
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildFileIcon(),
                    ),
                  ),
                  // Admin badge in top-left corner
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'ADMIN',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // Owner info at bottom
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).shadowColor.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.file.originalName,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Owner: ${widget.file.userId ?? 'Unknown'}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Three-dot menu button in top-right corner
                  if (_isHovered || _isSelected)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).shadowColor.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              _showBottomModalMenu(context);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.more_vert,
                                size: 18,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileIcon() {
    Color color = _getFileColor(widget.file);

    // Show cached thumbnail for images and PDFs without cropping
    if ((widget.file.isImage && widget.file.supportsImagePreview) || widget.file.isPdf) {
      // Show actual thumbnails for images and PDFs
      return SimpleThumbnailWidget(
        file: widget.file,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
      );
    }

    // Show generic icons for other file types
    IconData iconData;
    if (widget.file.isVideo) {
      iconData = Icons.video_file;
    } else if (widget.file.isText) {
      iconData = Icons.text_snippet;
    } else {
      iconData = Icons.insert_drive_file;
    }

    return Icon(
      iconData,
      size: 48,
      color: color,
    );
  }

  Color _getFileColor(FileItem file) {
    if (file.isImage) {
      return Colors.blue;
    } else if (file.isVideo) {
      return Colors.red;
    } else if (file.isPdf) {
      return Colors.red.shade700;
    } else if (file.isText) {
      return Colors.green;
    } else {
      return Theme.of(context).colorScheme.primary;
    }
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

  void _showBottomModalMenu(BuildContext context) {
    showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 20),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // File info header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _getFileColor(widget.file).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          widget.file.isImage ? Icons.image :
                          widget.file.isVideo ? Icons.video_file :
                          widget.file.isPdf ? Icons.picture_as_pdf :
                          widget.file.isText ? Icons.text_snippet :
                          Icons.insert_drive_file,
                          color: _getFileColor(widget.file),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.file.originalName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${_formatFileSize(widget.file.size)} • Owner: ${widget.file.userId ?? 'Unknown'}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Action items
                _buildBottomModalItem(
                  context,
                  icon: Icons.download,
                  iconColor: Colors.blue,
                  title: 'Download',
                  onTap: () {
                    Navigator.pop(context);
                    _handleMenuAction('download');
                  },
                ),
                _buildBottomModalItem(
                  context,
                  icon: Icons.info_outline,
                  iconColor: Colors.green,
                  title: 'View Metadata',
                  onTap: () {
                    Navigator.pop(context);
                    _handleMenuAction('metadata');
                  },
                ),
                _buildBottomModalItem(
                  context,
                  icon: Icons.admin_panel_settings,
                  iconColor: Colors.orange,
                  title: 'Admin Actions',
                  onTap: () {
                    Navigator.pop(context);
                    _handleMenuAction('admin');
                  },
                ),
                _buildBottomModalItem(
                  context,
                  icon: Icons.delete_outline,
                  iconColor: Colors.red,
                  title: 'Delete File',
                  onTap: () {
                    Navigator.pop(context);
                    _handleMenuAction('delete');
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomModalItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'preview':
        _showPreview();
        break;
      case 'download':
        _downloadFile(context, widget.file);
        break;
      case 'metadata':
        _showMetadataDialog();
        break;
      case 'admin':
        _showAdminActionsDialog();
        break;
      case 'delete':
        _showDeleteDialog();
        break;
    }
  }

  Future<void> _downloadFile(BuildContext context, FileItem file) async {
    try {
      final adminFileProvider = context.read<AdminFileProvider>();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Starting download...'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Use the admin file service for download
      final fileBytes = await adminFileProvider.downloadFileBytes(file.id);

      // Create a blob and trigger download
      final blob = html.Blob([fileBytes], file.mimeType);
      final url = html.Url.createObjectUrl(blob);

      // Create a download link and click it
      final anchor = html.AnchorElement(href: url)
        ..download = file.originalName
        ..style.display = 'none';

      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded "${file.originalName}" successfully'),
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

  void _showMetadataDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return BookMetadataDialog(file: widget.file);
      },
    );
  }

  void _showAdminActionsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              const Text('Admin Actions'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Rename File'),
                onTap: () {
                  Navigator.pop(context);
                  _showRenameDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.star, color: Colors.amber),
                title: Text(widget.file.isStarred ? 'Remove Star' : 'Add Star'),
                onTap: () {
                  Navigator.pop(context);
                  _toggleStar();
                },
              ),
              ListTile(
                leading: const Icon(Icons.visibility, color: Colors.green),
                title: const Text('Change Visibility'),
                onTap: () {
                  Navigator.pop(context);
                  _showVisibilityDialog();
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showRenameDialog() {
    final controller = TextEditingController(text: widget.file.originalName);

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
                if (newName.isEmpty || newName == widget.file.originalName) {
                  Navigator.of(context).pop();
                  return;
                }

                Navigator.of(context).pop();
                final success = await context.read<AdminFileProvider>().renameFile(widget.file.id, newName);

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

  Future<void> _toggleStar() async {
    final success = await context.read<AdminFileProvider>().toggleStar(widget.file.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
              ? (widget.file.isStarred ? 'Removed from starred' : 'Added to starred')
              : 'Failed to update file',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _showVisibilityDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change File Visibility'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.public, color: Colors.green),
                title: const Text('Public'),
                subtitle: const Text('Anyone with the link can access'),
                onTap: () async {
                  Navigator.pop(context);
                  final success = await context.read<AdminFileProvider>().changeVisibility(widget.file.id, 'public');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'File made public' : 'Failed to change visibility'),
                        backgroundColor: success ? Colors.green : Colors.red,
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.lock, color: Colors.red),
                title: const Text('Private'),
                subtitle: const Text('Only the owner can access'),
                onTap: () async {
                  Navigator.pop(context);
                  final success = await context.read<AdminFileProvider>().changeVisibility(widget.file.id, 'private');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'File made private' : 'Failed to change visibility'),
                        backgroundColor: success ? Colors.green : Colors.red,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.warning,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 8),
              const Text('Delete File?'),
            ],
          ),
          content: Text('Are you sure you want to permanently delete "${widget.file.originalName}"?\n\nThis action cannot be undone and will delete the file for all users.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await context.read<AdminFileProvider>().deleteFile(widget.file.id);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                          ? 'File deleted permanently'
                          : 'Failed to delete file',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _showPreview() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return FilePreviewDialog(file: widget.file);
      },
    );
  }

  void _previewOrDownloadFile(BuildContext context, FileItem file) {
    if (file.supportsPreview) {
      _showPreview();
    } else {
      _downloadFile(context, file);
    }
  }
}