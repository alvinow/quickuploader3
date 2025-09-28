import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sharing_model.dart';
import '../providers/sharing_provider.dart';
import '../../../shared/widgets/custom_button.dart';

class AccessLogsList extends StatefulWidget {
  final List<ShareLink> shareLinks;

  const AccessLogsList({
    Key? key,
    required this.shareLinks,
  }) : super(key: key);

  @override
  State<AccessLogsList> createState() => _AccessLogsListState();
}

class _AccessLogsListState extends State<AccessLogsList> {
  ShareLink? _selectedLink;
  
  @override
  void initState() {
    super.initState();
    if (widget.shareLinks.isNotEmpty) {
      _selectedLink = widget.shareLinks.first;
      _loadAccessLogs();
    }
  }

  void _loadAccessLogs() {
    if (_selectedLink != null) {
      context.read<SharingProvider>().loadAccessLogs(_selectedLink!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.shareLinks.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildShareLinkSelector(),
        const SizedBox(height: 16),
        Expanded(
          child: _buildAccessLogsList(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No access logs',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Create share links to see access logs',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareLinkSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Select Share Link',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            CustomButton(
              text: 'Refresh',
              onPressed: _loadAccessLogs,
              icon: Icons.refresh,
              isCompact: true,
              isOutlined: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ShareLink>(
              value: _selectedLink,
              isExpanded: true,
              onChanged: (shareLink) {
                setState(() {
                  _selectedLink = shareLink;
                });
                _loadAccessLogs();
              },
              items: widget.shareLinks.map((shareLink) {
                return DropdownMenuItem<ShareLink>(
                  value: shareLink,
                  child: _buildShareLinkDropdownItem(shareLink),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShareLinkDropdownItem(ShareLink shareLink) {
    return Row(
      children: [
        Icon(
          shareLink.permission.icon,
          size: 16,
          color: shareLink.isUsable ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${shareLink.permission.displayName} • ${shareLink.accessCount} access${shareLink.accessCount == 1 ? '' : 'es'}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: shareLink.isUsable ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            shareLink.isUsable ? 'Active' : 'Inactive',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: shareLink.isUsable ? Colors.green : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccessLogsList() {
    return Consumer<SharingProvider>(
      builder: (context, sharingProvider, child) {
        if (sharingProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (sharingProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading access logs',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  sharingProvider.error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Retry',
                  onPressed: _loadAccessLogs,
                  isCompact: true,
                ),
              ],
            ),
          );
        }

        if (sharingProvider.accessLogs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  'No access logs yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Access logs will appear here when someone accesses this share link',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAccessSummary(sharingProvider.accessLogs),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: sharingProvider.accessLogs.length,
                itemBuilder: (context, index) {
                  final log = sharingProvider.accessLogs[index];
                  return _buildAccessLogItem(log, index == 0);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAccessSummary(List<AccessLog> logs) {
    final totalAccess = logs.length;
    final successfulDownloads = logs.where((log) => log.downloadSuccessful).length;
    final uniqueIPs = logs.map((log) => log.ipAddress).where((ip) => ip != null).toSet().length;
    final lastAccess = logs.isNotEmpty ? logs.first.accessedAt : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Access Summary',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.visibility,
                  label: 'Total Access',
                  value: totalAccess.toString(),
                  color: Colors.blue,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.download,
                  label: 'Downloads',
                  value: successfulDownloads.toString(),
                  color: Colors.green,
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  icon: Icons.public,
                  label: 'Unique IPs',
                  value: uniqueIPs.toString(),
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          if (lastAccess != null) ...[
            const SizedBox(height: 8),
            Text(
              'Last accessed: ${_formatDateTime(lastAccess)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAccessLogItem(AccessLog log, bool isLatest) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isLatest ? 2 : 1,
      child: Container(
        decoration: isLatest
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 1,
                ),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    log.downloadSuccessful
                        ? Icons.download_done
                        : log.downloadAttempted
                            ? Icons.download
                            : Icons.visibility,
                    size: 20,
                    color: log.downloadSuccessful
                        ? Colors.green
                        : log.downloadAttempted
                            ? Colors.orange
                            : Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getAccessTypeLabel(log),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const Spacer(),
                  if (isLatest)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Latest',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  Text(
                    _formatDateTime(log.accessedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildLogDetails(log),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogDetails(AccessLog log) {
    final details = <Widget>[];

    if (log.ipAddress != null) {
      details.add(_buildDetailChip(
        icon: Icons.public,
        label: log.ipAddress!,
        color: Colors.blue,
      ));
    }

    if (log.userAgent != null) {
      final userAgent = _parseUserAgent(log.userAgent!);
      details.add(_buildDetailChip(
        icon: Icons.computer,
        label: userAgent,
        color: Colors.purple,
      ));
    }

    if (log.referrer != null && log.referrer!.isNotEmpty) {
      details.add(_buildDetailChip(
        icon: Icons.link,
        label: log.referrer!,
        color: Colors.orange,
      ));
    }

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: details,
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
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

  String _getAccessTypeLabel(AccessLog log) {
    if (log.downloadSuccessful) {
      return 'Downloaded';
    } else if (log.downloadAttempted) {
      return 'Download Failed';
    } else {
      return 'Viewed';
    }
  }

  String _parseUserAgent(String userAgent) {
    // Simple user agent parsing - in a real app, you'd use a proper library
    if (userAgent.contains('Chrome')) {
      return 'Chrome';
    } else if (userAgent.contains('Firefox')) {
      return 'Firefox';
    } else if (userAgent.contains('Safari')) {
      return 'Safari';
    } else if (userAgent.contains('Edge')) {
      return 'Edge';
    } else {
      return 'Unknown Browser';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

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
}