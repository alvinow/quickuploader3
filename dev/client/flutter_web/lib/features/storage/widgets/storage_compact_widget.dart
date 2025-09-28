import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/storage_provider.dart';
import '../services/storage_service.dart';

class StorageCompactWidget extends StatelessWidget {
  final bool showPercentage;
  final VoidCallback? onTap;

  const StorageCompactWidget({
    Key? key,
    this.showPercentage = true,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<StorageProvider>(
      builder: (context, storageProvider, child) {
        if (!storageProvider.hasStorageInfo) {
          return const SizedBox.shrink();
        }

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _getWarningColor(context, storageProvider.warningLevel)
                    .withOpacity(0.3),
              ),
              color: _getWarningColor(context, storageProvider.warningLevel)
                  .withOpacity(0.05),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.storage,
                  size: 16,
                  color: _getWarningColor(context, storageProvider.warningLevel),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showPercentage)
                      Text(
                        '${storageProvider.usagePercentage.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _getWarningColor(
                                context,
                                storageProvider.warningLevel,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    SizedBox(
                      width: 60,
                      height: 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: storageProvider.usagePercentage / 100,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceVariant
                              .withOpacity(0.5),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getWarningColor(context, storageProvider.warningLevel),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
}