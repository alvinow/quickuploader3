import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../providers/admin_provider.dart';
import '../models/admin_file_model.dart';
import '../../../shared/enums/view_mode.dart';

class FilesDataTable extends StatefulWidget {
  final Function(AdminFile)? onViewFile;
  final Function(AdminFile)? onEditFile;
  final ViewMode viewMode;
  final ValueChanged<ViewMode>? onViewModeChanged;

  const FilesDataTable({
    Key? key,
    this.onViewFile,
    this.onEditFile,
    this.viewMode = ViewMode.list,
    this.onViewModeChanged,
  }) : super(key: key);

  @override
  State<FilesDataTable> createState() => _FilesDataTableState();
}

class _FilesDataTableState extends State<FilesDataTable> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final adminProvider = context.read<AdminProvider>();
      if (!adminProvider.isLoadingMoreFiles && adminProvider.hasMoreFiles) {
        adminProvider.loadMoreFiles();
      }
    }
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
              _buildViewToggle(context),
              const Divider(height: 1),
              if (adminProvider.isLoadingFiles)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (adminProvider.files.isEmpty)
                _buildEmptyState(context)
              else
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: widget.viewMode == ViewMode.grid
                            ? _buildGridView(context, adminProvider)
                            : _buildDataTable(context, adminProvider),
                      ),
                      if (adminProvider.isLoadingMoreFiles)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  ),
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
            Icons.file_copy,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'File Management',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const Spacer(),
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

  Widget _buildSearchAndFilters(BuildContext context, AdminProvider adminProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search files by name, title, or metadata...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          adminProvider.clearFileSearch();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: (value) {
                setState(() {});
                adminProvider.autoSearchFiles(value);
              },
              onSubmitted: (value) => adminProvider.searchFiles(value),
            ),
          ),
          const SizedBox(width: 16),
          DropdownButton<String>(
            value: adminProvider.fileTypeFilter,
            hint: const Text('File Type'),
            items: const [
              DropdownMenuItem(value: 'all', child: Text('All Types')),
              DropdownMenuItem(value: 'image', child: Text('Images')),
              DropdownMenuItem(value: 'video', child: Text('Videos')),
              DropdownMenuItem(value: 'document', child: Text('Documents')),
              DropdownMenuItem(value: 'other', child: Text('Others')),
            ],
            onChanged: (value) => adminProvider.filterFilesByType(value ?? 'all'),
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
            Icons.file_copy_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No files found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Files uploaded by users will appear here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    if (isMobile || widget.onViewModeChanged == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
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
                  onPressed: () => widget.onViewModeChanged!(ViewMode.grid),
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
                  onPressed: () => widget.onViewModeChanged!(ViewMode.list),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(BuildContext context, AdminProvider adminProvider) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final crossAxisCount = isMobile ? 2 : (ResponsiveBreakpoints.of(context).isTablet ? 3 : 4);

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: adminProvider.files.length,
      itemBuilder: (context, index) {
        final file = adminProvider.files[index];
        return AdminFileGridCard(file: file, onAction: _handleGridCardAction);
      },
    );
  }

  void _handleGridCardAction(AdminFile file, String action) {
    switch (action) {
      case 'view':
        widget.onViewFile?.call(file);
        break;
      case 'download':
        _downloadFile(context, Provider.of<AdminProvider>(context, listen: false), file);
        break;
      case 'delete':
        _showDeleteConfirmation(context, Provider.of<AdminProvider>(context, listen: false), file);
        break;
    }
  }

  Widget _buildDataTable(BuildContext context, AdminProvider adminProvider) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    if (isMobile) {
      return _buildMobileList(context, adminProvider);
    }

    return SingleChildScrollView(
      controller: _scrollController,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
        columns: const [
          DataColumn(label: Text('File')),
          DataColumn(label: Text('Owner')),
          DataColumn(label: Text('Type')),
          DataColumn(label: Text('Size')),
          DataColumn(label: Text('Uploaded')),
          DataColumn(label: Text('Actions')),
        ],
        rows: adminProvider.files.map((file) {
          return DataRow(
            cells: [
              DataCell(
                _buildFileCell(context, file),
              ),
              DataCell(
                _buildOwnerCell(context, file),
              ),
              DataCell(
                _buildTypeChip(context, _getFileTypeFromMimeType(file.mimeType)),
              ),
              DataCell(
                Text(
                  file.fileSizeFormatted,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              DataCell(
                Text(
                  _formatDate(file.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              DataCell(
                _buildActionButtons(context, adminProvider, file),
              ),
            ],
          );
        }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, AdminProvider adminProvider) {
    return ListView.separated(
      controller: _scrollController,
      shrinkWrap: true,
      itemCount: adminProvider.files.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final file = adminProvider.files[index];
        return ListTile(
          leading: _buildFileIcon(_getFileTypeFromMimeType(file.mimeType)),
          title: Text(
            file.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${file.ownerEmail} • ${file.fileSizeFormatted}'),
              const SizedBox(height: 4),
              Row(
                children: [
                  _buildTypeChip(context, _getFileTypeFromMimeType(file.mimeType)),
                  const Spacer(),
                  Text(
                    _formatDate(file.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) => _handleMobileAction(context, adminProvider, file, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    Icon(Icons.visibility),
                    SizedBox(width: 8),
                    Text('View Details'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'download',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Download'),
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
    );
  }

  Widget _buildFileCell(BuildContext context, AdminFile file) {
    return Row(
      children: [
        _buildFileIcon(_getFileTypeFromMimeType(file.mimeType)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              file.fileName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              file.originalName,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOwnerCell(BuildContext context, AdminFile file) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          file.ownerEmail.split('@')[0],
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        Text(
          file.ownerEmail,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _buildFileIcon(String fileType) {
    IconData icon;
    Color color;

    switch (fileType.toLowerCase()) {
      case 'image':
        icon = Icons.image;
        color = Colors.blue;
        break;
      case 'video':
        icon = Icons.video_library;
        color = Colors.red;
        break;
      case 'document':
        icon = Icons.description;
        color = Colors.green;
        break;
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = Colors.red;
        break;
      default:
        icon = Icons.file_present;
        color = Colors.grey;
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 20,
        color: color,
      ),
    );
  }

  Widget _buildTypeChip(BuildContext context, String fileType) {
    return Chip(
      label: Text(
        fileType.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildActionButtons(BuildContext context, AdminProvider adminProvider, AdminFile file) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility),
          tooltip: 'View Details',
          onPressed: () => widget.onViewFile?.call(file),
        ),
        IconButton(
          icon: const Icon(Icons.download),
          tooltip: 'Download',
          onPressed: () => _downloadFile(context, adminProvider, file),
        ),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          tooltip: 'Delete File',
          onPressed: () => _showDeleteConfirmation(context, adminProvider, file),
        ),
      ],
    );
  }


  void _handleMobileAction(BuildContext context, AdminProvider adminProvider, AdminFile file, String action) {
    switch (action) {
      case 'view':
        widget.onViewFile?.call(file);
        break;
      case 'download':
        _downloadFile(context, adminProvider, file);
        break;
      case 'delete':
        _showDeleteConfirmation(context, adminProvider, file);
        break;
    }
  }

  void _downloadFile(BuildContext context, AdminProvider adminProvider, AdminFile file) async {
    final success = await adminProvider.downloadFile(file.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Download started'
                : 'Failed to download file',
          ),
          backgroundColor: success
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.errorContainer,
        ),
      );
    }
  }

  void _showDeleteConfirmation(BuildContext context, AdminProvider adminProvider, AdminFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text(
          'Are you sure you want to delete "${file.fileName}"?\n\n'
          'This will permanently delete the file. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await adminProvider.deleteFile(file.id);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'File deleted successfully'
                          : 'Failed to delete file',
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getFileTypeFromMimeType(String mimeType) {
    if (mimeType.startsWith('image/')) {
      return 'image';
    } else if (mimeType.startsWith('video/')) {
      return 'video';
    } else if (mimeType == 'application/pdf') {
      return 'pdf';
    } else if (mimeType.startsWith('text/') ||
               mimeType.contains('document') ||
               mimeType.contains('word') ||
               mimeType.contains('excel') ||
               mimeType.contains('powerpoint')) {
      return 'document';
    } else {
      return 'other';
    }
  }
}

class AdminFileGridCard extends StatefulWidget {
  final AdminFile file;
  final Function(AdminFile file, String action)? onAction;

  const AdminFileGridCard({
    Key? key,
    required this.file,
    this.onAction,
  }) : super(key: key);

  @override
  State<AdminFileGridCard> createState() => _AdminFileGridCardState();
}

class _AdminFileGridCardState extends State<AdminFileGridCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => widget.onAction?.call(widget.file, 'view'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? Theme.of(context).colorScheme.outline.withOpacity(0.5)
                  : Theme.of(context).colorScheme.outline.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: Theme.of(context).shadowColor.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // File icon/preview area
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _getFileColor().withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: _buildFileIcon(),
                      ),
                      if (_isHovered)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).shadowColor.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert,
                                size: 18,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'view',
                                  child: Row(
                                    children: [
                                      Icon(Icons.visibility, size: 16),
                                      SizedBox(width: 8),
                                      Text('View Details'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'download',
                                  child: Row(
                                    children: [
                                      Icon(Icons.download, size: 16),
                                      SizedBox(width: 8),
                                      Text('Download'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete,
                                        size: 16,
                                        color: Theme.of(context).colorScheme.error,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Delete',
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (action) => widget.onAction?.call(widget.file, action),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // File info area
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.file.originalName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.file.ownerEmail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Chip(
                            label: Text(
                              _getFileTypeFromMimeType().toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            backgroundColor: _getFileColor().withOpacity(0.1),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                          const Spacer(),
                          Text(
                            widget.file.fileSizeFormatted,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileIcon() {
    final fileType = _getFileTypeFromMimeType();
    IconData iconData;

    switch (fileType.toLowerCase()) {
      case 'image':
        iconData = Icons.image;
        break;
      case 'video':
        iconData = Icons.video_library;
        break;
      case 'document':
        iconData = Icons.description;
        break;
      case 'pdf':
        iconData = Icons.picture_as_pdf;
        break;
      default:
        iconData = Icons.file_present;
    }

    return Icon(
      iconData,
      size: 48,
      color: _getFileColor(),
    );
  }

  Color _getFileColor() {
    final fileType = _getFileTypeFromMimeType();
    switch (fileType.toLowerCase()) {
      case 'image':
        return Colors.blue;
      case 'video':
        return Colors.red;
      case 'document':
        return Colors.green;
      case 'pdf':
        return Colors.red.shade700;
      default:
        return Colors.grey;
    }
  }

  String _getFileTypeFromMimeType() {
    final mimeType = widget.file.mimeType;
    if (mimeType.startsWith('image/')) {
      return 'image';
    } else if (mimeType.startsWith('video/')) {
      return 'video';
    } else if (mimeType == 'application/pdf') {
      return 'pdf';
    } else if (mimeType.startsWith('text/') ||
               mimeType.contains('document') ||
               mimeType.contains('word') ||
               mimeType.contains('excel') ||
               mimeType.contains('powerpoint')) {
      return 'document';
    } else {
      return 'other';
    }
  }
}