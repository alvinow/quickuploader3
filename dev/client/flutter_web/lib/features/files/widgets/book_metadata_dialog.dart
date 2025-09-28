import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/file_model.dart';
import '../models/book_metadata_model.dart';
import '../providers/file_provider.dart';
import '../services/file_service.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/custom_dialog.dart';

class BookMetadataDialog extends StatefulWidget {
  final FileItem file;

  const BookMetadataDialog({
    super.key,
    required this.file,
  });

  @override
  State<BookMetadataDialog> createState() {
    return _BookMetadataDialogState();
  }
}

class _BookMetadataDialogState extends State<BookMetadataDialog> {
  final _formKey = GlobalKey<FormState>();
  final _fileService = FileService();
  
  bool _isLoading = true;
  bool _isSaving = false;
  BookMetadata? _metadata;
  
  // Form controllers for Digital Book metadata elements
  final _titleController = TextEditingController();
  final _creatorController = TextEditingController();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _publisherController = TextEditingController();
  final _contributorController = TextEditingController();
  final _rightsController = TextEditingController();
  final _dateController = TextEditingController();
  final _typeController = TextEditingController();
  final _formatController = TextEditingController();
  final _identifierController = TextEditingController();
  final _languageController = TextEditingController();
  final _sourceController = TextEditingController();
  final _relationController = TextEditingController();
  final _coverageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _creatorController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    _publisherController.dispose();
    _contributorController.dispose();
    _rightsController.dispose();
    _dateController.dispose();
    _typeController.dispose();
    _formatController.dispose();
    _identifierController.dispose();
    _languageController.dispose();
    _sourceController.dispose();
    _relationController.dispose();
    _coverageController.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    
    try {
      final metadata = await _fileService.getFileMetadata(widget.file.id);
      setState(() {
        _metadata = metadata;
        _populateControllers();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load metadata: $e')),
        );
      }
    }
  }

  void _populateControllers() {
    if (_metadata == null) return;
    
    _titleController.text = _metadata!.title ?? '';
    _creatorController.text = _metadata!.creator ?? '';
    _subjectController.text = _metadata!.subject ?? '';
    _descriptionController.text = _metadata!.description ?? '';
    _publisherController.text = _metadata!.publisher ?? '';
    _contributorController.text = _metadata!.contributor ?? '';
    _rightsController.text = _metadata!.rights ?? '';
    _dateController.text = _metadata!.date ?? '';
    _typeController.text = _metadata!.type ?? '';
    _formatController.text = _metadata!.format ?? '';
    _identifierController.text = _metadata!.identifier ?? '';
    _languageController.text = _metadata!.language ?? '';
    _sourceController.text = _metadata!.source ?? '';
    _relationController.text = _metadata!.relation ?? '';
    _coverageController.text = _metadata!.coverage ?? '';
  }

  Future<void> _saveMetadata() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final updates = <String, dynamic>{};
      
      // Only include fields that have values
      if (_titleController.text.isNotEmpty) {
        updates['title'] = _titleController.text;
      }
      if (_creatorController.text.isNotEmpty) {
        updates['creator'] = _creatorController.text;
      }
      if (_subjectController.text.isNotEmpty) {
        updates['subject'] = _subjectController.text;
      }
      if (_descriptionController.text.isNotEmpty) {
        updates['description'] = _descriptionController.text;
      }
      if (_publisherController.text.isNotEmpty) {
        updates['publisher'] = _publisherController.text;
      }
      if (_contributorController.text.isNotEmpty) {
        updates['contributor'] = _contributorController.text;
      }
      if (_rightsController.text.isNotEmpty) {
        updates['rights'] = _rightsController.text;
      }
      if (_dateController.text.isNotEmpty) {
        updates['date'] = _dateController.text;
      }
      if (_typeController.text.isNotEmpty) {
        updates['type'] = _typeController.text;
      }
      if (_formatController.text.isNotEmpty) {
        updates['format'] = _formatController.text;
      }
      if (_identifierController.text.isNotEmpty) {
        updates['identifier'] = _identifierController.text;
      }
      if (_languageController.text.isNotEmpty) {
        updates['language'] = _languageController.text;
      }
      if (_sourceController.text.isNotEmpty) {
        updates['source'] = _sourceController.text;
      }
      if (_relationController.text.isNotEmpty) {
        updates['relation'] = _relationController.text;
      }
      if (_coverageController.text.isNotEmpty) {
        updates['coverage'] = _coverageController.text;
      }

      await _fileService.updateFileMetadata(widget.file.id, updates);
      
      if (mounted) {
        // Refresh the file provider to reflect changes
        final fileProvider = Provider.of<FileProvider>(context, listen: false);
        await fileProvider.refreshFiles();
        
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Metadata updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update metadata: $e')),
        );
      }
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'Edit Metadata - ${widget.file.originalName}',
      maxWidth: 600,
      maxHeight: 700,
      actions: _isLoading ? null : [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        LoadingButton(
          onPressed: _saveMetadata,
          isLoading: _isSaving,
          text: 'Save Metadata',
        ),
      ],
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Core metadata fields
                  _buildSectionHeader('Basic Information'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _titleController,
                    label: 'Title',
                    hint: 'The formal title of the resource',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _creatorController,
                    label: 'Creator',
                    hint: 'Author or primary creator (surname first)',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _subjectController,
                    label: 'Subject',
                    hint: 'Topic or subject of the resource',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Summary, abstract, or table of contents',
                    maxLines: 3,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Publication information
                  _buildSectionHeader('Publication Information'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _publisherController,
                    label: 'Publisher',
                    hint: 'Publishing house or organization',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _dateController,
                    label: 'Date',
                    hint: 'Publication date (YYYY-MM-DD format)',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _contributorController,
                    label: 'Contributor',
                    hint: 'Editor, illustrator, translator, etc.',
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Technical information
                  _buildSectionHeader('Technical Information'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _typeController,
                    label: 'Type',
                    hint: 'Nature or genre (e.g., Text, Image, etc.)',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _formatController,
                    label: 'Format',
                    hint: 'Physical or digital format',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _identifierController,
                    label: 'Identifier',
                    hint: 'ISBN, DOI, or unique identifier',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _languageController,
                    label: 'Language',
                    hint: 'Language code (e.g., eng for English)',
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Additional information
                  _buildSectionHeader('Additional Information'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _rightsController,
                    label: 'Rights',
                    hint: 'Copyright or usage rights information',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _sourceController,
                    label: 'Source',
                    hint: 'Related resource from which this is derived',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _relationController,
                    label: 'Relation',
                    hint: 'Related resources (series, volumes, etc.)',
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _coverageController,
                    label: 'Coverage',
                    hint: 'Spatial or temporal topic coverage',
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
    );
  }
}