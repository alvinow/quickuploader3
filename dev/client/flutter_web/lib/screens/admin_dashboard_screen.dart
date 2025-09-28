import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../features/admin/providers/admin_provider.dart';
import '../features/admin/providers/admin_file_provider.dart';
import '../features/admin/providers/session_provider.dart';
import '../features/admin/widgets/admin_stats_cards.dart';
import '../features/admin/widgets/users_data_table.dart';
import '../features/admin/widgets/sessions_data_table.dart';
import '../features/admin/widgets/user_form_dialog.dart';
import '../features/admin/models/admin_user_model.dart';
import '../features/auth/providers/auth_provider.dart';
import '../shared/widgets/sidebar_navigation.dart';
import '../shared/enums/view_mode.dart';
import 'admin_files_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Listen for tab changes to update navigation UI
    _tabController.addListener(() {
      if (mounted) {
        setState(() {}); // Refresh navigation selection state
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminProvider = context.read<AdminProvider>();
      adminProvider.loadStats();
      adminProvider.loadUsers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!authProvider.isAuthenticated) {
          return _buildLoginScreen(context);
        }

        final isMobile = ResponsiveBreakpoints.of(context).isMobile;

        return Scaffold(
          key: _scaffoldKey,
          drawer: isMobile ? AdminSidebarNavigation(tabController: _tabController) : null,
          body: Row(
            children: [
              if (!isMobile) AdminSidebarNavigation(tabController: _tabController),
              Expanded(
                child: Column(
                  children: [
                    _buildAppBar(context, isMobile),
                    _buildTabBar(context),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildDashboardTab(context),
                          _buildUsersTab(context),
                          _buildSessionsTab(context),
                          _buildFilesTab(context),
                        ],
                      ),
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

  Widget _buildAppBar(BuildContext context, bool isMobile) {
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
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: 8),
          ],
          Icon(
            Icons.admin_panel_settings,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'Admin Dashboard',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const Spacer(),
          Consumer<AdminProvider>(
            builder: (context, adminProvider, child) {
              if (adminProvider.hasError) {
                return IconButton(
                  icon: Icon(
                    Icons.error,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  tooltip: 'Error occurred',
                  onPressed: () => _showErrorDialog(context, adminProvider.error!),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh All Data',
            onPressed: () => context.read<AdminProvider>().refresh(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(
            icon: Icon(Icons.dashboard),
            text: 'Overview',
          ),
          Tab(
            icon: Icon(Icons.people),
            text: 'Users',
          ),
          Tab(
            icon: Icon(Icons.security),
            text: 'Sessions',
          ),
          Tab(
            icon: Icon(Icons.file_copy),
            text: 'Files',
          ),
        ],
        indicatorColor: Theme.of(context).colorScheme.primary,
        labelColor: Theme.of(context).colorScheme.primary,
        unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _buildDashboardTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'System Overview',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 24),
          const AdminStatsCards(),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildRecentActivity(context),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildSystemHealth(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: UsersDataTable(
        onAddUser: () => _showUserDialog(context),
        onEditUser: (user) => _showUserDialog(context, user: user),
        onViewUser: (user) => _showUserDetailsDialog(context, user),
      ),
    );
  }

  Widget _buildSessionsTab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ChangeNotifierProvider(
        create: (context) => SessionProvider(),
        child: const SessionsDataTable(),
      ),
    );
  }

  Widget _buildFilesTab(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminFileProvider(),
      child: const AdminFilesScreen(),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Activity',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.timeline_outlined,
                      size: 48,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Activity tracking coming soon',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemHealth(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.health_and_safety,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'System Health',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildHealthMetric(context, 'Server Status', 'Online', Icons.check_circle, Colors.green),
            _buildHealthMetric(context, 'Database', 'Connected', Icons.storage, Colors.green),
            _buildHealthMetric(context, 'File Storage', 'Available', Icons.cloud, Colors.green),
            _buildHealthMetric(context, 'API Response', '<100ms', Icons.speed, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthMetric(BuildContext context, String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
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
              context.read<AdminProvider>().clearError();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showUserDialog(BuildContext context, {AdminUser? user}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => UserFormDialog(
        user: user,
        isEditMode: user != null,
      ),
    );

    // Refresh the users list if a user was created or updated
    if (result == true && mounted) {
      final adminProvider = context.read<AdminProvider>();
      adminProvider.loadUsers(page: adminProvider.currentPage, search: adminProvider.searchQuery);
    }
  }

  void _showUserDetailsDialog(BuildContext context, AdminUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('User Details: ${user.displayName}'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(context, 'Email', user.email),
              _buildDetailRow(context, 'Name', user.displayName),
              _buildDetailRow(context, 'Role', user.role.name),
              _buildDetailRow(context, 'Status', user.status.name),
              _buildDetailRow(context, 'Storage Used', user.storageUsedFormatted),
              _buildDetailRow(context, 'Storage Limit', user.storageLimitFormatted),
              _buildDetailRow(context, 'Created', _formatDate(user.createdAt)),
              _buildDetailRow(context, 'Updated', _formatDate(user.updatedAt)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _showUserSessions(context, user);
            },
            icon: const Icon(Icons.security, size: 16),
            label: const Text('View Sessions'),
          ),
        ],
      ),
    );
  }

  void _showUserSessions(BuildContext context, AdminUser user) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.security,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sessions for ${user.displayName}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ChangeNotifierProvider(
                  create: (context) => SessionProvider()..loadUserSessions(user.id),
                  child: Consumer<SessionProvider>(
                    builder: (context, sessionProvider, child) {
                      if (sessionProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (sessionProvider.userSessions.isEmpty) {
                        return const Center(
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
                                'No active sessions',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.tonalIcon(
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Revoke All Sessions'),
                                          content: Text(
                                            'Are you sure you want to revoke all sessions for ${user.displayName}?\n\n'
                                            'The user will be signed out from all devices immediately.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Revoke All'),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirmed == true) {
                                        final success = await sessionProvider.revokeAllUserSessions(user.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                success
                                                    ? 'All sessions revoked successfully'
                                                    : 'Failed to revoke sessions',
                                              ),
                                              backgroundColor: success
                                                  ? Colors.green
                                                  : Theme.of(context).colorScheme.error,
                                            ),
                                          );

                                          if (success) {
                                            Navigator.pop(context);
                                          }
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.block_flipped, size: 16),
                                    label: const Text('Revoke All Sessions'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...sessionProvider.userSessions.map(
                              (session) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                    child: Text(session.deviceTypeIcon),
                                  ),
                                  title: Text('${session.browser} on ${session.os}'),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('IP: ${session.ipAddress}'),
                                      Text('Last active: ${session.lastActivityFormatted}'),
                                      Text('Created: ${session.createdAtFormatted}'),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Revoke Session'),
                                          content: const Text(
                                            'Are you sure you want to revoke this session?\n\n'
                                            'The user will be signed out from this device immediately.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Revoke'),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirmed == true) {
                                        final success = await sessionProvider.revokeSession(session.id);
                                        if (context.mounted) {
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
                                      }
                                    },
                                    icon: const Icon(Icons.block),
                                    tooltip: 'Revoke Session',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildLoginScreen(BuildContext context) {
    final emailController = TextEditingController(text: 'admin@quickuploader.com');
    final passwordController = TextEditingController(text: 'admin123');

    return Scaffold(
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Admin Login',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: authProvider.isLoading
                              ? null
                              : () async {
                                  final success = await authProvider.login(
                                    emailController.text,
                                    passwordController.text,
                                  );
                                  if (success && mounted) {
                                    // Reload admin data after login
                                    final adminProvider = context.read<AdminProvider>();
                                    adminProvider.loadStats();
                                    adminProvider.loadUsers();
                                  }
                                },
                          child: authProvider.isLoading
                              ? const CircularProgressIndicator()
                              : const Text('Login'),
                        ),
                      );
                    },
                  ),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      if (authProvider.error != null) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            authProvider.error!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Admin Sidebar Navigation
class AdminSidebarNavigation extends StatelessWidget {
  final TabController tabController;

  const AdminSidebarNavigation({
    Key? key,
    required this.tabController,
  }) : super(key: key);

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
          const SizedBox(height: 16),
          Expanded(
            child: _buildNavigationItems(context),
          ),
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
              Icons.admin_panel_settings,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Admin Panel',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationItems(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      children: [
        _buildNavItem(
          context,
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
          label: 'Overview',
          isSelected: tabController.index == 0,
          onTap: () => tabController.animateTo(0),
        ),
        _buildNavItem(
          context,
          icon: Icons.people_outline,
          selectedIcon: Icons.people,
          label: 'User Management',
          isSelected: tabController.index == 1,
          onTap: () => tabController.animateTo(1),
        ),
        _buildNavItem(
          context,
          icon: Icons.security_outlined,
          selectedIcon: Icons.security,
          label: 'Session Management',
          isSelected: tabController.index == 2,
          onTap: () => tabController.animateTo(2),
        ),
        _buildNavItem(
          context,
          icon: Icons.file_copy_outlined,
          selectedIcon: Icons.file_copy,
          label: 'File Management',
          isSelected: tabController.index == 3,
          onTap: () => tabController.animateTo(3),
        ),
        const Divider(height: 32),
        _buildNavItem(
          context,
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings,
          label: 'Settings',
          isSelected: false,
          onTap: () {},
        ),
        _buildNavItem(
          context,
          icon: Icons.analytics_outlined,
          selectedIcon: Icons.analytics,
          label: 'Analytics',
          isSelected: false,
          onTap: () {},
        ),
        const Divider(height: 32),
        _buildNavItem(
          context,
          icon: Icons.arrow_back,
          selectedIcon: Icons.arrow_back,
          label: 'Back to App',
          isSelected: false,
          onTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
        ),
      ],
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required IconData selectedIcon,
    required String label,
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
              ],
            ),
          ),
        ),
      ),
    );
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
                backgroundColor: Theme.of(context).colorScheme.secondary,
                child: Text(
                  authProvider.user?.email.substring(0, 1).toUpperCase() ?? 'A',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondary,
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
                      'Administrator',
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
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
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
}