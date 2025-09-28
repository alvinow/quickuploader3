import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/i18n/localization_provider.dart';
import '../shared/widgets/language_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: (context, localization, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(localization.t('settings.title')),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Section
                _buildSection(
                  context,
                  localization.t('settings.profile'),
                  Icons.person_outlined,
                  [
                    ListTile(
                      leading: const Icon(Icons.account_circle_outlined),
                      title: Text(localization.t('settings.account')),
                      subtitle: const Text('user@example.com'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to profile settings
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.security_outlined),
                      title: Text(localization.t('settings.security')),
                      subtitle: Text(localization.t('auth.password')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to security settings
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Preferences Section
                _buildSection(
                  context,
                  'Preferences',
                  Icons.tune_outlined,
                  [
                    // Language Settings
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.language_outlined),
                                const SizedBox(width: 12),
                                Text(
                                  localization.t('settings.language'),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Text(
                                  '${localization.t('language.current')}: ',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  localization.getLanguageName(localization.currentLanguage),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                LanguageSelector(
                                  compact: true,
                                  showLabel: true,
                                  onLanguageChanged: (languageCode) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(localization.t('language.changed')),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: () {
                                LanguageBottomSheet.show(
                                  context,
                                  onLanguageChanged: (languageCode) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(localization.t('language.changed')),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                );
                              },
                              icon: const Icon(Icons.language),
                              label: Text(localization.t('language.select')),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    ListTile(
                      leading: const Icon(Icons.palette_outlined),
                      title: Text(localization.t('settings.theme')),
                      subtitle: const Text('Light Mode'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to theme settings
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: Text(localization.t('settings.notifications')),
                      subtitle: const Text('All notifications enabled'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to notification settings
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Storage Section
                _buildSection(
                  context,
                  localization.t('settings.storage'),
                  Icons.storage_outlined,
                  [
                    ListTile(
                      leading: const Icon(Icons.cloud_outlined),
                      title: Text(localization.t('dashboard.storageQuota')),
                      subtitle: const Text('2.5 GB used of 5 GB'),
                      trailing: const Text('50%'),
                      onTap: () {
                        // Navigate to storage settings
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.download_outlined),
                      title: const Text('Download Settings'),
                      subtitle: const Text('Download location, quality'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to download settings
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Privacy Section
                _buildSection(
                  context,
                  localization.t('settings.privacy'),
                  Icons.privacy_tip_outlined,
                  [
                    ListTile(
                      leading: const Icon(Icons.lock_outlined),
                      title: const Text('Data Privacy'),
                      subtitle: const Text('Manage your data and privacy'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to privacy settings
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.share_outlined),
                      title: const Text('Sharing Permissions'),
                      subtitle: const Text('Control file sharing access'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to sharing settings
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // About Section
                _buildSection(
                  context,
                  'About',
                  Icons.info_outlined,
                  [
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Help & Support'),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () {
                        // Open help documentation
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.bug_report_outlined),
                      title: const Text('Report Bug'),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () {
                        // Open bug report
                      },
                    ),
                    const ListTile(
                      leading: Icon(Icons.info_outlined),
                      title: Text('Version'),
                      subtitle: Text('QuickUploader v1.0.0'),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
          floatingActionButton: LanguageFab(
            onLanguageChanged: (languageCode) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localization.t('language.changed')),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }
}