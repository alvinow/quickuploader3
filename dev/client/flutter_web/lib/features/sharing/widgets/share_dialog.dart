import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../files/models/file_model.dart';
import '../models/sharing_model.dart';
import '../providers/sharing_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import 'share_link_item.dart';
import 'share_settings_form.dart';

class ShareDialog extends StatefulWidget {
  final FileItem file;

  const ShareDialog({
    Key? key,
    required this.file,
  }) : super(key: key);

  @override
  State<ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<ShareDialog> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isCreatingLink = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Load existing share links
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
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildFileInfo(),
            const SizedBox(height: 24),
            _buildTabBar(),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildShareLinksTab(),
                  _buildCreateLinkTab(),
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
          Icons.share,
          size: 28,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Text(
          'Share File',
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

  Widget _buildFileInfo() {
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.file.originalName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.file.formattedSize} • ${widget.file.mimeType}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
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
      radius: 24,
      backgroundColor: color.withOpacity(0.1),
      child: Icon(iconData, color: color, size: 24),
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
        labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
        tabs: const [
          Tab(
            icon: Icon(Icons.link, size: 20),
            text: 'Share Links',
          ),
          Tab(
            icon: Icon(Icons.add_link, size: 20),
            text: 'Create Link',
          ),
        ],
      ),
    );
  }

  Widget _buildShareLinksTab() {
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
                  'Error loading share links',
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

        if (!sharingProvider.hasShareLinks) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.link_off,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  'No share links yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Create a share link to allow others to access this file',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Create Link',
                  onPressed: () => _tabController.animateTo(1),
                  icon: Icons.add_link,
                  isCompact: true,
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Text(
                  'Active Links',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => sharingProvider.refreshShareLinks(widget.file.id),
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: sharingProvider.shareLinks.length,
                itemBuilder: (context, index) {
                  final shareLink = sharingProvider.shareLinks[index];
                  return ShareLinkItem(
                    shareLink: shareLink,
                    file: widget.file,
                    onCopyLink: () => _copyToClipboard(shareLink.url),
                    onEdit: () => _editShareLink(shareLink),
                    onDelete: () => _deleteShareLink(shareLink),
                    onToggleStatus: () => _toggleShareLinkStatus(shareLink),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCreateLinkTab() {
    return ShareSettingsForm(
      onCreateLink: _createShareLink,
      isLoading: _isCreatingLink,
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Text(
          'Share links expire automatically for security',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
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

  Future<void> _createShareLink(ShareSettings settings) async {
    setState(() {
      _isCreatingLink = true;
    });

    try {
      final shareLink = await context.read<SharingProvider>().createShareLink(
            widget.file.id,
            settings,
          );

      if (shareLink != null) {
        // Switch to share links tab to show the new link
        _tabController.animateTo(0);
        
        // Show success message and copy link
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Share link created successfully'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'Copy Link',
                onPressed: () => _copyToClipboard(shareLink.url),
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to create share link'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingLink = false;
        });
      }
    }
  }

  void _copyToClipboard(String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link copied to clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _editShareLink(ShareLink shareLink) {
    // Navigate to edit tab with pre-filled settings
    // This would require additional state management
    _tabController.animateTo(1);
  }

  Future<void> _deleteShareLink(ShareLink shareLink) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Share Link'),
        content: const Text('Are you sure you want to delete this share link? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await context.read<SharingProvider>().deleteShareLink(widget.file.id, shareLink.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'Share link deleted' : 'Failed to delete share link',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleShareLinkStatus(ShareLink shareLink) async {
    final success = await context.read<SharingProvider>().toggleShareLinkStatus(shareLink.id);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success 
              ? (shareLink.isActive ? 'Share link disabled' : 'Share link enabled')
              : 'Failed to update share link',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}