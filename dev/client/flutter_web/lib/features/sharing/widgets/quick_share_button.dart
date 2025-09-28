import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../files/models/file_model.dart';
import '../models/sharing_model.dart';
import '../providers/sharing_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import 'share_dialog.dart';

class QuickShareButton extends StatefulWidget {
  final FileItem file;
  final bool isCompact;
  final bool showLabel;

  const QuickShareButton({
    Key? key,
    required this.file,
    this.isCompact = false,
    this.showLabel = true,
  }) : super(key: key);

  @override
  State<QuickShareButton> createState() => _QuickShareButtonState();
}

class _QuickShareButtonState extends State<QuickShareButton> {
  bool _isCreatingQuickLink = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<SharingProvider>(
      builder: (context, sharingProvider, child) {
        // Check if file already has an active share link
        final hasActiveLink = sharingProvider.activeShareLinks.isNotEmpty;

        return PopupMenuButton<String>(
          child: widget.isCompact
              ? IconButton(
                  icon: Icon(
                    hasActiveLink ? Icons.share : Icons.share_outlined,
                    color: hasActiveLink ? Colors.green : Colors.blue,
                  ),
                  onPressed: null, // Handled by PopupMenuButton
                  tooltip: 'Share options',
                )
              : CustomButton(
                  text: widget.showLabel ? 'Share' : '',
                  onPressed: null, // Handled by PopupMenuButton
                  icon: hasActiveLink ? Icons.share : Icons.share_outlined,
                  isCompact: widget.isCompact,
                  backgroundColor: hasActiveLink ? Colors.green : Colors.blue,
                  isLoading: _isCreatingQuickLink,
                ),
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: 'quick_share',
              child: Row(
                children: [
                  Icon(
                    Icons.link,
                    size: 18,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text('Quick Share Link'),
                  const Spacer(),
                  if (_isCreatingQuickLink)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'advanced_share',
              child: const Row(
                children: [
                  Icon(Icons.settings, size: 18),
                  SizedBox(width: 8),
                  Text('Advanced Sharing'),
                ],
              ),
            ),
            if (hasActiveLink) ...[
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'copy_link',
                child: const Row(
                  children: [
                    Icon(Icons.copy, size: 18, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Copy Existing Link'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'manage_links',
                child: const Row(
                  children: [
                    Icon(Icons.manage_accounts, size: 18),
                    SizedBox(width: 8),
                    Text('Manage Links'),
                  ],
                ),
              ),
            ],
          ],
          onSelected: (value) => _handleShareAction(context, value),
        );
      },
    );
  }

  Future<void> _handleShareAction(BuildContext context, String action) async {
    switch (action) {
      case 'quick_share':
        await _createQuickShareLink(context);
        break;
      case 'advanced_share':
        _showAdvancedShareDialog(context);
        break;
      case 'copy_link':
        await _copyExistingLink(context);
        break;
      case 'manage_links':
        _showAdvancedShareDialog(context);
        break;
    }
  }

  Future<void> _createQuickShareLink(context) async {
    setState(() {
      _isCreatingQuickLink = true;
    });

    try {
      final sharingProvider = context.read<SharingProvider>();
      
      // Check if there's already an active link
      final existingLinks = await _loadAndGetActiveLinks(sharingProvider);
      
      if (existingLinks.isNotEmpty) {
        // Copy existing link
        final link = existingLinks.first;
        await Clipboard.setData(ClipboardData(text: link.url));
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Existing share link copied to clipboard'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'Manage',
                onPressed: () => _showAdvancedShareDialog(context),
              ),
            ),
          );
        }
      } else {
        // Create new quick share link with default settings
        final defaultSettings = ShareSettings(
          permission: SharePermission.download,
          expiresAt: DateTime.now().add(const Duration(days: 7)), // 7 days default
          requirePassword: false,
        );

        final shareLink = await sharingProvider.createShareLink(
          widget.file.id,
          defaultSettings,
        );

        if (shareLink != null && mounted) {
          await Clipboard.setData(ClipboardData(text: shareLink.url));
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Share link created and copied to clipboard'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'Manage',
                onPressed: () => _showAdvancedShareDialog(context),
              ),
            ),
          );
        } else if (mounted) {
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
          _isCreatingQuickLink = false;
        });
      }
    }
  }

  Future<List<ShareLink>> _loadAndGetActiveLinks(SharingProvider provider) async {
    await provider.loadShareLinks(widget.file.id);
    return provider.activeShareLinks;
  }

  Future<void> _copyExistingLink(BuildContext context) async {
    final sharingProvider = context.read<SharingProvider>();
    final activeLinks = sharingProvider.activeShareLinks;
    
    if (activeLinks.isNotEmpty) {
      final link = activeLinks.first;
      await Clipboard.setData(ClipboardData(text: link.url));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Share link copied to clipboard'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _showAdvancedShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ShareDialog(file: widget.file),
    );
  }
}