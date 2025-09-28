import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';

class AdminStatsCards extends StatelessWidget {
  const AdminStatsCards({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, child) {
        if (adminProvider.isLoadingStats) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (adminProvider.stats == null) {
          return const Center(
            child: Text('Failed to load statistics'),
          );
        }

        final stats = adminProvider.stats!;

        return LayoutBuilder(
          builder: (context, constraints) {
            // Determine grid columns based on available width
            int columns = 2;
            if (constraints.maxWidth >= 1200) {
              columns = 4;
            } else if (constraints.maxWidth >= 800) {
              columns = 3;
            }

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.5,
              children: [
                _StatsCard(
                  title: 'Total Users',
                  value: stats.users.total.toString(),
                  icon: Icons.people,
                  color: Theme.of(context).colorScheme.primary,
                  subtitle: '${stats.users.active} active',
                ),
                _StatsCard(
                  title: 'Admin Users',
                  value: stats.users.admins.toString(),
                  icon: Icons.admin_panel_settings,
                  color: Theme.of(context).colorScheme.secondary,
                  subtitle: 'Administrators',
                ),
                _StatsCard(
                  title: 'Total Files',
                  value: stats.files.total.toString(),
                  icon: Icons.file_copy,
                  color: Theme.of(context).colorScheme.tertiary,
                  subtitle: 'Uploaded files',
                ),
                _StatsCard(
                  title: 'Storage Used',
                  value: _formatBytes(stats.files.totalStorageUsed),
                  icon: Icons.storage,
                  color: Theme.of(context).colorScheme.error,
                  subtitle: 'Total usage',
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatBytes(int bytes) {
    if (bytes == 0) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(size < 10 ? 2 : 1)} ${units[unitIndex]}';
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _StatsCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const Spacer(),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}