import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../files/models/file_model.dart';
import '../models/sharing_model.dart';
import '../../../shared/widgets/custom_button.dart';

class ShareLinkItem extends StatelessWidget {
  final ShareLink shareLink;
  final FileItem file;
  final VoidCallback? onCopyLink;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleStatus;

  const ShareLinkItem({
    Key? key,
    required this.shareLink,
    required this.file,
    this.onCopyLink,
    this.onEdit,
    this.onDelete,
    this.onToggleStatus,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildUrl(context),
            const SizedBox(height: 12),
            _buildDetails(context),
            const SizedBox(height: 16),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: shareLink.permission == SharePermission.download
                ? Colors.green.withOpacity(0.1)
                : Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: shareLink.permission == SharePermission.download
                  ? Colors.green
                  : Colors.blue,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                shareLink.permission.icon,
                size: 14,
                color: shareLink.permission == SharePermission.download
                    ? Colors.green
                    : Colors.blue,
              ),
              const SizedBox(width: 4),
              Text(
                shareLink.permission.displayName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: shareLink.permission == SharePermission.download
                          ? Colors.green
                          : Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildStatusChip(context),
        const Spacer(),
        Text(
          _formatDate(shareLink.createdAt),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color color;
    String label;
    IconData icon;

    if (!shareLink.isActive) {
      color = Colors.grey;
      label = 'Disabled';
      icon = Icons.block;
    } else if (shareLink.isExpired) {
      color = Colors.red;
      label = 'Expired';
      icon = Icons.access_time;
    } else if (shareLink.hasReachedMaxAccess) {
      color = Colors.orange;
      label = 'Max access reached';
      icon = Icons.visibility_off;
    } else {
      color = Colors.green;
      label = 'Active';
      icon = Icons.check_circle;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrl(BuildContext context) {
    return Container(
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
          Icon(
            Icons.link,
            size: 18,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              shareLink.url,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onCopyLink,
            icon: const Icon(Icons.copy, size: 18),
            tooltip: 'Copy link',
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final details = <Widget>[];

    // Access count
    details.add(_buildDetailItem(
      context,
      icon: Icons.visibility,
      label: 'Access Count',
      value: shareLink.maxAccessCount != null
          ? '${shareLink.accessCount}/${shareLink.maxAccessCount}'
          : '${shareLink.accessCount}',
    ));

    // Expiration
    if (shareLink.expiresAt != null) {
      details.add(_buildDetailItem(
        context,
        icon: Icons.schedule,
        label: 'Expires',
        value: _formatDate(shareLink.expiresAt!),
        isExpired: shareLink.isExpired,
      ));
    } else {
      details.add(_buildDetailItem(
        context,
        icon: Icons.all_inclusive,
        label: 'Expires',
        value: 'Never',
      ));
    }

    // Password protection
    details.add(_buildDetailItem(
      context,
      icon: shareLink.isPasswordProtected ? Icons.lock : Icons.lock_open,
      label: 'Password',
      value: shareLink.isPasswordProtected ? 'Protected' : 'Not required',
    ));

    // Last accessed
    if (shareLink.lastAccessedAt != null) {
      details.add(_buildDetailItem(
        context,
        icon: Icons.access_time,
        label: 'Last Accessed',
        value: _formatDate(shareLink.lastAccessedAt!),
      ));
    }

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: details,
    );
  }

  Widget _buildDetailItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isExpired = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: isExpired
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: isExpired
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        CustomButton(
          text: 'Copy Link',
          onPressed: shareLink.isUsable ? onCopyLink : null,
          icon: Icons.copy,
          isCompact: true,
          isOutlined: true,
        ),
        const SizedBox(width: 8),
        CustomButton(
          text: shareLink.isActive ? 'Disable' : 'Enable',
          onPressed: onToggleStatus,
          icon: shareLink.isActive ? Icons.block : Icons.check_circle,
          isCompact: true,
          isOutlined: true,
          backgroundColor: shareLink.isActive ? Colors.orange : Colors.green,
        ),
        const SizedBox(width: 8),
        CustomButton(
          text: 'Edit',
          onPressed: onEdit,
          icon: Icons.edit,
          isCompact: true,
          isOutlined: true,
        ),
        const Spacer(),
        CustomButton(
          text: 'Delete',
          onPressed: onDelete,
          icon: Icons.delete,
          isCompact: true,
          isOutlined: true,
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${difference.inDays >= 730 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${difference.inDays >= 60 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}