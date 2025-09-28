import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../files/models/file_model.dart';
import '../models/sharing_model.dart';
import '../providers/sharing_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import 'access_logs_list.dart';

class FilePropertiesDialog extends StatefulWidget {
  final FileItem file;

  const FilePropertiesDialog({
    Key? key,
    required this.file,
  }) : super(key: key);

  @override
  State<FilePropertiesDialog> createState() => _FilePropertiesDialogState();
}

class _FilePropertiesDialogState extends State<FilePropertiesDialog> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Load share links for the file
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SharingProvider>().loadShareLinks(widget.file.id);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 700,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildFilePreview(),
            const SizedBox(height: 24),
            _buildTabBar(),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPropertiesTab(),
                  _buildSharingTab(),
                  _buildAccessLogsTab(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.info_outline,
          size: 28,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Text(
          'File Properties',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          tooltip: 'Close',
        ),
      ],
    );
  }

  Widget _buildFilePreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          _buildFileIcon(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.file.originalName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                _buildFileMetadata(),
              ],
            ),
          ),
          if (widget.file.supportsPreview)
            CustomButton(
              text: 'Preview',
              onPressed: () => _showPreview(),
              icon: Icons.visibility,
              isCompact: true,
              isOutlined: true,
            ),
        ],
      ),
    );
  }

  Widget _buildFileIcon() {
    IconData iconData;
    Color color = Theme.of(context).colorScheme.primary;

    if (widget.file.isImage) {
      iconData = Icons.image;
      color = Colors.blue;
    } else if (widget.file.isVideo) {
      iconData = Icons.video_file;
      color = Colors.red;
    } else if (widget.file.isPdf) {
      iconData = Icons.picture_as_pdf;
      color = Colors.red.shade700;
    } else if (widget.file.isText) {
      iconData = Icons.text_snippet;
      color = Colors.green;
    } else {
      iconData = Icons.insert_drive_file;
    }

    return CircleAvatar(
      radius: 32,
      backgroundColor: color.withOpacity(0.1),
      child: Icon(iconData, color: color, size: 32),
    );
  }

  Widget _buildFileMetadata() {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        _buildMetadataItem(
          icon: Icons.straighten,
          label: 'Size',
          value: widget.file.formattedSize,
        ),
        _buildMetadataItem(
          icon: Icons.category,
          label: 'Type',
          value: widget.file.mimeType,
        ),
        _buildMetadataItem(
          icon: Icons.fingerprint,
          label: 'Checksum',
          value: widget.file.checksum != null ? '${widget.file.checksum!.substring(0, 8)}...' : 'N/A',
        ),
        if (widget.file.isEncrypted)
          _buildMetadataItem(
            icon: Icons.lock,
            label: 'Encrypted',
            value: 'Yes',
            color: Colors.green,
          ),
      ],
    );
  }

  Widget _buildMetadataItem({
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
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
                color: color,
              ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Theme.of(context).colorScheme.onPrimary,
        unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
        labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
        tabs: const [
          Tab(
            icon: Icon(Icons.info, size: 18),
            text: 'Properties',
          ),
          Tab(
            icon: Icon(Icons.share, size: 18),
            text: 'Sharing',
          ),
          Tab(
            icon: Icon(Icons.history, size: 18),
            text: 'Access Logs',
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPropertySection(
            title: 'File Information',
            children: [
              _buildPropertyRow('Original Name', widget.file.originalName),
              _buildPropertyRow('File Name', widget.file.fileName),
              _buildPropertyRow('MIME Type', widget.file.mimeType),
              _buildPropertyRow('Size', widget.file.formattedSize),
              _buildPropertyRow('Checksum', widget.file.checksum ?? 'N/A'),
            ],
          ),
          const SizedBox(height: 24),
          _buildPropertySection(
            title: 'Upload Details',
            children: [
              _buildPropertyRow('Uploaded At', _formatDateTime(widget.file.uploadedAt)),
              _buildPropertyRow('Starred', widget.file.isStarred ? 'Yes' : 'No'),
              _buildPropertyRow('Encrypted', widget.file.isEncrypted ? 'Yes' : 'No'),
            ],
          ),
          if (widget.file.metadata?.isNotEmpty == true) ...[
            const SizedBox(height: 24),
            _buildPropertySection(
              title: 'Metadata',
              children: widget.file.metadata!.entries
                  .map((entry) => _buildPropertyRow(entry.key, entry.value.toString()))
                  .toList(),
            ),
          ],
          if (widget.file.isTrashed) ...[
            const SizedBox(height: 24),
            _buildPropertySection(
              title: 'Trash Information',
              children: [
                _buildPropertyRow('In Trash', 'Yes'),
                if (widget.file.trashedAt != null)
                  _buildPropertyRow('Trashed At', _formatDateTime(widget.file.trashedAt!)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPropertySection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            onPressed: () => _copyToClipboard(value),
            icon: const Icon(Icons.copy, size: 16),
            tooltip: 'Copy',
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
        ],
      ),
    );
  }

  Widget _buildSharingTab() {
    return Consumer<SharingProvider>(
      builder: (context, sharingProvider, child) {
        if (sharingProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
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
                  'Error loading sharing information',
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
                  onPressed: () => sharingProvider.loadShareLinks(widget.file.id),
                  isCompact: true,
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSharingSummary(sharingProvider),
              const SizedBox(height: 24),
              if (sharingProvider.hasShareLinks)
                _buildShareLinksOverview(sharingProvider)
              else
                _buildNoShareLinks(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSharingSummary(SharingProvider provider) {
    final activeLinks = provider.activeShareLinks.length;
    final totalLinks = provider.shareLinks.length;
    final totalAccess = provider.shareLinks.fold<int>(
      0,
      (sum, link) => sum + link.accessCount,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sharing Summary',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.link,
                  label: 'Active Links',
                  value: activeLinks.toString(),
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.link_off,
                  label: 'Total Links',
                  value: totalLinks.toString(),
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.visibility,
                  label: 'Total Access',
                  value: totalAccess.toString(),
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
      ),
    );
  }

  Widget _buildShareLinksOverview(SharingProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Share Links',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        ...provider.shareLinks.map((link) => _buildShareLinkOverviewItem(link)),
      ],
    );
  }

  Widget _buildShareLinkOverviewItem(ShareLink link) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              link.permission.icon,
              color: link.isUsable ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    link.permission.displayName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    '${link.accessCount} access${link.accessCount == 1 ? '' : 'es'} • ${_formatDateTime(link.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: link.isUsable ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                link.isUsable ? 'Active' : 'Inactive',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: link.isUsable ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoShareLinks() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.share_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'File not shared',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'This file has not been shared with anyone yet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessLogsTab() {
    return Consumer<SharingProvider>(
      builder: (context, sharingProvider, child) {
        if (!sharingProvider.hasShareLinks) {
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
                  'No access logs',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Share this file to see access logs',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          );
        }

        return AccessLogsList(
          shareLinks: sharingProvider.shareLinks,
        );
      },
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        CustomButton(
          text: 'Share File',
          onPressed: () => _showShareDialog(),
          icon: Icons.share,
          isCompact: true,
        ),
        const Spacer(),
        CustomButton(
          text: 'Close',
          onPressed: () => Navigator.of(context).pop(),
          isOutlined: true,
          isCompact: true,
        ),
      ],
    );
  }

  void _showPreview() {
    // Implementation would depend on your existing preview dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preview functionality not implemented in this demo')),
    );
  }

  void _showShareDialog() {
    Navigator.of(context).pop(); // Close properties dialog
    // Implementation would show the share dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening share dialog...')),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}