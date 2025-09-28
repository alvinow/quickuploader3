import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../providers/upload_provider.dart';
import '../../files/models/file_model.dart';

class UploadProgressList extends StatelessWidget {
  const UploadProgressList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<UploadProvider>(
      builder: (context, uploadProvider, child) {
        if (uploadProvider.uploadProgress.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Upload Progress',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Row(
                      children: [
                        if (uploadProvider.uploadProgress.values
                            .any((p) => p.isCompleted))
                          TextButton(
                            onPressed: uploadProvider.clearCompleted,
                            child: const Text('Clear Completed'),
                          ),
                        TextButton(
                          onPressed: uploadProvider.clearAll,
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...uploadProvider.uploadProgress.entries.map(
                  (entry) => _buildProgressItem(context, entry.value),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressItem(BuildContext context, UploadProgress progress) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getFileIcon(progress.fileName),
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  progress.fileName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (progress.hasError)
                IconButton(
                  icon: const Icon(Icons.refresh, size: 16),
                  onPressed: () {
                    context.read<UploadProvider>().retryUpload(progress.fileName);
                  },
                  tooltip: 'Retry upload',
                ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: () {
                  context.read<UploadProvider>().removeUpload(progress.fileName);
                },
                tooltip: 'Remove',
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (progress.hasError) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 16,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      progress.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (progress.isCompleted) ...[
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Upload completed',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: LinearPercentIndicator(
                    padding: EdgeInsets.zero,
                    lineHeight: 4,
                    percent: progress.progress,
                    backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                    progressColor: Theme.of(context).colorScheme.primary,
                    barRadius: const Radius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${(progress.progress * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${_formatBytes(progress.bytesUploaded)} / ${_formatBytes(progress.totalBytes)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'txt':
        return Icons.text_snippet;
      case 'mp4':
        return Icons.video_file;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}