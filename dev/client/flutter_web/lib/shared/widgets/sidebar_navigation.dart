import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/files/providers/file_provider.dart';
import '../../features/upload/providers/upload_provider.dart';
import '../../features/storage/providers/storage_provider.dart';
import '../../features/storage/services/storage_service.dart';
import '../enums/file_view_type.dart';

class SidebarNavigation extends StatelessWidget {
  const SidebarNavigation({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    return Container(
      width: isMobile ? 280 : 260,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          _buildNewButton(context),
          const SizedBox(height: 16),
          Expanded(
            child: _buildNavigationItems(context),
          ),
          _buildStorageInfo(context),
          _buildUserSection(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.cloud_upload_outlined,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'QuickUploader',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showUploadDialog(context),
          icon: const Icon(Icons.add, size: 20),
          label: const Text('New'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationItems(BuildContext context) {
    return Consumer<FileProvider>(
      builder: (context, fileProvider, child) {
        final stats = fileProvider.getFileStats();
        
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            _buildNavItem(
              context,
              icon: Icons.folder_outlined,
              selectedIcon: Icons.folder,
              label: 'My Files',
              count: stats['total'],
              isSelected: fileProvider.currentViewType == FileViewType.myFiles,
              onTap: () => fileProvider.loadFiles(),
            ),
            _buildNavItem(
              context,
              icon: Icons.access_time_outlined,
              selectedIcon: Icons.access_time,
              label: 'Recent',
              isSelected: fileProvider.currentViewType == FileViewType.recent,
              onTap: () => fileProvider.loadRecentFiles(),
            ),
            _buildNavItem(
              context,
              icon: Icons.image_outlined,
              selectedIcon: Icons.image,
              label: 'Images',
              count: stats['images'],
              isSelected: fileProvider.currentViewType == FileViewType.images,
              onTap: () => fileProvider.filterByType('image'),
            ),
            _buildNavItem(
              context,
              icon: Icons.description_outlined,
              selectedIcon: Icons.description,
              label: 'Documents',
              count: stats['documents'],
              isSelected: fileProvider.currentViewType == FileViewType.documents,
              onTap: () => fileProvider.filterByType('document'),
            ),
            _buildNavItem(
              context,
              icon: Icons.video_library_outlined,
              selectedIcon: Icons.video_library,
              label: 'Videos',
              count: stats['videos'],
              isSelected: fileProvider.currentViewType == FileViewType.videos,
              onTap: () => fileProvider.filterByType('video'),
            ),
            const Divider(height: 32),
            _buildNavItem(
              context,
              icon: Icons.star_outline,
              selectedIcon: Icons.star,
              label: 'Starred',
              isSelected: fileProvider.currentViewType == FileViewType.starred,
              onTap: () => fileProvider.loadStarredFiles(),
            ),
            const Divider(height: 32),
            _buildNavItem(
              context,
              icon: Icons.people_outline,
              selectedIcon: Icons.people,
              label: 'Shared with me',
              isSelected: fileProvider.currentViewType == FileViewType.sharedWithMe,
              onTap: () => fileProvider.loadSharedWithMeFiles(),
            ),
            const Divider(height: 32),
            _buildNavItem(
              context,
              icon: Icons.delete_outline,
              selectedIcon: Icons.delete,
              label: 'Trash',
              isSelected: fileProvider.currentViewType == FileViewType.trash,
              onTap: () => fileProvider.loadTrashedFiles(),
            ),
            // Admin Section
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                if (authProvider.user?.isAdmin == true) {
                  return Column(
                    children: [
                      const Divider(height: 32),
                      _buildNavItem(
                        context,
                        icon: Icons.admin_panel_settings_outlined,
                        selectedIcon: Icons.admin_panel_settings,
                        label: 'Admin Dashboard',
                        isSelected: false,
                        onTap: () => Navigator.pushNamed(context, '/admin'),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    int? count,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected 
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? selectedIcon : icon,
                  size: 20,
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? Theme.of(context).colorScheme.onPrimaryContainer
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                        ),
                  ),
                ),
                if (count != null && count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      count.toString(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStorageInfo(BuildContext context) {
    // Storage info disabled - return empty widget
    return const SizedBox.shrink();
  }

  Color _getStorageIconColor(BuildContext context, StorageWarningLevel level) {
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

  Widget _buildUserSection(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(
                  authProvider.user?.email.substring(0, 1).toUpperCase() ?? 'U',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      authProvider.user?.email.split('@')[0] ?? 'User',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      authProvider.user?.email ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'logout',
                    child: const Row(
                      children: [
                        Icon(Icons.logout, size: 18),
                        SizedBox(width: 12),
                        Text('Sign out'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'logout') {
                    authProvider.logout();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUploadDialog(BuildContext context) async {
    // Use a more reliable web file picker approach
    try {
      // Starting file picker from sidebar
      context.read<UploadProvider>().pickAndUploadFiles();
    } catch (e) {
      // File picker error from sidebar
    }
  }
}