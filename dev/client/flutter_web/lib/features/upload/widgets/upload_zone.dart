import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../shared/widgets/custom_button.dart';
import '../providers/upload_provider.dart';
import '../../../core/config/app_config.dart';

class UploadZone extends StatefulWidget {
  const UploadZone({Key? key}) : super(key: key);

  @override
  State<UploadZone> createState() => _UploadZoneState();
}

class _UploadZoneState extends State<UploadZone> {
  bool _isDragOver = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final uploadZoneHeight = isMobile ? 160.0 : AppConfig.instance.uploadZoneHeight;
    
    return Consumer<UploadProvider>(
      builder: (context, uploadProvider, child) {
        return Container(
          width: double.infinity,
          height: uploadZoneHeight,
          decoration: BoxDecoration(
            border: Border.all(
              color: _isDragOver
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
              width: _isDragOver ? 2 : 1,
              style: BorderStyle.solid,
            ),
            borderRadius: BorderRadius.circular(12),
            color: _isDragOver
                ? Theme.of(context).colorScheme.primary.withOpacity(0.05)
                : Theme.of(context).colorScheme.surface,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: uploadProvider.isUploading ? null : _pickFiles,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 12 : 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: isMobile ? 32 : 48,
                      color: uploadProvider.isUploading
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: isMobile ? 8 : 16),
                    Text(
                      uploadProvider.isUploading
                          ? 'Uploading files...'
                          : isMobile 
                              ? 'Tap to select files'
                              : 'Drop files here or click to browse',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: uploadProvider.isUploading
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                            fontSize: isMobile ? 16 : null,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isMobile ? 4 : 8),
                    Text(
                      _getSupportedFormatsText(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: isMobile ? 11 : null,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isMobile ? 8 : 16),
                    if (!uploadProvider.isUploading)
                      CustomButton(
                        text: 'Select Files',
                        onPressed: _pickFiles,
                        icon: Icons.folder_open,
                        isOutlined: true,
                        isCompact: isMobile,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _pickFiles() {
    context.read<UploadProvider>().pickAndUploadFiles();
  }

  String _getSupportedFormatsText() {
    final extensions = AppConfig.instance.getAllowedExtensionsForDisplay();
    final maxSize = AppConfig.instance.getMaxFileSizeFormatted();
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    if (isMobile) {
      return 'Max $maxSize • ${extensions.take(3).join(', ')}${extensions.length > 3 ? ' +${extensions.length - 3}' : ''}';
    } else {
      return 'Supported: ${extensions.join(', ')} (Max $maxSize)';
    }
  }
}