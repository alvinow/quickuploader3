import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/file_model.dart';
import '../models/digital_library_metadata_model.dart';
import '../providers/file_provider.dart';
import '../services/file_service.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/custom_dialog.dart';

class MetadataEditingDialog extends StatefulWidget {
  final FileItem file;

  const MetadataEditingDialog({
    super.key,
    required this.file,
  });

  @override
  State<MetadataEditingDialog> createState() => _MetadataEditingDialogState();
}

class _MetadataEditingDialogState extends State<MetadataEditingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _fileService = FileService();
  
  bool _isLoading = true;
  bool _isSaving = false;
  DigitalLibraryMetadata? _metadata;
  
  // Form controllers
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _publisherController = TextEditingController();
  final _editionController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _abstractController = TextEditingController();
  final _isbnController = TextEditingController();
  final _doiController = TextEditingController();
  final _pageCountController = TextEditingController();
  final _notesController = TextEditingController();
  
  // List controllers for arrays
  final _authorsController = TextEditingController();
  final _creatorsController = TextEditingController();
  final _languagesController = TextEditingController();
  final _subjectsController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _categoriesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMetadata();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _publisherController.dispose();
    _editionController.dispose();
    _descriptionController.dispose();
    _abstractController.dispose();
    _isbnController.dispose();
    _doiController.dispose();
    _pageCountController.dispose();
    _notesController.dispose();
    _authorsController.dispose();
    _creatorsController.dispose();
    _languagesController.dispose();
    _subjectsController.dispose();
    _keywordsController.dispose();
    _categoriesController.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    try {
      final metadata = await _fileService.getFileMetadata(widget.file.id);
      setState(() {
        //_metadata = metadata;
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
    _subtitleController.text = _metadata!.subtitle ?? '';
    _publisherController.text = _metadata!.publisher ?? '';
    _editionController.text = _metadata!.edition ?? '';
    _descriptionController.text = _metadata!.description ?? '';
    _abstractController.text = _metadata!.abstract ?? '';
    _isbnController.text = _metadata!.isbn ?? '';
    _doiController.text = _metadata!.doi ?? '';
    _pageCountController.text = _metadata!.pageCount?.toString() ?? '';
    _notesController.text = _metadata!.notes ?? '';
    
    // Convert arrays to comma-separated strings
    _authorsController.text = _metadata!.authors?.join(', ') ?? '';
    _creatorsController.text = _metadata!.creators?.join(', ') ?? '';
    _languagesController.text = _metadata!.languages?.join(', ') ?? '';
    _subjectsController.text = _metadata!.subjects?.join(', ') ?? '';
    _keywordsController.text = _metadata!.keywords?.join(', ') ?? '';
    _categoriesController.text = _metadata!.categories?.join(', ') ?? '';
  }

  List<String>? _parseStringList(String text) {
    if (text.trim().isEmpty) return null;
    return text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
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
      if (_subtitleController.text.isNotEmpty) {
        updates['subtitle'] = _subtitleController.text;
      }
      if (_publisherController.text.isNotEmpty) {
        updates['publisher'] = _publisherController.text;
      }
      if (_editionController.text.isNotEmpty) {
        updates['edition'] = _editionController.text;
      }
      if (_descriptionController.text.isNotEmpty) {
        updates['description'] = _descriptionController.text;
      }
      if (_abstractController.text.isNotEmpty) {
        updates['abstract'] = _abstractController.text;
      }
      if (_isbnController.text.isNotEmpty) {
        updates['isbn'] = _isbnController.text;
      }
      if (_doiController.text.isNotEmpty) {
        updates['doi'] = _doiController.text;
      }
      if (_pageCountController.text.isNotEmpty) {
        updates['pageCount'] = int.tryParse(_pageCountController.text);
      }
      if (_notesController.text.isNotEmpty) {
        updates['notes'] = _notesController.text;
      }
      
      // Handle arrays
      final authors = _parseStringList(_authorsController.text);
      if (authors != null) updates['authors'] = authors;
      
      final creators = _parseStringList(_creatorsController.text);
      if (creators != null) updates['creators'] = creators;
      
      final languages = _parseStringList(_languagesController.text);
      if (languages != null) updates['languages'] = languages;
      
      final subjects = _parseStringList(_subjectsController.text);
      if (subjects != null) updates['subjects'] = subjects;
      
      final keywords = _parseStringList(_keywordsController.text);
      if (keywords != null) updates['keywords'] = keywords;
      
      final categories = _parseStringList(_categoriesController.text);
      if (categories != null) updates['categories'] = categories;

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
      maxWidth: 800,
      maxHeight: 600,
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
                          // Basic Information Section
                          _buildSectionHeader('Basic Information'),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _titleController,
                            label: 'Title',
                            hint: 'Enter the book title',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _subtitleController,
                            label: 'Subtitle',
                            hint: 'Enter the subtitle (optional)',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _authorsController,
                            label: 'Authors',
                            hint: 'Enter authors separated by commas',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _publisherController,
                            label: 'Publisher',
                            hint: 'Enter the publisher name',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _editionController,
                            label: 'Edition',
                            hint: 'e.g., 1st, 2nd, revised',
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Description Section
                          _buildSectionHeader('Description'),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _descriptionController,
                            label: 'Description',
                            hint: 'Short summary of the content',
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _abstractController,
                            label: 'Abstract',
                            hint: 'Detailed abstract or longer description',
                            maxLines: 4,
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Classification Section
                          _buildSectionHeader('Classification'),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _subjectsController,
                            label: 'Subjects',
                            hint: 'Enter subjects separated by commas',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _keywordsController,
                            label: 'Keywords',
                            hint: 'Enter keywords separated by commas',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _categoriesController,
                            label: 'Categories',
                            hint: 'Enter categories separated by commas',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _languagesController,
                            label: 'Languages',
                            hint: 'Enter languages separated by commas',
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Technical Information Section
                          _buildSectionHeader('Technical Information'),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _isbnController,
                            label: 'ISBN',
                            hint: 'Enter ISBN if available',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _doiController,
                            label: 'DOI',
                            hint: 'Digital Object Identifier',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _pageCountController,
                            label: 'Page Count',
                            hint: 'Number of pages',
                            keyboardType: TextInputType.number,
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Additional Information Section
                          _buildSectionHeader('Additional Information'),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _creatorsController,
                            label: 'Creators/Contributors',
                            hint: 'Editors, translators, etc. (separated by commas)',
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            controller: _notesController,
                            label: 'Notes',
                            hint: 'Additional notes about this item',
                            maxLines: 3,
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