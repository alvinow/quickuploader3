import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/storage_provider.dart';
import '../services/storage_service.dart';

class StorageIndicator extends StatelessWidget {
  final bool showDetails;
  final bool showRefreshButton;

  const StorageIndicator({
    Key? key,
    this.showDetails = true,
    this.showRefreshButton = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageProvider>(
      builder: (context, storageProvider, child) {
        if (storageProvider.isLoading && !storageProvider.hasStorageInfo) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (storageProvider.error != null && !storageProvider.hasStorageInfo) {
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Storage Error',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    storageProvider.error!,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: storageProvider.loadStorageInfo,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!storageProvider.hasStorageInfo) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.all(8.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.storage,
                      color: _getWarningColor(
                        context,
                        storageProvider.warningLevel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Storage Usage',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (showRefreshButton) ...[
                      if (storageProvider.isLoading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        IconButton(
                          onPressed: storageProvider.recalculateStorage,
                          icon: const Icon(Icons.refresh),
                          iconSize: 20,
                          tooltip: 'Refresh storage info',
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: storageProvider.usagePercentage / 100,
                    backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getWarningColor(context, storageProvider.warningLevel),
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                // Usage percentage
                Text(
                  '${storageProvider.usagePercentage.toStringAsFixed(1)}% used',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _getWarningColor(
                          context,
                          storageProvider.warningLevel,
                        ),
                        fontWeight: FontWeight.w500,
                      ),
                ),
                if (showDetails) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Used',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          Text(
                            storageProvider.formattedUsed,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Available',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          Text(
                            storageProvider.formattedAvailable,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Total',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          Text(
                            storageProvider.formattedLimit,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
                // Warning message
                if (storageProvider.storageInfo != null &&
                    storageProvider.storageInfo!.warningMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getWarningColor(context, storageProvider.warningLevel)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _getWarningColor(context, storageProvider.warningLevel)
                            .withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_outlined,
                          size: 16,
                          color: _getWarningColor(context, storageProvider.warningLevel),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            storageProvider.storageInfo!.warningMessage,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: _getWarningColor(context, storageProvider.warningLevel),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Last updated
                if (storageProvider.lastUpdated != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Last updated: ${_formatTime(storageProvider.lastUpdated!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getWarningColor(BuildContext context, StorageWarningLevel level) {
    switch (level) {
      case StorageWarningLevel.critical:
        return Theme.of(context).colorScheme.error;
      case StorageWarningLevel.warning:
        return Colors.orange;
      case StorageWarningLevel.moderate:
        return Colors.amber;
      case StorageWarningLevel.normal:
        return Theme.of(context).colorScheme.primary;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}