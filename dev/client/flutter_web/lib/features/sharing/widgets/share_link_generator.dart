import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/access_control_model.dart';
import '../providers/access_control_provider.dart';

class ShareLinkGenerator extends StatefulWidget {
  final String fileId;
  final String fileName;

  const ShareLinkGenerator({
    Key? key,
    required this.fileId,
    required this.fileName,
  }) : super(key: key);

  @override
  State<ShareLinkGenerator> createState() => _ShareLinkGeneratorState();
}

class _ShareLinkGeneratorState extends State<ShareLinkGenerator> {
  FileVisibilityInfo? _visibilityInfo;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadVisibilityInfo();
  }

  Future<void> _loadVisibilityInfo() async {
    setState(() {
      _isLoading = true;
    });

    final provider = context.read<AccessControlProvider>();
    await provider.loadFileVisibility(widget.fileId);
    
    setState(() {
      _visibilityInfo = provider.currentFileVisibility;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_visibilityInfo != null)
              _buildContent()
            else
              _buildErrorState(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.link,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Share Link',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                widget.fileName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildVisibilityToggle(),
        const SizedBox(height: 24),
        if (_visibilityInfo!.visibility == FileVisibility.private)
          _buildPrivateFileState()
        else
          _buildPublicFileState(),
      ],
    );
  }

  Widget _buildPrivateFileState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lock,
                color: Colors.orange.shade600,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Private File',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This file is private. Only people with explicit permissions can access it.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.orange.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'To share this file:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _buildActionOption(
          icon: Icons.public,
          title: 'Make public',
          description: 'Anyone with the link can view this file',
          buttonText: 'Make Public',
          onPressed: () => _makePublic(),
          color: Colors.green,
        ),
        const SizedBox(height: 12),
        _buildActionOption(
          icon: Icons.person_add,
          title: 'Share with specific people',
          description: 'Give specific users access to this file',
          buttonText: 'Manage Access',
          onPressed: () => _managePermissions(),
          color: Colors.blue,
        ),
        const SizedBox(height: 20),
        _buildUserPermissionSection(),
        const SizedBox(height: 20),
        _buildActions(),
      ],
    );
  }

  Widget _buildPublicFileState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(
                Icons.public,
                color: Colors.green.shade600,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Public File',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Anyone with this link can view and download the file.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (_visibilityInfo!.hasPublicLink) ...[
          Text(
            'Share this link:',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildLinkContainer(_visibilityInfo!.publicShareUrl!),
          const SizedBox(height: 20),
          _buildLinkActions(),
          const SizedBox(height: 20),
          Divider(color: Theme.of(context).colorScheme.outline.withOpacity(0.2)),
          const SizedBox(height: 16),
          _buildAdditionalOptions(),
        ],
        const SizedBox(height: 20),
        _buildActions(),
      ],
    );
  }

  Widget _buildLinkContainer(String link) {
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
          Expanded(
            child: Text(
              link,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                color: Theme.of(context).colorScheme.primary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () => _copyToClipboard(link),
            icon: const Icon(Icons.copy, size: 20),
            tooltip: 'Copy link',
          ),
        ],
      ),
    );
  }

  Widget _buildLinkActions() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ElevatedButton.icon(
          onPressed: () => _copyToClipboard(_visibilityInfo!.publicShareUrl!),
          icon: const Icon(Icons.copy, size: 18),
          label: const Text('Copy Link'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        OutlinedButton.icon(
          onPressed: _shareViaEmail,
          icon: const Icon(Icons.email, size: 18),
          label: const Text('Email'),
        ),
        OutlinedButton.icon(
          onPressed: _generateQRCode,
          icon: const Icon(Icons.qr_code, size: 18),
          label: const Text('QR Code'),
        ),
      ],
    );
  }

  Widget _buildAdditionalOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional options:',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: Icon(
            Icons.lock,
            color: Colors.orange.shade600,
          ),
          title: const Text('Make private'),
          subtitle: const Text('Restrict access to specific people'),
          trailing: TextButton(
            onPressed: _makePrivate,
            child: const Text('Change'),
          ),
          contentPadding: EdgeInsets.zero,
        ),
        ListTile(
          leading: Icon(
            Icons.people,
            color: Colors.blue.shade600,
          ),
          title: const Text('Manage permissions'),
          subtitle: const Text('Add or remove people who can access this file'),
          trailing: TextButton(
            onPressed: _managePermissions,
            child: const Text('Manage'),
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildActionOption({
    required IconData icon,
    required String title,
    required String description,
    required String buttonText,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: onPressed,
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Column(
      children: [
        Icon(
          Icons.error_outline,
          size: 48,
          color: Colors.red.shade400,
        ),
        const SizedBox(height: 16),
        Text(
          'Unable to load file information',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.red.shade600,
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _loadVisibilityInfo,
          child: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  Future<void> _makePublic() async {
    final provider = context.read<AccessControlProvider>();
    final success = await provider.updateFileVisibility(widget.fileId, FileVisibility.public);
    
    if (success) {
      setState(() {
        _visibilityInfo = provider.currentFileVisibility;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File is now public'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to make file public'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _makePrivate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Make file private'),
        content: const Text(
          'This will disable public access to the file. Only people with explicit permissions will be able to access it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('Make Private'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final provider = context.read<AccessControlProvider>();
      final success = await provider.updateFileVisibility(widget.fileId, FileVisibility.private);
      
      if (success) {
        setState(() {
          _visibilityInfo = provider.currentFileVisibility;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File is now private'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'Failed to make file private'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _managePermissions() {
    Navigator.of(context).pop();
    // TODO: Open permission management dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening permission management...'),
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareViaEmail() {
    // TODO: Implement email sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening email client...'),
      ),
    );
  }

  void _generateQRCode() {
    if (_visibilityInfo?.publicShareUrl != null) {
      showDialog(
        context: context,
        builder: (context) => _QRCodeDialog(
          url: _visibilityInfo!.publicShareUrl!,
          fileName: widget.fileName,
        ),
      );
    }
  }

  Widget _buildVisibilityToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'File Visibility',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildVisibilityOption(
                  FileVisibility.private,
                  Icons.lock,
                  'Private',
                  'Only people with permissions can access',
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildVisibilityOption(
                  FileVisibility.public,
                  Icons.public,
                  'Public',
                  'Anyone with the link can access',
                  Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVisibilityOption(
    FileVisibility visibility,
    IconData icon,
    String title,
    String description,
    Color color,
  ) {
    final isSelected = _visibilityInfo!.visibility == visibility;
    
    return GestureDetector(
      onTap: () => _changeVisibility(visibility),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? color : Theme.of(context).colorScheme.onSurfaceVariant,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? color : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserPermissionSection() {
    return Consumer<AccessControlProvider>(
      builder: (context, provider, child) {
        final permissions = provider.currentFilePermissions ?? [];
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.people,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'People with access',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _showAddUserDialog,
                    icon: const Icon(Icons.person_add, size: 18),
                    label: const Text('Add People'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (permissions.isEmpty)
                _buildEmptyPermissionsState()
              else
                ...permissions.map((permission) => _buildPermissionItem(permission)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyPermissionsState() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'No users have been given access to this file yet. Click "Add People" to share with specific users.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionItem(FilePermission permission) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Text(
              permission.userEmail.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permission.userName.isNotEmpty ? permission.userName : permission.userEmail,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (permission.userName.isNotEmpty)
                  Text(
                    permission.userEmail,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: permission.accessLevel.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: permission.accessLevel.color.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  permission.accessLevel.icon,
                  size: 12,
                  color: permission.accessLevel.color,
                ),
                const SizedBox(width: 4),
                Text(
                  permission.accessLevel.displayName,
                  style: TextStyle(
                    color: permission.accessLevel.color,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: const Row(
                  children: [
                    Icon(Icons.edit, size: 16),
                    SizedBox(width: 8),
                    Text('Edit Access'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 16, color: Colors.red.shade600),
                    const SizedBox(width: 8),
                    Text('Remove Access', style: TextStyle(color: Colors.red.shade600)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                _editPermission(permission);
              } else if (value == 'remove') {
                _removePermission(permission);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _changeVisibility(FileVisibility newVisibility) async {
    if (_visibilityInfo!.visibility == newVisibility) return;

    final provider = context.read<AccessControlProvider>();
    final success = await provider.updateFileVisibility(widget.fileId, newVisibility);
    
    if (success) {
      setState(() {
        _visibilityInfo = provider.currentFileVisibility;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File is now ${newVisibility.displayName.toLowerCase()}'),
            backgroundColor: newVisibility == FileVisibility.public ? Colors.green : Colors.orange,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to change file visibility'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddUserDialog() {
    final emailController = TextEditingController();
    AccessLevel selectedLevel = AccessLevel.view;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Share with User'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  hintText: 'Enter user email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              Text(
                'Access Level:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...AccessLevel.values.where((level) => level != AccessLevel.owner).map(
                (level) => RadioListTile<AccessLevel>(
                  title: Row(
                    children: [
                      Icon(level.icon, size: 16, color: level.color),
                      const SizedBox(width: 8),
                      Text(level.displayName),
                    ],
                  ),
                  subtitle: Text(level.description),
                  value: level,
                  groupValue: selectedLevel,
                  onChanged: (value) => setState(() => selectedLevel = value!),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty) return;

                Navigator.of(context).pop();
                await _addUserPermission(email, selectedLevel);
              },
              child: const Text('Share'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addUserPermission(String email, AccessLevel accessLevel) async {
    final provider = context.read<AccessControlProvider>();
    final success = await provider.shareFileWithUser(
      widget.fileId,
      ShareFileRequest(userEmail: email, accessLevel: accessLevel),
    );
    
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Shared with $email'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to share file'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editPermission(FilePermission permission) {
    AccessLevel selectedLevel = permission.accessLevel;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Edit Access for ${permission.userEmail}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current access level: ${permission.accessLevel.displayName}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'New Access Level:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...AccessLevel.values.where((level) => level != AccessLevel.owner).map(
                (level) => RadioListTile<AccessLevel>(
                  title: Row(
                    children: [
                      Icon(level.icon, size: 16, color: level.color),
                      const SizedBox(width: 8),
                      Text(level.displayName),
                    ],
                  ),
                  subtitle: Text(level.description),
                  value: level,
                  groupValue: selectedLevel,
                  onChanged: (value) => setState(() => selectedLevel = value!),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedLevel == permission.accessLevel ? null : () async {
                Navigator.of(context).pop();
                await _updateUserPermission(permission.userId, selectedLevel);
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateUserPermission(String userId, AccessLevel newAccessLevel) async {
    final provider = context.read<AccessControlProvider>();
    final success = await provider.updateUserPermission(widget.fileId, userId, newAccessLevel);
    
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Permission updated to ${newAccessLevel.displayName}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to update permission'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removePermission(FilePermission permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Access'),
        content: Text('Remove access for ${permission.userEmail}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final provider = context.read<AccessControlProvider>();
              await provider.removeUserPermission(widget.fileId, permission.userId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _QRCodeDialog extends StatelessWidget {
  final String url;
  final String fileName;

  const _QRCodeDialog({
    required this.url,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('QR Code for $fileName'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'QR Code\n(Placeholder)',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Scan to access the file',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: url));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Link copied to clipboard'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: const Text('Copy Link'),
        ),
      ],
    );
  }
}