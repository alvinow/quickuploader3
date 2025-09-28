import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/admin_user_model.dart';
import '../providers/admin_provider.dart';
import '../../shared/widgets/custom_dialog.dart';

class UserFormDialog extends StatefulWidget {
  final AdminUser? user;
  final bool isEditMode;

  const UserFormDialog({
    Key? key,
    this.user,
    this.isEditMode = false,
  }) : super(key: key);

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _storageLimitController = TextEditingController();

  UserRole _selectedRole = UserRole.user;
  UserStatus _selectedStatus = UserStatus.active;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _changePassword = false; // For edit mode - whether to change password

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.user != null) {
      _populateForm();
    } else {
      _storageLimitController.text = '1024'; // Default 1GB in MB
    }
  }

  void _populateForm() {
    final user = widget.user!;
    _emailController.text = user.email;
    _firstNameController.text = user.firstName ?? '';
    _lastNameController.text = user.lastName ?? '';
    _selectedRole = user.role;
    _selectedStatus = user.status;
    _storageLimitController.text = (user.storageLimit / (1024 * 1024)).toString(); // Convert to MB
  }

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _storageLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: widget.isEditMode ? 'Edit User' : 'Create User',
      width: 500,
      content: _buildForm(),
      actions: [
        CustomDialogAction(
          text: 'Cancel',
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
        ),
        CustomDialogAction(
          text: widget.isEditMode ? 'Update' : 'Create',
          isPrimary: true,
          onPressed: _isLoading ? null : _handleSubmit,
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoading)
            const LinearProgressIndicator(),
          const SizedBox(height: 16),

          // Email Field
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email *',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            enabled: !_isLoading,
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),

          // Name Fields Row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'First Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  enabled: !_isLoading,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) return null;
                    if (value!.trim().length < 2) {
                      return 'First name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Last Name',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  enabled: !_isLoading,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) return null;
                    if (value!.trim().length < 2) {
                      return 'Last name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Password Fields Section
          if (!widget.isEditMode) ...[
            // Create mode: Password is required
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password *',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                border: const OutlineInputBorder(),
              ),
              obscureText: _obscurePassword,
              enabled: !_isLoading,
              validator: _validatePassword,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmPasswordController,
              decoration: InputDecoration(
                labelText: 'Confirm Password *',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
                border: const OutlineInputBorder(),
              ),
              obscureText: _obscureConfirmPassword,
              enabled: !_isLoading,
              validator: _validateConfirmPassword,
            ),
            const SizedBox(height: 16),
          ] else ...[
            // Edit mode: Optional password change
            CheckboxListTile(
              title: const Text('Change Password'),
              subtitle: const Text('Check this box to set a new password for the user'),
              value: _changePassword,
              onChanged: _isLoading ? null : (value) {
                setState(() {
                  _changePassword = value ?? false;
                  if (!_changePassword) {
                    // Clear password fields when unchecked
                    _passwordController.clear();
                    _confirmPasswordController.clear();
                  }
                });
              },
            ),
            if (_changePassword) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'New Password *',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  border: const OutlineInputBorder(),
                ),
                obscureText: _obscurePassword,
                enabled: !_isLoading,
                validator: _validatePassword,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password *',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                  border: const OutlineInputBorder(),
                ),
                obscureText: _obscureConfirmPassword,
                enabled: !_isLoading,
                validator: _validateConfirmPassword,
              ),
              const SizedBox(height: 16),
            ],
          ],

          // Role and Status Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<UserRole>(
                  value: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Role',
                    prefixIcon: Icon(Icons.admin_panel_settings),
                    border: OutlineInputBorder(),
                  ),
                  items: UserRole.values.map((role) {
                    return DropdownMenuItem(
                      value: role,
                      child: Text(role.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: _isLoading ? null : (value) {
                    if (value != null) {
                      setState(() => _selectedRole = value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<UserStatus>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(Icons.toggle_on),
                    border: OutlineInputBorder(),
                  ),
                  items: UserStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.name.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: _isLoading ? null : (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Storage Limit Field
          TextFormField(
            controller: _storageLimitController,
            decoration: const InputDecoration(
              labelText: 'Storage Limit (MB)',
              prefixIcon: Icon(Icons.storage),
              border: OutlineInputBorder(),
              helperText: 'Enter storage limit in megabytes (e.g., 1024 for 1GB)',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            enabled: !_isLoading,
            validator: _validateStorageLimit,
          ),
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value?.trim().isEmpty ?? true) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (!widget.isEditMode || (widget.isEditMode && _changePassword)) {
      if (value?.trim().isEmpty ?? true) {
        return 'Password is required';
      }
      if (value!.length < 6) {
        return 'Password must be at least 6 characters';
      }
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (!widget.isEditMode || (widget.isEditMode && _changePassword)) {
      if (value?.trim().isEmpty ?? true) {
        return 'Please confirm your password';
      }
      if (value != _passwordController.text) {
        return 'Passwords do not match';
      }
    }
    return null;
  }

  String? _validateStorageLimit(String? value) {
    if (value?.trim().isEmpty ?? true) {
      return 'Storage limit is required';
    }
    final limit = int.tryParse(value!.trim());
    if (limit == null || limit <= 0) {
      return 'Please enter a valid storage limit';
    }
    if (limit > 10240) { // Max 10GB
      return 'Storage limit cannot exceed 10GB (10240 MB)';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final adminProvider = context.read<AdminProvider>();
      bool success = false;

      final storageLimitMB = int.parse(_storageLimitController.text.trim());
      final storageLimitBytes = storageLimitMB * 1024 * 1024; // Convert MB to bytes

      if (widget.isEditMode && widget.user != null) {
        // Update existing user
        final updateDto = UpdateUserDto(
          email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
          firstName: _firstNameController.text.trim().isNotEmpty ? _firstNameController.text.trim() : null,
          lastName: _lastNameController.text.trim().isNotEmpty ? _lastNameController.text.trim() : null,
          password: _changePassword ? _passwordController.text.trim() : null, // Only include password if changing
          role: _selectedRole,
          status: _selectedStatus,
          storageLimit: storageLimitBytes,
        );

        success = await adminProvider.updateUser(widget.user!.id, updateDto);
      } else {
        // Create new user
        final createDto = CreateUserDto(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          firstName: _firstNameController.text.trim().isNotEmpty ? _firstNameController.text.trim() : null,
          lastName: _lastNameController.text.trim().isNotEmpty ? _lastNameController.text.trim() : null,
          role: _selectedRole,
          status: _selectedStatus,
          storageLimit: storageLimitBytes,
        );

        success = await adminProvider.createUser(createDto);
      }

      if (success && mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditMode
                ? 'User updated successfully'
                : 'User created successfully',
            ),
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(adminProvider.error ?? 'An error occurred'),
            backgroundColor: Theme.of(context).colorScheme.errorContainer,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.errorContainer,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}