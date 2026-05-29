import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';

class NoteEditorScreen extends StatefulWidget {
  final String folderId;
  final Map<String, dynamic>? note; // Null if creating a new note

  const NoteEditorScreen({
    super.key,
    required this.folderId,
    this.note,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _tagController = TextEditingController();
  
  String _selectedTagStyle = 'primary';
  bool _isPinned = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!['title'] ?? '';
      _bodyController.text = widget.note!['body'] ?? '';
      _tagController.text = widget.note!['tag'] ?? '';
      _selectedTagStyle = widget.note!['tag_style'] ?? 'primary';
      _isPinned = widget.note!['is_pinned'] ?? false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    final tag = _tagController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and content are required.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = SupabaseService.instance.currentUser;
      if (user == null) return;

      if (widget.note == null) {
        // Create new
        await SupabaseService.instance.createNote(
          userId: user.id,
          folderId: widget.folderId,
          title: title,
          body: body,
          tag: tag.isNotEmpty ? (tag.startsWith('#') ? tag : '#$tag') : '#NOTE',
          tagStyle: _selectedTagStyle,
        );
      } else {
        // Update existing
        await SupabaseService.instance.updateNote(
          noteId: widget.note!['id'],
          title: title,
          body: body,
          tag: tag.isNotEmpty ? (tag.startsWith('#') ? tag : '#$tag') : '#NOTE',
        );
        if (_isPinned != widget.note!['is_pinned']) {
          await SupabaseService.instance.toggleNotePin(widget.note!['id'], _isPinned);
        }
      }

      if (mounted) {
        Navigator.pop(context, true); // Return true to signal reload needed
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save note: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _delete() async {
    if (widget.note == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      await SupabaseService.instance.deleteNote(widget.note!['id']);
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete note: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isNew = widget.note == null;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        titleSpacing: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: c.surface,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: c.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isNew ? 'Create Note' : 'Edit Note',
          style: AppTextStyles.headlineMd(color: c.onSurface).copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!isNew)
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: c.error),
              onPressed: _delete,
            ),
          IconButton(
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned ? c.primary : c.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                _isPinned = !_isPinned;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title field
                  TextField(
                    controller: _titleController,
                    style: AppTextStyles.headlineLg(color: c.onSurface).copyWith(fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: 'Note Title',
                      hintStyle: AppTextStyles.headlineLg(color: c.onSurfaceVariant.withValues(alpha: 0.5))
                          .copyWith(fontWeight: FontWeight.bold),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Metadata Row: Tag name and tag style selection
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tagController,
                          style: AppTextStyles.bodyMd(color: c.onSurface).copyWith(fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            hintText: 'Add hashtag (e.g. AI)',
                            hintStyle: AppTextStyles.bodyMd(color: c.onSurfaceVariant.withValues(alpha: 0.5)),
                            prefixText: '#',
                            prefixStyle: AppTextStyles.bodyMd(color: c.primary).copyWith(fontWeight: FontWeight.bold),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: c.outlineVariant.withValues(alpha: 0.5)),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Dropdown for tag color styles
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
                        ),
                        child: DropdownButton<String>(
                          value: _selectedTagStyle,
                          underline: const SizedBox(),
                          dropdownColor: c.surfaceContainerLowest,
                          style: AppTextStyles.labelLg(color: c.onSurface),
                          items: const [
                            DropdownMenuItem(value: 'primary', child: Text('Primary')),
                            DropdownMenuItem(value: 'secondary', child: Text('Secondary')),
                            DropdownMenuItem(value: 'tertiary', child: Text('Tertiary')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedTagStyle = val;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Content Body
                  TextField(
                    controller: _bodyController,
                    style: AppTextStyles.bodyLg(color: c.onSurface),
                    maxLines: null,
                    minLines: 15,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      hintText: 'Type your notes here...',
                      hintStyle: AppTextStyles.bodyLg(color: c.onSurfaceVariant.withValues(alpha: 0.5)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _save,
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 2,
        icon: const Icon(Icons.save_rounded),
        label: Text('Save Note', style: AppTextStyles.bodyLg(color: c.onPrimary).copyWith(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
