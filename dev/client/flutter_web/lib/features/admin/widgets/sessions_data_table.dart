import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../providers/session_provider.dart';
import '../models/session_model.dart';

class SessionsDataTable extends StatefulWidget {
  const SessionsDataTable({Key? key}) : super(key: key);

  @override
  State<SessionsDataTable> createState() => _SessionsDataTableState();
}

class _SessionsDataTableState extends State<SessionsDataTable> {
  String _selectedFilter = 'all';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionProvider>().loadAllSessions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SessionInfo> _filterSessions(List<SessionInfo> sessions) {
    var filtered = sessions;

    // Apply device filter
    if (_selectedFilter != 'all') {
      filtered = filtered.where((session) =>
        session.device?.toLowerCase() == _selectedFilter.toLowerCase()).toList();
    }

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((session) =>
        (session.userEmail?.toLowerCase().contains(query) ?? false) ||
        session.ipAddress.toLowerCase().contains(query) ||
        (session.browser?.toLowerCase().contains(query) ?? false) ||
        (session.os?.toLowerCase().contains(query) ?? false)
      ).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionProvider>(
      builder: (context, sessionProvider, child) {
        final filteredSessions = _filterSessions(sessionProvider.sessions);

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, sessionProvider),
              _buildFilters(context, sessionProvider),
              const Divider(height: 1),
              if (sessionProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (filteredSessions.isEmpty)
                _buildEmptyState(context)
              else
                Expanded(
                  child: _buildSessionsTable(context, filteredSessions, sessionProvider),
                ),
              _buildFooter(context, sessionProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, SessionProvider sessionProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.security,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'Active Sessions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${sessionProvider.totalSessions}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          const Spacer(),
          if (sessionProvider.hasError)
            IconButton(
              icon: Icon(
                Icons.error,
                color: Theme.of(context).colorScheme.error,
              ),
              tooltip: sessionProvider.error,
              onPressed: () => _showErrorDialog(context, sessionProvider.error!),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Sessions',
            onPressed: sessionProvider.isLoading
                ? null
                : () => sessionProvider.refresh(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, SessionProvider sessionProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ResponsiveRowColumn(
        layout: ResponsiveBreakpoints.of(context).isMobile
            ? ResponsiveRowColumnType.COLUMN
            : ResponsiveRowColumnType.ROW,
        columnCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResponsiveRowColumnItem(
            rowFlex: 1,
            child: SizedBox(
              width: ResponsiveBreakpoints.of(context).isMobile ? null : 300,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by email, IP, browser...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  isDense: true,
                ),
                onChanged: (value) => setState(() {}),
              ),
            ),
          ),
          ResponsiveRowColumnItem(
            child: SizedBox(
              width: ResponsiveBreakpoints.of(context).isMobile ? null : 16,
              height: ResponsiveBreakpoints.of(context).isMobile ? 8 : null,
            ),
          ),
          ResponsiveRowColumnItem(
            child: SizedBox(
              width: ResponsiveBreakpoints.of(context).isMobile ? null : 150,
              child: DropdownButtonFormField<String>(
                value: _selectedFilter,
                decoration: InputDecoration(
                  labelText: 'Device Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Devices')),
                  DropdownMenuItem(value: 'desktop', child: Text('💻 Desktop')),
                  DropdownMenuItem(value: 'mobile', child: Text('📱 Mobile')),
                  DropdownMenuItem(value: 'tablet', child: Text('📊 Tablet')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedFilter = value;
                    });
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.security_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No active sessions found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Sessions will appear here when users log in',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsTable(BuildContext context, List<SessionInfo> sessions, SessionProvider sessionProvider) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    if (isMobile) {
      return ListView.separated(
        itemCount: sessions.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) => _buildSessionCard(context, sessions[index], sessionProvider),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width - 32,
        ),
        child: DataTable(
          columnSpacing: 16,
          columns: const [
            DataColumn(label: Text('User')),
            DataColumn(label: Text('Device')),
            DataColumn(label: Text('Location')),
            DataColumn(label: Text('Browser')),
            DataColumn(label: Text('Last Activity')),
            DataColumn(label: Text('Created')),
            DataColumn(label: Text('Actions')),
          ],
          rows: sessions.map((session) => _buildDataRow(context, session, sessionProvider)).toList(),
        ),
      ),
    );
  }

  DataRow _buildDataRow(BuildContext context, SessionInfo session, SessionProvider sessionProvider) {
    return DataRow(
      cells: [
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                session.displayName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              Text(
                session.ipAddress,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(session.deviceTypeIcon),
              const SizedBox(width: 4),
              Text('${session.device} (${session.os})'),
            ],
          ),
        ),
        DataCell(Text(session.location ?? 'Unknown')),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(session.browserIcon),
              const SizedBox(width: 4),
              Text(session.browser ?? 'Unknown'),
            ],
          ),
        ),
        DataCell(Text(session.lastActivityFormatted)),
        DataCell(Text(session.createdAtFormatted)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.info_outline, size: 18),
                tooltip: 'View Details',
                onPressed: () => _showSessionDetails(context, session),
              ),
              IconButton(
                icon: const Icon(Icons.block, size: 18),
                tooltip: 'Revoke Session',
                onPressed: () => _confirmRevokeSession(context, session, sessionProvider),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(BuildContext context, SessionInfo session, SessionProvider sessionProvider) {
    return ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Text(session.deviceTypeIcon),
      ),
      title: Text(session.displayName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${session.ipAddress} • ${session.browser}'),
          Text(
            'Last active: ${session.lastActivityFormatted}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      trailing: PopupMenuButton<String>(
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'details',
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18),
                SizedBox(width: 8),
                Text('View Details'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'revoke',
            child: Row(
              children: [
                Icon(Icons.block, size: 18),
                SizedBox(width: 8),
                Text('Revoke Session'),
              ],
            ),
          ),
        ],
        onSelected: (value) {
          switch (value) {
            case 'details':
              _showSessionDetails(context, session);
              break;
            case 'revoke':
              _confirmRevokeSession(context, session, sessionProvider);
              break;
          }
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context, SessionProvider sessionProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Total: ${sessionProvider.totalSessions} active sessions',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: sessionProvider.isLoading
                ? null
                : () => _showSessionStatistics(context, sessionProvider),
            icon: const Icon(Icons.analytics, size: 16),
            label: const Text('Statistics'),
          ),
        ],
      ),
    );
  }

  void _showSessionDetails(BuildContext context, SessionInfo session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Session Details'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(context, 'User', session.displayName),
              _buildDetailRow(context, 'IP Address', session.ipAddress),
              _buildDetailRow(context, 'User Agent', session.userAgent),
              _buildDetailRow(context, 'Browser', '${session.browserIcon} ${session.browser}'),
              _buildDetailRow(context, 'OS', session.os ?? 'Unknown'),
              _buildDetailRow(context, 'Device', '${session.deviceTypeIcon} ${session.device}'),
              _buildDetailRow(context, 'Location', session.location ?? 'Unknown'),
              _buildDetailRow(context, 'Remembered', session.isRemembered ? 'Yes' : 'No'),
              _buildDetailRow(context, 'Last Activity', session.lastActivityFormatted),
              _buildDetailRow(context, 'Created', session.createdAtFormatted),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmRevokeSession(context, session, context.read<SessionProvider>());
            },
            child: const Text('Revoke Session'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRevokeSession(BuildContext context, SessionInfo session, SessionProvider sessionProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revoke Session'),
        content: Text(
          'Are you sure you want to revoke this session for ${session.displayName}?\n\n'
          'The user will be signed out from this device immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await sessionProvider.revokeSession(session.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Session revoked successfully'
                          : 'Failed to revoke session',
                    ),
                    backgroundColor: success
                        ? Colors.green
                        : Theme.of(context).colorScheme.error,
                  ),
                );
              }
            },
            child: const Text('Revoke'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<SessionProvider>().clearError();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSessionStatistics(BuildContext context, SessionProvider sessionProvider) {
    final deviceCounts = sessionProvider.getSessionCountByDevice();
    final browserCounts = sessionProvider.getSessionCountByBrowser();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session Statistics'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Device Distribution',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              ...deviceCounts.entries.map((entry) =>
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(entry.key),
                      const Spacer(),
                      Text('${entry.value}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Browser Distribution',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              ...browserCounts.entries.map((entry) =>
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(entry.key),
                      const Spacer(),
                      Text('${entry.value}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}