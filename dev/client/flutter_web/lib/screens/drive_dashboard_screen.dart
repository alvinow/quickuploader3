import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../features/files/providers/file_provider.dart';
import '../features/upload/providers/upload_provider.dart';
import '../features/files/widgets/file_grid_view.dart';
import '../features/files/widgets/file_list.dart';
import '../features/files/widgets/trash_view.dart';
import '../features/sharing/widgets/shared_with_me_view.dart';
import '../features/upload/widgets/upload_progress_list.dart';
import '../shared/widgets/sidebar_navigation.dart';
import '../shared/widgets/drive_toolbar.dart';
import '../shared/enums/view_mode.dart';
import '../shared/enums/file_view_type.dart';

class DriveDashboardScreen extends StatefulWidget {
  const DriveDashboardScreen({Key? key}) : super(key: key);

  @override
  State<DriveDashboardScreen> createState() => _DriveDashboardScreenState();
}

class _DriveDashboardScreenState extends State<DriveDashboardScreen> {
  ViewMode _viewMode = ViewMode.grid;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FileProvider>().loadFiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile ? const SidebarNavigation() : null,
      body: Row(
        children: [
          if (!isMobile) const SidebarNavigation(),
          Expanded(
            child: Column(
              children: [
                DriveToolbar(
                  viewMode: _viewMode,
                  onViewModeChanged: (mode) => setState(() => _viewMode = mode),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      _buildMainContent(),
                      _buildUploadOverlay(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Consumer<FileProvider>(
      builder: (context, fileProvider, child) {
        // Show special trash view for trash files
        if (fileProvider.currentViewType == FileViewType.trash) {
          return const TrashView();
        }
        
        // Show shared with me view for shared files
        if (fileProvider.currentViewType == FileViewType.sharedWithMe) {
          return const SharedWithMeView();
        }
        
        // Show normal grid or list view for other file types
        if (_viewMode == ViewMode.grid) {
          return const FileGridView();
        } else {
          return const FileList();
        }
      },
    );
  }

  Widget _buildUploadOverlay() {
    return Consumer<UploadProvider>(
      builder: (context, uploadProvider, child) {
        // Show error if there's one
        if (uploadProvider.error != null) {
          return Positioned(
            bottom: 16,
            right: 16,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 320,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        uploadProvider.error!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => uploadProvider.clearError(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!uploadProvider.hasActiveUploads) {
          return const SizedBox.shrink();
        }

        return Positioned(
          bottom: 16,
          right: 16,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 320,
              height: 200,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.upload_file,
                          size: 18,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Uploading',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            // Minimize overlay
                          },
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: UploadProgressList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

}