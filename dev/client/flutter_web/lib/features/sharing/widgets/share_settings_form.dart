import 'package:flutter/material.dart';
import '../models/sharing_model.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

class ShareSettingsForm extends StatefulWidget {
  final Function(ShareSettings) onCreateLink;
  final bool isLoading;
  final ShareSettings? initialSettings;

  const ShareSettingsForm({
    Key? key,
    required this.onCreateLink,
    this.isLoading = false,
    this.initialSettings,
  }) : super(key: key);

  @override
  State<ShareSettingsForm> createState() => _ShareSettingsFormState();
}

class _ShareSettingsFormState extends State<ShareSettingsForm> {
  late SharePermission _selectedPermission;
  DateTime? _expirationDate;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _maxAccessController = TextEditingController();
  bool _requirePassword = false;
  bool _hasExpiration = false;
  bool _hasMaxAccess = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    final settings = widget.initialSettings;
    if (settings != null) {
      _selectedPermission = settings.permission;
      _expirationDate = settings.expiresAt;
      _hasExpiration = settings.expiresAt != null;
      _passwordController.text = settings.password ?? '';
      _requirePassword = settings.requirePassword;
      _maxAccessController.text = settings.maxAccessCount?.toString() ?? '';
      _hasMaxAccess = settings.maxAccessCount != null;
    } else {
      _selectedPermission = SharePermission.download;
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _maxAccessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPermissionSection(),
          const SizedBox(height: 24),
          _buildExpirationSection(),
          const SizedBox(height: 24),
          _buildPasswordSection(),
          const SizedBox(height: 24),
          _buildAccessLimitSection(),
          const SizedBox(height: 32),
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildPermissionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Permission Level',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose what recipients can do with this file',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 16),
        ...SharePermission.values.map((permission) => _buildPermissionOption(permission)),
      ],
    );
  }

  Widget _buildPermissionOption(SharePermission permission) {
    final isSelected = _selectedPermission == permission;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedPermission = permission),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
                : null,
          ),
          child: Row(
            children: [
              Radio<SharePermission>(
                value: permission,
                groupValue: _selectedPermission,
                onChanged: (value) => setState(() => _selectedPermission = value!),
                activeColor: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Icon(
                permission.icon,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      permission.displayName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      permission.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpirationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Expiration',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            Switch(
              value: _hasExpiration,
              onChanged: (value) {
                setState(() {
                  _hasExpiration = value;
                  if (!value) {
                    _expirationDate = null;
                  }
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _hasExpiration
              ? 'Set when this share link should expire'
              : 'Link will never expire',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        if (_hasExpiration) ...[
          const SizedBox(height: 16),
          _buildExpirationOptions(),
        ],
      ],
    );
  }

  Widget _buildExpirationOptions() {
    final presetOptions = [
      ('1 hour', DateTime.now().add(const Duration(hours: 1))),
      ('1 day', DateTime.now().add(const Duration(days: 1))),
      ('1 week', DateTime.now().add(const Duration(days: 7))),
      ('1 month', DateTime.now().add(const Duration(days: 30))),
    ];

    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: presetOptions.map((option) {
            final isSelected = _expirationDate != null &&
                _expirationDate!.difference(option.$2).abs() < const Duration(minutes: 1);
            
            return FilterChip(
              label: Text(option.$1),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _expirationDate = selected ? option.$2 : null;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selectCustomDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(_expirationDate != null 
                    ? 'Expires: ${_formatDateTime(_expirationDate!)}'
                    : 'Select custom date'),
              ),
            ),
            if (_expirationDate != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => setState(() => _expirationDate = null),
                icon: const Icon(Icons.clear),
                tooltip: 'Clear date',
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Password Protection',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            Switch(
              value: _requirePassword,
              onChanged: (value) {
                setState(() {
                  _requirePassword = value;
                  if (!value) {
                    _passwordController.clear();
                  }
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _requirePassword
              ? 'Recipients will need to enter this password to access the file'
              : 'No password required',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        if (_requirePassword) ...[
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Password',
            controller: _passwordController,
            obscureText: true,
            hint: 'Enter a secure password',
            prefixIcon: Icons.lock,
          ),
        ],
      ],
    );
  }

  Widget _buildAccessLimitSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Access Limit',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            Switch(
              value: _hasMaxAccess,
              onChanged: (value) {
                setState(() {
                  _hasMaxAccess = value;
                  if (!value) {
                    _maxAccessController.clear();
                  }
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _hasMaxAccess
              ? 'Limit how many times this link can be accessed'
              : 'Unlimited access count',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        if (_hasMaxAccess) ...[
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Maximum Access Count',
            controller: _maxAccessController,
            keyboardType: TextInputType.number,
            hint: 'e.g., 10',
            prefixIcon: Icons.visibility,
          ),
        ],
      ],
    );
  }

  Widget _buildCreateButton() {
    return SizedBox(
      width: double.infinity,
      child: CustomButton(
        text: widget.initialSettings != null ? 'Update Link' : 'Create Share Link',
        onPressed: _isFormValid() ? _handleSubmit : null,
        isLoading: widget.isLoading,
        icon: widget.initialSettings != null ? Icons.update : Icons.add_link,
      ),
    );
  }

  bool _isFormValid() {
    if (_requirePassword && _passwordController.text.trim().isEmpty) {
      return false;
    }
    
    if (_hasMaxAccess) {
      final maxAccess = int.tryParse(_maxAccessController.text.trim());
      if (maxAccess == null || maxAccess <= 0) {
        return false;
      }
    }
    
    return true;
  }

  void _handleSubmit() {
    if (!_isFormValid()) return;

    final settings = ShareSettings(
      permission: _selectedPermission,
      expiresAt: _expirationDate,
      password: _requirePassword ? _passwordController.text.trim() : null,
      maxAccessCount: _hasMaxAccess 
          ? int.tryParse(_maxAccessController.text.trim())
          : null,
      requirePassword: _requirePassword,
    );

    widget.onCreateLink(settings);
  }

  Future<void> _selectCustomDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expirationDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(
          _expirationDate ?? DateTime.now().add(const Duration(hours: 1)),
        ),
      );

      if (time != null && mounted) {
        setState(() {
          _expirationDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'}';
    } else {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'}';
    }
  }
}