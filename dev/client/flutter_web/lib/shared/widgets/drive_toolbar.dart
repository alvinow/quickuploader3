import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../features/files/providers/file_provider.dart';
import '../enums/view_mode.dart';
import '../enums/file_view_type.dart';
import 'language_selector.dart';

class DriveToolbar extends StatefulWidget {
  final ViewMode viewMode;
  final ValueChanged<ViewMode> onViewModeChanged;

  const DriveToolbar({
    Key? key,
    required this.viewMode,
    required this.onViewModeChanged,
  }) : super(key: key);

  @override
  State<DriveToolbar> createState() => _DriveToolbarState();
}

class _DriveToolbarState extends State<DriveToolbar> {
  final _searchController = TextEditingController();
  bool _isSearchExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (isMobile) ...[
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
            const SizedBox(width: 8),
          ],
          _buildBreadcrumbs(context),
          const Spacer(),
          if (!isMobile || !_isSearchExpanded) ...[
            _buildActionButtons(context),
            const SizedBox(width: 8),
          ],
          _buildSearchBar(context),
          if (!isMobile) ...[
            const SizedBox(width: 8),
            _buildViewToggle(context),
          ],
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs(BuildContext context) {
    return Consumer<FileProvider>(
      builder: (context, fileProvider, child) {
        return Row(
          children: [
            Text(
              fileProvider.currentViewType.displayName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            // Future: Add dynamic breadcrumb navigation
          ],
        );
      },
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isMobile) ...[
          IconButton(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            onPressed: () => _showSortMenu(context),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter',
            onPressed: () => _showFilterMenu(context),
          ),
        ],
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
          onPressed: () => context.read<FileProvider>().refreshFiles(),
        ),
        const SizedBox(width: 4),
        const LanguageSelector(
          compact: true,
          showLabel: false,
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    if (isMobile && !_isSearchExpanded) {
      return IconButton(
        icon: const Icon(Icons.search),
        onPressed: () => setState(() => _isSearchExpanded = true),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: _isSearchExpanded && isMobile ? 200 : (isMobile ? 200 : 300),
      child: TextField(
        controller: _searchController,
        autofocus: isMobile && _isSearchExpanded,
        decoration: InputDecoration(
          hintText: 'Search in files',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: isMobile && _isSearchExpanded
              ? IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    setState(() => _isSearchExpanded = false);
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
              : _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          isDense: true,
        ),
        onChanged: _onSearchChanged,
        onSubmitted: _onSearchChanged,
      ),
    );
  }

  Widget _buildViewToggle(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              Icons.grid_view,
              size: 20,
              color: widget.viewMode == ViewMode.grid
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            tooltip: 'Grid view',
            onPressed: () => widget.onViewModeChanged(ViewMode.grid),
          ),
          IconButton(
            icon: Icon(
              Icons.view_list,
              size: 20,
              color: widget.viewMode == ViewMode.list
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            tooltip: 'List view',
            onPressed: () => widget.onViewModeChanged(ViewMode.list),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) {
    context.read<FileProvider>().searchFiles(query);
  }

  void _showSortMenu(BuildContext context) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        MediaQuery.of(context).size.width - 200,
        kToolbarHeight + 8,
        MediaQuery.of(context).size.width - 8,
        0,
      ),
      items: [
        PopupMenuItem(
          value: 'name',
          child: Row(
            children: [
              const Icon(Icons.sort_by_alpha, size: 18),
              const SizedBox(width: 8),
              const Text('Name'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'date',
          child: Row(
            children: [
              const Icon(Icons.schedule, size: 18),
              const SizedBox(width: 8),
              const Text('Date modified'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'size',
          child: Row(
            children: [
              const Icon(Icons.storage, size: 18),
              const SizedBox(width: 8),
              const Text('Size'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'type',
          child: Row(
            children: [
              const Icon(Icons.category, size: 18),
              const SizedBox(width: 8),
              const Text('Type'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value != null) {
        context.read<FileProvider>().sortFiles(value);
      }
    });
  }

  void _showFilterMenu(BuildContext context) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        MediaQuery.of(context).size.width - 200,
        kToolbarHeight + 8,
        MediaQuery.of(context).size.width - 8,
        0,
      ),
      items: [
        PopupMenuItem(
          value: 'all',
          child: Row(
            children: [
              const Icon(Icons.all_inclusive, size: 18),
              const SizedBox(width: 8),
              const Text('All files'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'images',
          child: Row(
            children: [
              const Icon(Icons.image, size: 18),
              const SizedBox(width: 8),
              const Text('Images'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'documents',
          child: Row(
            children: [
              const Icon(Icons.description, size: 18),
              const SizedBox(width: 8),
              const Text('Documents'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'videos',
          child: Row(
            children: [
              const Icon(Icons.video_library, size: 18),
              const SizedBox(width: 8),
              const Text('Videos'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value != null) {
        if (value == 'all') {
          context.read<FileProvider>().loadFiles();
        } else {
          context.read<FileProvider>().filterByType(value);
        }
      }
    });
  }
}