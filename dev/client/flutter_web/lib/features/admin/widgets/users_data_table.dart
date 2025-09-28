import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../providers/admin_provider.dart';
import '../models/admin_user_model.dart';

class UsersDataTable extends StatefulWidget {
  final VoidCallback? onAddUser;
  final Function(AdminUser)? onEditUser;
  final Function(AdminUser)? onViewUser;

  const UsersDataTable({
    Key? key,
    this.onAddUser,
    this.onEditUser,
    this.onViewUser,
  }) : super(key: key);

  @override
  State<UsersDataTable> createState() => _UsersDataTableState();
}

class _UsersDataTableState extends State<UsersDataTable> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, child) {
        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, adminProvider),
              _buildSearchAndFilters(context, adminProvider),
              const Divider(height: 1),
              if (adminProvider.isLoadingUsers)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (adminProvider.users.isEmpty)
                _buildEmptyState(context)
              else
                Expanded(
                  child: _buildInfiniteScrollList(context, adminProvider),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, AdminProvider adminProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.people,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'User Management',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const Spacer(),
          if (widget.onAddUser != null)
            FilledButton.icon(
              onPressed: widget.onAddUser,
              icon: const Icon(Icons.add),
              label: const Text('Add User'),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context, AdminProvider adminProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search users by email, name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          adminProvider.clearSearch();
                        },
                        tooltip: 'Clear search',
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: (value) {
                setState(() {}); // Rebuild to show/hide clear button
                adminProvider.autoSearchUsers(value);
              },
              onSubmitted: (value) => adminProvider.searchUsers(value),
            ),
          ),
          const SizedBox(width: 16),
          FilledButton.icon(
            onPressed: () => adminProvider.refresh(),
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
              foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(64),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No users found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start by adding your first user',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfiniteScrollList(BuildContext context, AdminProvider adminProvider) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    if (isMobile) {
      return _buildMobileInfiniteList(context, adminProvider);
    }

    return _buildDesktopInfiniteList(context, adminProvider);
  }

  Widget _buildDesktopInfiniteList(BuildContext context, AdminProvider adminProvider) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          if (adminProvider.hasMoreUsers && !adminProvider.isLoadingMore) {
            adminProvider.loadMoreUsers();
          }
        }
        return false;
      },
      child: ListView.builder(
        itemCount: adminProvider.users.length + (adminProvider.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == adminProvider.users.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final user = adminProvider.users[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildUserCell(context, user),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildRoleChip(context, user.role),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatusChip(context, user.status),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: _buildStorageCell(context, user),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      _formatDate(user.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: 16),
                  _buildActionButtons(context, adminProvider, user),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMobileInfiniteList(BuildContext context, AdminProvider adminProvider) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          if (adminProvider.hasMoreUsers && !adminProvider.isLoadingMore) {
            adminProvider.loadMoreUsers();
          }
        }
        return false;
      },
      child: ListView.separated(
        itemCount: adminProvider.users.length + (adminProvider.isLoadingMore ? 1 : 0),
        separatorBuilder: (context, index) {
          if (index == adminProvider.users.length - 1 && adminProvider.isLoadingMore) {
            return const SizedBox.shrink();
          }
          return const Divider(height: 1);
        },
        itemBuilder: (context, index) {
          if (index == adminProvider.users.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final user = adminProvider.users[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                user.email.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(user.displayName),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildRoleChip(context, user.role),
                    const SizedBox(width: 8),
                    _buildStatusChip(context, user.status),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) => _handleMobileAction(context, adminProvider, user, value),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility),
                      SizedBox(width: 8),
                      Text('View'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'recalculate',
                  child: Row(
                    children: [
                      Icon(Icons.calculate, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Recalculate Storage'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'toggle',
                  child: Row(
                    children: [
                      Icon(
                        user.status == UserStatus.active ? Icons.toggle_on : Icons.toggle_off,
                        color: user.status == UserStatus.active ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(user.status == UserStatus.active ? 'Disable User' : 'Enable User'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
            isThreeLine: true,
          );
        },
      ),
    );
  }

  Widget _buildUserCell(BuildContext context, AdminUser user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            user.email.substring(0, 1).toUpperCase(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              Text(
                user.email,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoleChip(BuildContext context, UserRole role) {
    final isAdmin = role == UserRole.admin;
    return Chip(
      label: Text(
        isAdmin ? 'Admin' : 'User',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isAdmin
              ? Theme.of(context).colorScheme.onSecondaryContainer
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      backgroundColor: isAdmin
          ? Theme.of(context).colorScheme.secondaryContainer
          : Theme.of(context).colorScheme.surfaceVariant,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildStatusChip(BuildContext context, UserStatus status) {
    final isActive = status == UserStatus.active;
    return Chip(
      label: Text(
        isActive ? 'Active' : 'Disabled',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isActive
              ? Theme.of(context).colorScheme.onPrimaryContainer
              : Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      backgroundColor: isActive
          ? Theme.of(context).colorScheme.primaryContainer
          : Theme.of(context).colorScheme.errorContainer,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildStorageCell(BuildContext context, AdminUser user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${user.storageUsedFormatted} / ${user.storageLimitFormatted}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: user.storageUsagePercentage / 100,
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
          valueColor: AlwaysStoppedAnimation(
            user.storageUsagePercentage > 80
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.primary,
          ),
          minHeight: 3,
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, AdminProvider adminProvider, AdminUser user) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility, size: 18),
          tooltip: 'View Details',
          onPressed: () => widget.onViewUser?.call(user),
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
        IconButton(
          icon: const Icon(Icons.edit, size: 18),
          tooltip: 'Edit User',
          onPressed: () => widget.onEditUser?.call(user),
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
        IconButton(
          icon: const Icon(Icons.calculate, color: Colors.blue, size: 18),
          tooltip: 'Recalculate Storage',
          onPressed: () => _showRecalculateStorageConfirmation(context, adminProvider, user),
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
        IconButton(
          icon: Icon(
            user.status == UserStatus.active ? Icons.toggle_on : Icons.toggle_off,
            size: 18,
            color: user.status == UserStatus.active ? Colors.green : Colors.red,
          ),
          tooltip: 'Toggle Status',
          onPressed: () => _toggleUserStatus(context, adminProvider, user),
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red, size: 18),
          tooltip: 'Delete User',
          onPressed: () => _showDeleteConfirmation(context, adminProvider, user),
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
      ],
    );
  }


  void _handleMobileAction(BuildContext context, AdminProvider adminProvider, AdminUser user, String action) {
    switch (action) {
      case 'view':
        widget.onViewUser?.call(user);
        break;
      case 'edit':
        widget.onEditUser?.call(user);
        break;
      case 'recalculate':
        _showRecalculateStorageConfirmation(context, adminProvider, user);
        break;
      case 'toggle':
        _toggleUserStatus(context, adminProvider, user);
        break;
      case 'delete':
        _showDeleteConfirmation(context, adminProvider, user);
        break;
    }
  }

  void _toggleUserStatus(BuildContext context, AdminProvider adminProvider, AdminUser user) async {
    final success = await adminProvider.toggleUserStatus(user.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'User status updated successfully'
                : 'Failed to update user status',
          ),
          backgroundColor: success
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.errorContainer,
        ),
      );
    }
  }

  void _showDeleteConfirmation(BuildContext context, AdminProvider adminProvider, AdminUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to delete ${user.displayName}?\n\n'
          'This will permanently delete the user and all their files. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await adminProvider.deleteUser(user.id);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'User deleted successfully'
                          : 'Failed to delete user',
                    ),
                    backgroundColor: success
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.errorContainer,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showRecalculateStorageConfirmation(BuildContext context, AdminProvider adminProvider, AdminUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recalculate Storage'),
        content: Text(
          'Are you sure you want to recalculate storage for ${user.displayName}?\n\n'
          'This will calculate actual storage usage based on their current files and update their storage quota accordingly.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await adminProvider.recalculateUserStorage(user.id);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Storage recalculated successfully'
                          : 'Failed to recalculate storage',
                    ),
                    backgroundColor: success
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.errorContainer,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: const Text('Recalculate'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}