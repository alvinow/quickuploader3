import 'package:flutter/material.dart';
import '../../core/i18n/localization_provider.dart';
import '../../core/i18n/localization_service.dart';

class LanguageSelector extends StatelessWidget {
  final bool showLabel;
  final bool compact;
  final Function(String)? onLanguageChanged;

  const LanguageSelector({
    Key? key,
    this.showLabel = true,
    this.compact = false,
    this.onLanguageChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LocalizationConsumer(
      builder: (context, localization, child) {
        if (localization.isLoading) {
          return compact
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const ListTile(
                  leading: CircularProgressIndicator(),
                  title: Text('Loading languages...'),
                );
        }

        if (localization.availableLanguages.isEmpty) {
          return compact
              ? const Icon(Icons.language_outlined)
              : ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: Text(localization.t('language.select')),
                  subtitle: const Text('No languages available'),
                );
        }

        return compact ? _buildCompactSelector(context, localization) : _buildFullSelector(context, localization);
      },
    );
  }

  Widget _buildCompactSelector(BuildContext context, LocalizationProvider localization) {
    return PopupMenuButton<String>(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.language, size: 20),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              _getCurrentLanguageCode(localization.currentLanguage),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      tooltip: localization.t('language.select'),
      onSelected: (String languageCode) async {
        await _changeLanguage(context, localization, languageCode);
      },
      itemBuilder: (BuildContext context) {
        return localization.availableLanguages.map((language) {
          final isSelected = language.code == localization.currentLanguage;
          return PopupMenuItem<String>(
            value: language.code,
            child: Row(
              children: [
                _buildLanguageFlag(language.code),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    language.name,
                    style: isSelected
                        ? TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  Widget _buildFullSelector(BuildContext context, LocalizationProvider localization) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              localization.t('language.current'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
        ...localization.availableLanguages.map((language) {
          final isSelected = language.code == localization.currentLanguage;
          return ListTile(
            leading: _buildLanguageFlag(language.code),
            title: Text(
              language.name,
              style: isSelected
                  ? TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
            ),
            subtitle: language.completionPercentage != null
                ? Row(
                    children: [
                      Text('v${language.version}'),
                      const SizedBox(width: 8),
                      Text('${language.completionPercentage}%'),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 50,
                        height: 4,
                        child: LinearProgressIndicator(
                          value: (language.completionPercentage ?? 100) / 100,
                          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                        ),
                      ),
                    ],
                  )
                : Text('v${language.version}'),
            trailing: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            selected: isSelected,
            onTap: () async {
              if (!isSelected) {
                await _changeLanguage(context, localization, language.code);
              }
            },
          );
        }).toList(),
      ],
    );
  }

  Widget _buildLanguageFlag(String languageCode) {
    // Get flag emoji based on language code
    final flags = _getLanguageFlags();
    return Text(
      flags[languageCode] ?? '🌐',
      style: const TextStyle(fontSize: 20),
    );
  }

  Map<String, String> _getLanguageFlags() {
    return {
      'en': '🇺🇸', // English (US)
      'es': '🇪🇸', // Spanish
      'fr': '🇫🇷', // French
      'de': '🇩🇪', // German
      'it': '🇮🇹', // Italian
      'pt': '🇵🇹', // Portuguese
      'ru': '🇷🇺', // Russian
      'ja': '🇯🇵', // Japanese
      'ko': '🇰🇷', // Korean
      'zh-CN': '🇨🇳', // Chinese Simplified
      'zh-TW': '🇹🇼', // Chinese Traditional
      'ar': '🇸🇦', // Arabic
      'hi': '🇮🇳', // Hindi
      'th': '🇹🇭', // Thai
      'vi': '🇻🇳', // Vietnamese
      'nl': '🇳🇱', // Dutch
      'sv': '🇸🇪', // Swedish
      'no': '🇳🇴', // Norwegian
      'da': '🇩🇰', // Danish
      'fi': '🇫🇮', // Finnish
      'pl': '🇵🇱', // Polish
      'cs': '🇨🇿', // Czech
      'hu': '🇭🇺', // Hungarian
      'ro': '🇷🇴', // Romanian
      'bg': '🇧🇬', // Bulgarian
      'hr': '🇭🇷', // Croatian
      'sk': '🇸🇰', // Slovak
      'sl': '🇸🇮', // Slovenian
      'et': '🇪🇪', // Estonian
      'lv': '🇱🇻', // Latvian
      'lt': '🇱🇹', // Lithuanian
      'id': '🇮🇩', // Indonesian
    };
  }

  String _getCurrentLanguageCode(String languageCode) {
    return languageCode.split('-').first.toUpperCase();
  }

  Future<void> _changeLanguage(
    BuildContext context,
    LocalizationProvider localization,
    String languageCode,
  ) async {
    try {
      final success = await localization.changeLanguage(languageCode);

      if (success) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localization.t('language.changed')),
              backgroundColor: Theme.of(context).colorScheme.primary,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        onLanguageChanged?.call(languageCode);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localization.t('language.changeError')),
              backgroundColor: Theme.of(context).colorScheme.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${localization.t('language.changeError')}: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }
}

/// Floating action button for language selection
class LanguageFab extends StatelessWidget {
  final Function(String)? onLanguageChanged;

  const LanguageFab({
    Key? key,
    this.onLanguageChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LocalizationConsumer(
      builder: (context, localization, child) {
        return FloatingActionButton.small(
          onPressed: () => _showLanguageDialog(context, localization),
          tooltip: localization.t('language.select'),
          child: const Icon(Icons.language),
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context, LocalizationProvider localization) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localization.t('language.select')),
        contentPadding: EdgeInsets.zero,
        content: SizedBox(
          width: double.maxFinite,
          child: LanguageSelector(
            showLabel: false,
            onLanguageChanged: (languageCode) {
              Navigator.of(context).pop();
              onLanguageChanged?.call(languageCode);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(localization.t('common.close')),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for language selection
class LanguageBottomSheet extends StatelessWidget {
  final Function(String)? onLanguageChanged;

  const LanguageBottomSheet({
    Key? key,
    this.onLanguageChanged,
  }) : super(key: key);

  static void show(
    BuildContext context, {
    Function(String)? onLanguageChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => LanguageBottomSheet(
        onLanguageChanged: onLanguageChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LocalizationConsumer(
      builder: (context, localization, child) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.language,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        localization.t('language.select'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Language list
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      LanguageSelector(
                        showLabel: false,
                        onLanguageChanged: (languageCode) {
                          Navigator.of(context).pop();
                          onLanguageChanged?.call(languageCode);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}