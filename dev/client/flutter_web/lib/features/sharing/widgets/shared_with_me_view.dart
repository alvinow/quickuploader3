import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/access_control_model.dart';
import '../providers/access_control_provider.dart';

class SharedWithMeView extends StatefulWidget {
  const SharedWithMeView({Key? key}) : super(key: key);

  @override
  State<SharedWithMeView> createState() => _SharedWithMeViewState();
}

class _SharedWithMeViewState extends State<SharedWithMeView> {
  @override
  void initState() {
    super.initState();
    _loadSharedFiles();
  }

  Future<void> _loadSharedFiles() async {
    final provider = context.read<AccessControlProvider>();
    await provider.loadSharedWithMeFiles();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AccessControlProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.error != null) {
          return _buildErrorState(provider.error!);
        }

        final sharedFiles = provider.sharedWithMeFiles;

        if (sharedFiles.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          children: [
            _buildHeader(sharedFiles.length),
            const SizedBox(height: 16),
            Expanded(
              child: _buildFilesList(sharedFiles),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(int fileCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.people,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shared with me',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$fileCount ${fileCount == 1 ? 'file' : 'files'} shared with you',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _loadSharedFiles,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  Widget _buildFilesList(List<SharedFile> files) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: files.length,
      itemBuilder: (context, index) {
        final file = files[index];
        return _buildFileItem(file);
      },
    );
  }

  Widget _buildFileItem(SharedFile file) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _buildFileIcon(file.mimeType),
        title: Text(
          file.originalName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Shared by ${file.sharedBy} • ${file.formattedSize}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildAccessLevelChip(file.accessLevel),
                const SizedBox(width: 8),
                Text(
                  _formatDate(file.sharedAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (file.canDownload)
              IconButton(
                onPressed: () => _downloadFile(file),
                icon: const Icon(Icons.download),
                tooltip: 'Download',
              ),
            PopupMenuButton<String>(
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'view',
                  child: const Row(
                    children: [
                      Icon(Icons.visibility, size: 18),
                      SizedBox(width: 12),
                      Text('View'),
                    ],
                  ),
                ),
                if (file.canDownload)
                  PopupMenuItem<String>(
                    value: 'download',
                    child: const Row(
                      children: [
                        Icon(Icons.download, size: 18),
                        SizedBox(width: 12),
                        Text('Download'),
                      ],
                    ),
                  ),
                PopupMenuItem<String>(
                  value: 'info',
                  child: const Row(
                    children: [
                      Icon(Icons.info, size: 18),
                      SizedBox(width: 12),
                      Text('Details'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'view':
                    _viewFile(file);
                    break;
                  case 'download':
                    _downloadFile(file);
                    break;
                  case 'info':
                    _showFileDetails(file);
                    break;
                }
              },
            ),
          ],
        ),
        onTap: () => _viewFile(file),
      ),
    );
  }

  Widget _buildFileIcon(String mimeType) {
    IconData icon;
    Color color;

    if (mimeType.startsWith('image/')) {
      icon = Icons.image;
      color = Colors.green;
    } else if (mimeType.startsWith('video/')) {
      icon = Icons.video_library;
      color = Colors.red;
    } else if (mimeType.startsWith('audio/')) {
      icon = Icons.audio_file;
      color = Colors.orange;
    } else if (mimeType.contains('pdf')) {
      icon = Icons.picture_as_pdf;
      color = Colors.red;
    } else if (mimeType.contains('word') || mimeType.contains('document')) {
      icon = Icons.description;
      color = Colors.blue;
    } else if (mimeType.contains('sheet') || mimeType.contains('excel')) {
      icon = Icons.table_chart;
      color = Colors.green;
    } else if (mimeType.contains('presentation') || mimeType.contains('powerpoint')) {
      icon = Icons.slideshow;
      color = Colors.orange;
    } else if (mimeType.contains('zip') || mimeType.contains('archive')) {
      icon = Icons.archive;
      color = Colors.purple;
    } else {
      icon = Icons.insert_drive_file;
      color = Colors.grey;
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.1),
      child: Icon(icon, color: color),
    );
  }

  Widget _buildAccessLevelChip(AccessLevel accessLevel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: accessLevel.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accessLevel.color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            accessLevel.icon,
            size: 12,
            color: accessLevel.color,
          ),
          const SizedBox(width: 4),
          Text(
            accessLevel.displayName,
            style: TextStyle(
              color: accessLevel.color,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No files shared with you',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Files that others share with you will appear here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadSharedFiles,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Error loading shared files',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.red.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadSharedFiles,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _viewFile(SharedFile file) {
    // TODO: Implement file viewing
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Viewing ${file.originalName}'),
      ),
    );
  }

  void _downloadFile(SharedFile file) {
    // TODO: Implement file download
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloading ${file.originalName}'),
      ),
    );
  }

  void _showFileDetails(SharedFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(file.originalName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Size', file.formattedSize),
            _buildDetailRow('Type', file.mimeType),
            _buildDetailRow('Shared by', file.sharedBy),
            _buildDetailRow('Shared on', _formatDate(file.sharedAt)),
            _buildDetailRow('Uploaded', _formatDate(file.uploadedAt)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Access Level: '),
                _buildAccessLevelChip(file.accessLevel),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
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
            width: 80,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}