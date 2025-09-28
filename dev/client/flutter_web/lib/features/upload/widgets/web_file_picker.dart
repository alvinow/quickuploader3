import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/upload_provider.dart';
import 'package:file_picker/file_picker.dart';

class WebFilePicker extends StatelessWidget {
  final Widget child;
  
  const WebFilePicker({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pickFilesWeb(context),
      child: child,
    );
  }

  void _pickFilesWeb(BuildContext context) async {
    try {
      // Starting web file picker
      
      // Method 1: Try Flutter file_picker first
      try {
        final result = await FilePicker.platform.pickFiles(
          allowMultiple: true,
          withData: true,
          type: FileType.any,
        );
        
        if (result != null && result.files.isNotEmpty) {
          // File picker success
          context.read<UploadProvider>().uploadFiles(result.files);
          return;
        }
      } catch (e) {
        // Flutter file_picker fallback
      }

      // Method 2: Fallback to HTML input element
      // Trying HTML input fallback
      final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
      uploadInput.multiple = true;
      uploadInput.accept = '*/*';
      
      uploadInput.onChange.listen((e) {
        final files = uploadInput.files;
        if (files != null && files.isNotEmpty) {
          // HTML input success
          _convertAndUploadHtmlFiles(context, files);
        }
      });
      
      uploadInput.click();
      
    } catch (e) {
      // File picker error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File picker failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _convertAndUploadHtmlFiles(BuildContext context, List<html.File> htmlFiles) async {
    try {
      final List<PlatformFile> platformFiles = [];
      
      for (final htmlFile in htmlFiles) {
        final reader = html.FileReader();
        reader.readAsArrayBuffer(htmlFile);
        
        await reader.onLoad.first;
        
        final bytes = Uint8List.fromList(reader.result as List<int>);
        
        final platformFile = PlatformFile(
          name: htmlFile.name,
          size: htmlFile.size,
          bytes: bytes,
        );
        
        platformFiles.add(platformFile);
      }
      
      if (platformFiles.isNotEmpty && context.mounted) {
        // Files converted successfully
        context.read<UploadProvider>().uploadFiles(platformFiles);
      }
    } catch (e) {
      // File conversion failed
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File conversion failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}