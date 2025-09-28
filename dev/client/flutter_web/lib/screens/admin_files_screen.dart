import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../features/admin/providers/admin_file_provider.dart';
import '../features/admin/widgets/admin_file_grid_view.dart';
import '../features/files/widgets/file_list.dart';
import '../features/files/widgets/trash_view.dart';
import '../shared/widgets/drive_toolbar.dart';
import '../shared/enums/view_mode.dart';
import '../shared/enums/file_view_type.dart';

/// Admin files screen that uses the exact same interface as user file management
/// but shows all files from all users
class AdminFilesScreen extends StatefulWidget {
  const AdminFilesScreen({Key? key}) : super(key: key);

  @override
  State<AdminFilesScreen> createState() => _AdminFilesScreenState();
}

class _AdminFilesScreenState extends State<AdminFilesScreen> {
  ViewMode _viewMode = ViewMode.grid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminFileProvider>().loadFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminFileProvider>.value(
      value: context.read<AdminFileProvider>(),
      child: Column(
        children: [
          // Use the same toolbar as user interface
          _buildAdminDriveToolbar(),
          Expanded(
            child: _buildMainContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminDriveToolbar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          _buildBreadcrumbs(context),
          const Spacer(),
          _buildActionButtons(context),
          const SizedBox(width: 8),
          _buildSearchBar(context),
          const SizedBox(width: 8),
          _buildViewToggle(context),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs(BuildContext context) {
    return Consumer<AdminFileProvider>(
      builder: (context, fileProvider, child) {
        return Row(
          children: [
            Icon(
              Icons.admin_panel_settings,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Admin - ${fileProvider.currentViewType.displayName}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.sort),
          tooltip: 'Sort',
          onPressed: () => _showSortMenu(context),
        ),
        IconButton(
          icon: const Icon(Icons.filter_list),
          tooltip: 'Filter',
          onPressed: () => _showFilterMenu(context),
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () => context.read<AdminFileProvider>().refreshFiles(),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return SizedBox(
      width: 300,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search all files',
          prefixIcon: const Icon(Icons.search, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          isDense: true,
        ),
        onChanged: (query) => context.read<AdminFileProvider>().searchFiles(query),
      ),
    );
  }

  Widget _buildViewToggle(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              Icons.grid_view,
              size: 20,
              color: _viewMode == ViewMode.grid
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            tooltip: 'Grid view',
            onPressed: () => setState(() => _viewMode = ViewMode.grid),
          ),
          IconButton(
            icon: Icon(
              Icons.view_list,
              size: 20,
              color: _viewMode == ViewMode.list
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            tooltip: 'List view',
            onPressed: () => setState(() => _viewMode = ViewMode.list),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Consumer<AdminFileProvider>(
      builder: (context, fileProvider, child) {
        // Show special trash view for trash files
        if (fileProvider.currentViewType == FileViewType.trash) {
          return const TrashView();
        }

        // Show normal grid or list view for other file types
        if (_viewMode == ViewMode.grid) {
          return const AdminFileGridView();
        } else {
          return _buildAdminFileList();
        }
      },
    );
  }

  Widget _buildAdminFileList() {
    return Consumer<AdminFileProvider>(
      builder: (context, fileProvider, child) {
        if (fileProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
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
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => fileProvider.refreshFiles(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (fileProvider.files.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.file_copy_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  'No files found',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getEmptyMessage(fileProvider.currentViewType),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: fileProvider.files.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final file = fileProvider.files[index];
            return _buildFileListTile(file);
          },
        );
      },
    );
  }

  Widget _buildFileListTile(dynamic file) {
    final ownerEmail = file.metadata?['owner'] ?? 'Unknown';

    return ListTile(
      leading: _buildFileIcon(file),
      title: Text(
        file.originalName,
        style: const TextStyle(fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Owner: $ownerEmail'),
          const SizedBox(height: 4),
          Row(
            children: [
              _buildFileTypeChip(file.mimeType),
              const SizedBox(width: 8),
              Text(_formatFileSize(file.size)),
              const Spacer(),
              Text(
                _formatDate(file.uploadedAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) => _handleFileAction(file, value),
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'download',
            child: Row(
              children: [
                Icon(Icons.download, size: 18),
                SizedBox(width: 8),
                Text('Download'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'details',
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18),
                SizedBox(width: 8),
                Text('Details'),
              ],
            ),
          ),
          PopupMenuItem(
            value: file.isStarred ? 'unstar' : 'star',
            child: Row(
              children: [
                Icon(
                  file.isStarred ? Icons.star : Icons.star_border,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(file.isStarred ? 'Remove Star' : 'Add Star'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, size: 18, color: Colors.red),
                SizedBox(width: 8),
                Text('Delete', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
      isThreeLine: true,
    );
  }

  Widget _buildFileIcon(dynamic file) {
    IconData icon;
    Color color;

    if (file.mimeType.startsWith('image/')) {
      icon = Icons.image;
      color = Colors.blue;
    } else if (file.mimeType.startsWith('video/')) {
      icon = Icons.video_library;
      color = Colors.red;
    } else if (file.mimeType == 'application/pdf') {
      icon = Icons.picture_as_pdf;
      color = Colors.red.shade700;
    } else if (file.mimeType.startsWith('text/') ||
               file.mimeType.contains('document') ||
               file.mimeType.contains('word') ||
               file.mimeType.contains('excel') ||
               file.mimeType.contains('powerpoint')) {
      icon = Icons.description;
      color = Colors.green;
    } else {
      icon = Icons.file_present;
      color = Colors.grey;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 24,
        color: color,
      ),
    );
  }

  Widget _buildFileTypeChip(String mimeType) {
    String label;
    if (mimeType.startsWith('image/')) {
      label = 'IMAGE';
    } else if (mimeType.startsWith('video/')) {
      label = 'VIDEO';
    } else if (mimeType == 'application/pdf') {
      label = 'PDF';
    } else if (mimeType.startsWith('text/') ||
               mimeType.contains('document') ||
               mimeType.contains('word') ||
               mimeType.contains('excel') ||
               mimeType.contains('powerpoint')) {
      label = 'DOC';
    } else {
      label = 'FILE';
    }

    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes == 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = (bytes.bitLength - 1) ~/ 10;
    return '${(bytes / (1 << (i * 10))).toStringAsFixed(i > 0 ? 1 : 0)} ${suffixes[i]}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getEmptyMessage(FileViewType viewType) {
    switch (viewType) {
      case FileViewType.images:
        return 'No image files found';
      case FileViewType.documents:
        return 'No document files found';
      case FileViewType.videos:
        return 'No video files found';
      case FileViewType.starred:
        return 'No starred files found';
      case FileViewType.trash:
        return 'Trash is empty';
      case FileViewType.sharedWithMe:
        return 'No shared files found';
      case FileViewType.recent:
        return 'No recent files found';
      default:
        return 'Files uploaded by users will appear here';
    }
  }

  void _handleFileAction(dynamic file, String action) async {
    final fileProvider = context.read<AdminFileProvider>();

    switch (action) {
      case 'download':
        _downloadFile(file);
        break;
      case 'details':
        _showFileDetails(file);
        break;
      case 'star':
      case 'unstar':
        final success = await fileProvider.toggleStarred(file.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                success
                    ? (action == 'star' ? 'File starred' : 'Star removed')
                    : 'Failed to update star status',
              ),
              backgroundColor: success
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.errorContainer,
            ),
          );
        }
        break;
      case 'delete':
        _confirmDeleteFile(file);
        break;
    }
  }

  void _downloadFile(dynamic file) {
    // Trigger download
    final url = 'http://localhost:3001/api/upload/download/${file.id}';
    // You can implement actual download logic here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Download started for ${file.originalName}'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }

  void _showFileDetails(dynamic file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('File Details'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Original Name', file.originalName),
              _buildDetailRow('File Name', file.fileName),
              _buildDetailRow('Size', _formatFileSize(file.size)),
              _buildDetailRow('Type', file.mimeType),
              _buildDetailRow('Owner', file.metadata?['owner'] ?? 'Unknown'),
              _buildDetailRow('Uploaded', _formatDate(file.uploadedAt)),
              _buildDetailRow('Visibility', file.visibility ?? 'private'),
              _buildDetailRow('Status', file.isTrashed ? 'Trashed' : 'Active'),
              if (file.isStarred) _buildDetailRow('Starred', 'Yes'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteFile(dynamic file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text(
          'Are you sure you want to delete "${file.originalName}"?\n\n'
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<AdminFileProvider>().deleteFile(file.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'File deleted successfully'
                          : 'Failed to delete file',
                    ),
                    backgroundColor: success
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.errorContainer,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showSortMenu(BuildContext context) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        MediaQuery.of(context).size.width - 200,
        kToolbarHeight + 8,
        MediaQuery.of(context).size.width - 8,
        0,
      ),
      items: [
        PopupMenuItem(
          value: 'name',
          child: Row(
            children: [
              const Icon(Icons.sort_by_alpha, size: 18),
              const SizedBox(width: 8),
              const Text('Name'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'date',
          child: Row(
            children: [
              const Icon(Icons.schedule, size: 18),
              const SizedBox(width: 8),
              const Text('Date modified'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'size',
          child: Row(
            children: [
              const Icon(Icons.storage, size: 18),
              const SizedBox(width: 8),
              const Text('Size'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'owner',
          child: Row(
            children: [
              const Icon(Icons.person, size: 18),
              const SizedBox(width: 8),
              const Text('Owner'), // Admin-specific sort option
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value != null) {
        context.read<AdminFileProvider>().sortFiles(value);
      }
    });
  }

  void _showFilterMenu(BuildContext context) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        MediaQuery.of(context).size.width - 200,
        kToolbarHeight + 8,
        MediaQuery.of(context).size.width - 8,
        0,
      ),
      items: [
        PopupMenuItem(
          value: 'all',
          child: Row(
            children: [
              const Icon(Icons.all_inclusive, size: 18),
              const SizedBox(width: 8),
              const Text('All files'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'images',
          child: Row(
            children: [
              const Icon(Icons.image, size: 18),
              const SizedBox(width: 8),
              const Text('Images'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'documents',
          child: Row(
            children: [
              const Icon(Icons.description, size: 18),
              const SizedBox(width: 8),
              const Text('Documents'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'videos',
          child: Row(
            children: [
              const Icon(Icons.video_library, size: 18),
              const SizedBox(width: 8),
              const Text('Videos'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'starred',
          child: Row(
            children: [
              const Icon(Icons.star, size: 18),
              const SizedBox(width: 8),
              const Text('Starred'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'trash',
          child: Row(
            children: [
              const Icon(Icons.delete, size: 18),
              const SizedBox(width: 8),
              const Text('Trash'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value != null) {
        final provider = context.read<AdminFileProvider>();
        switch (value) {
          case 'all':
            provider.loadFiles();
            break;
          case 'images':
            provider.loadImageFiles();
            break;
          case 'documents':
            provider.loadDocumentFiles();
            break;
          case 'videos':
            provider.loadVideoFiles();
            break;
          case 'starred':
            provider.loadStarredFiles();
            break;
          case 'trash':
            provider.loadTrashedFiles();
            break;
        }
      }
    });
  }
}