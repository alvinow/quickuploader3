import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/access_control_model.dart';
import '../providers/access_control_provider.dart';

class PermissionManagementDialog extends StatefulWidget {
  final String fileId;
  final String fileName;

  const PermissionManagementDialog({
    Key? key,
    required this.fileId,
    required this.fileName,
  }) : super(key: key);

  @override
  State<PermissionManagementDialog> createState() => _PermissionManagementDialogState();
}

class _PermissionManagementDialogState extends State<PermissionManagementDialog>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _emailController = TextEditingController();
  AccessLevel _selectedAccessLevel = AccessLevel.view;
  DateTime? _expirationDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = context.read<AccessControlProvider>();
    await Future.wait([
      provider.loadFileVisibility(widget.fileId),
      provider.loadFilePermissions(widget.fileId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildVisibilitySection(),
            const SizedBox(height: 24),
            _buildTabBar(),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildShareTab(),
                  _buildPermissionsTab(),
                ],
              ),
            ),
            _buildActions(),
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
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Share "${widget.fileName}"',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Manage file permissions and visibility',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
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

  Widget _buildVisibilitySection() {
    return Consumer<AccessControlProvider>(
      builder: (context, provider, child) {
        final visibility = provider.currentFileVisibility;
        
        if (visibility == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: visibility.visibility.color.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    visibility.visibility.icon,
                    color: visibility.visibility.color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'File Visibility: ${visibility.visibility.displayName}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                visibility.visibility.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              if (visibility.isPublic && visibility.hasPublicLink) ...[
                const SizedBox(height: 12),
                _buildPublicLinkSection(visibility),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPublicLinkSection(FileVisibilityInfo visibility) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Public link:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  visibility.publicShareUrl!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _copyToClipboard(visibility.publicShareUrl!),
                icon: const Icon(Icons.copy, size: 18),
                tooltip: 'Copy link',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      tabs: const [
        Tab(text: 'Share with users'),
        Tab(text: 'Permissions'),
      ],
    );
  }

  Widget _buildShareTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAddUserForm(),
        const SizedBox(height: 16),
        Expanded(child: _buildRecentlySharedList()),
      ],
    );
  }

  Widget _buildAddUserForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add people',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    hintText: 'Enter email to share with',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<AccessLevel>(
                  value: _selectedAccessLevel,
                  decoration: const InputDecoration(
                    labelText: 'Access Level',
                    border: OutlineInputBorder(),
                  ),
                  items: AccessLevel.values.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Row(
                        children: [
                          Icon(level.icon, size: 16, color: level.color),
                          const SizedBox(width: 8),
                          Text(level.displayName),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedAccessLevel = value!;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _selectExpirationDate(),
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    _expirationDate != null
                        ? 'Expires: ${_formatDate(_expirationDate!)}'
                        : 'Set expiration (optional)',
                  ),
                ),
              ),
              if (_expirationDate != null)
                IconButton(
                  onPressed: () => setState(() => _expirationDate = null),
                  icon: const Icon(Icons.clear),
                  tooltip: 'Remove expiration',
                ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _shareWithUser,
                icon: const Icon(Icons.person_add),
                label: const Text('Share'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsTab() {
    return Consumer<AccessControlProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final permissions = provider.filePermissions;

        if (permissions.isEmpty) {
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
                  'No permissions granted yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Share this file with users to see permissions here',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: permissions.length,
          itemBuilder: (context, index) {
            final permission = permissions[index];
            return _buildPermissionItem(permission);
          },
        );
      },
    );
  }

  Widget _buildPermissionItem(FilePermission permission) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: permission.accessLevel.color.withOpacity(0.2),
          child: Text(
            permission.userEmail.substring(0, 1).toUpperCase(),
            style: TextStyle(
              color: permission.accessLevel.color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(permission.userName.isNotEmpty ? permission.userName : permission.userEmail),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(permission.userEmail),
            const SizedBox(height: 4),
            Row(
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
                if (permission.expiresAt != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.schedule,
                    size: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Expires ${_formatDate(permission.expiresAt!)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: 'edit',
              child: const Row(
                children: [
                  Icon(Icons.edit, size: 18),
                  SizedBox(width: 12),
                  Text('Edit permission'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'remove',
              child: Row(
                children: [
                  Icon(Icons.remove_circle, size: 18, color: Colors.red.shade600),
                  const SizedBox(width: 12),
                  Text(
                    'Remove access',
                    style: TextStyle(color: Colors.red.shade600),
                  ),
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
      ),
    );
  }

  Widget _buildRecentlySharedList() {
    return Consumer<AccessControlProvider>(
      builder: (context, provider, child) {
        final permissions = provider.filePermissions.take(3).toList();
        
        if (permissions.isEmpty) {
          return const SizedBox();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recently shared with',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...permissions.map((permission) => _buildCompactPermissionItem(permission)),
          ],
        );
      },
    );
  }

  Widget _buildCompactPermissionItem(FilePermission permission) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: permission.accessLevel.color.withOpacity(0.2),
            child: Text(
              permission.userEmail.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: permission.accessLevel.color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permission.userEmail,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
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
              ],
            ),
          ),
        ],
      ),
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

  Future<void> _selectExpirationDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _expirationDate = date;
      });
    }
  }

  Future<void> _shareWithUser() async {
    if (_emailController.text.trim().isEmpty) return;

    final provider = context.read<AccessControlProvider>();
    final success = await provider.shareFileWithUserEmail(
      widget.fileId,
      _emailController.text.trim(),
      _selectedAccessLevel,
      expiresAt: _expirationDate,
    );

    if (success) {
      _emailController.clear();
      setState(() {
        _expirationDate = null;
        _selectedAccessLevel = AccessLevel.view;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File shared successfully'),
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
    // Show edit permission dialog
    showDialog(
      context: context,
      builder: (context) => _EditPermissionDialog(
        permission: permission,
        onUpdate: (accessLevel, expiresAt) async {
          final provider = context.read<AccessControlProvider>();
          await provider.updatePermission(
            widget.fileId,
            permission.userId,
            accessLevel,
            expiresAt: expiresAt,
          );
        },
      ),
    );
  }

  Future<void> _removePermission(FilePermission permission) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove access'),
        content: Text(
          'Remove access for ${permission.userEmail}? They will no longer be able to access this file.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final provider = context.read<AccessControlProvider>();
      await provider.revokePermission(widget.fileId, permission.userId);
    }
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _EditPermissionDialog extends StatefulWidget {
  final FilePermission permission;
  final Function(AccessLevel, DateTime?) onUpdate;

  const _EditPermissionDialog({
    required this.permission,
    required this.onUpdate,
  });

  @override
  State<_EditPermissionDialog> createState() => __EditPermissionDialogState();
}

class __EditPermissionDialogState extends State<_EditPermissionDialog> {
  late AccessLevel _accessLevel;
  DateTime? _expiresAt;

  @override
  void initState() {
    super.initState();
    _accessLevel = widget.permission.accessLevel;
    _expiresAt = widget.permission.expiresAt;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit permission for ${widget.permission.userEmail}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<AccessLevel>(
            value: _accessLevel,
            decoration: const InputDecoration(
              labelText: 'Access Level',
              border: OutlineInputBorder(),
            ),
            items: AccessLevel.values.map((level) {
              return DropdownMenuItem(
                value: level,
                child: Row(
                  children: [
                    Icon(level.icon, size: 16, color: level.color),
                    const SizedBox(width: 8),
                    Text(level.displayName),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _accessLevel = value!;
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _expiresAt ?? DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        _expiresAt = date;
                      });
                    }
                  },
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    _expiresAt != null
                        ? 'Expires: ${_expiresAt!.day}/${_expiresAt!.month}/${_expiresAt!.year}'
                        : 'Set expiration',
                  ),
                ),
              ),
              if (_expiresAt != null)
                IconButton(
                  onPressed: () => setState(() => _expiresAt = null),
                  icon: const Icon(Icons.clear),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onUpdate(_accessLevel, _expiresAt);
            Navigator.of(context).pop();
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}