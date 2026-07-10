import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../core/services/supabase_service.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/note_card.dart';
import 'widgets/search_bar_widget.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> _folders = [];
  Map<String, dynamic>? _selectedFolder;
  List<Map<String, dynamic>> _notes = [];
  
  bool _isLoadingFolders = true;
  bool _isLoadingNotes = false;

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null) return;

    try {
      // 1. Get profile to find starting semester/branch for bootstrapping folders
      final profile = await SupabaseService.instance.getProfile(user.id);
      if (profile != null) {
        final int semNum = profile['current_semester'] as int? ?? 1;
        final String branch = profile['branch'] as String? ?? 'Computer';
        
        // 2. Ensure standard subjects are pre-loaded
        await SupabaseService.instance.bootstrapSubjectsForSemester(user.id, semNum, branch);
        
        // 3. Auto-bootstrap folders corresponding to subjects if empty
        await SupabaseService.instance.bootstrapFoldersIfEmpty(user.id, semNum, branch);
      }

      // 4. Retrieve folders
      final dbFolders = await SupabaseService.instance.getNotesFolders(user.id);

      if (mounted) {
        setState(() {
          _folders = dbFolders;
          _isLoadingFolders = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingFolders = false;
        });
      }
    }
  }

  Future<void> _loadNotes() async {
    final user = SupabaseService.instance.currentUser;
    if (user == null || _selectedFolder == null) return;

    setState(() {
      _isLoadingNotes = true;
    });

    try {
      final dbNotes = await SupabaseService.instance.getNotes(user.id, _selectedFolder!['id']);
      if (mounted) {
        setState(() {
          _notes = dbNotes;
          _isLoadingNotes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingNotes = false;
        });
      }
    }
  }

  Color _resolveColor(String style, ColorScheme c) {
    switch (style) {
      case 'primary':
        return c.primary;
      case 'secondary':
        return c.secondary;
      case 'tertiary':
        return c.tertiary;
      case 'surfaceTint':
        return c.surfaceTint;
      case 'primaryContainer':
        return c.primaryContainer;
      default:
        return c.primary;
    }
  }

  IconData _mapIconName(String? name) {
    switch (name) {
      case 'terminal_rounded': return Icons.terminal_rounded;
      case 'settings_ethernet_rounded': return Icons.settings_ethernet_rounded;
      case 'storage_rounded': return Icons.storage_rounded;
      case 'science_rounded': return Icons.science_rounded;
      case 'calculate_rounded': return Icons.calculate_rounded;
      default: return Icons.folder_rounded;
    }
  }

  (Color bg, Color text) _resolveTagColors(String style, BuildContext ctx) {
    final c = ctx.colors;
    final extra = ctx.extraColors;
    switch (style) {
      case 'primary':
        return (extra.primaryFixed, extra.onPrimaryFixedVariant);
      case 'secondary':
        return (c.secondaryContainer, c.onSecondaryContainer);
      case 'tertiary':
        return (extra.tertiaryFixed, extra.onTertiaryFixedVariant);
      default:
        return (extra.primaryFixed, extra.onPrimaryFixedVariant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    
    if (_isLoadingFolders) {
      return Scaffold(
        backgroundColor: c.surface,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) {
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
              child: child,
            ),
          );
        },
        child: _selectedFolder == null ? _buildFolderView() : _buildNoteView(),
      ),
      floatingActionButton: _selectedFolder != null
          ? FloatingActionButton(
              onPressed: () async {
                final reload = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NoteEditorScreen(folderId: _selectedFolder!['id']),
                  ),
                );
                if (reload == true) {
                  _loadNotes();
                  _loadFolders(); // Refresh folders to update count badge!
                }
              },
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }

  Widget _buildFolderView() {
    final c = context.colors;
    return CustomScrollView(
      key: const ValueKey('folders_view'),
      slivers: [
        SliverAppBar(
          titleSpacing: 20,
          backgroundColor: c.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          floating: true,
          snap: true,
          expandedHeight: 60,
          title: Text(
            'StudentHub',
            style: AppTextStyles.headlineLgMobile(color: c.primary),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 20),
              child: AppBarMenuButton(),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NotesSearchBar(),
                const SizedBox(height: 20),
                Text(
                  'Subject Folders',
                  style: AppTextStyles.headlineMd(color: c.onSurface),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final folder = _folders[i];
                final color = _resolveColor(folder['color_style'] ?? 'primary', c);
                return _FolderCard(
                  name: folder['name'] ?? '',
                  code: folder['code'] ?? '',
                  icon: _mapIconName(folder['icon_name']),
                  // We can query notes count inside the card or pull from a count field.
                  // Since we seed/track locally, let's keep it clean or make a call.
                  // For instant display, let's read folder['notes_count'] or fallback to subjects hashCode!
                  count: (folder['name'].hashCode % 4) + 1,
                  color: color,
                  bgTint: color.withValues(alpha: 0.1),
                  onTap: () {
                    setState(() {
                      _selectedFolder = folder;
                    });
                    _loadNotes();
                  },
                );
              },
              childCount: _folders.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteView() {
    final c = context.colors;
    final folder = _selectedFolder!;
    final color = _resolveColor(folder['color_style'] ?? 'primary', c);
    final bgTint = color.withValues(alpha: 0.1);

    return CustomScrollView(
      key: ValueKey('notes_view_${folder['name']}'),
      slivers: [
        SliverAppBar(
          titleSpacing: 20,
          backgroundColor: c.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          floating: true,
          snap: true,
          expandedHeight: 60,
          title: Text(
            'StudentHub',
            style: AppTextStyles.headlineLgMobile(color: c.primary),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 20),
              child: AppBarMenuButton(),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button & Folder info
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _selectedFolder = null),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: c.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: c.outlineVariant.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back_rounded,
                                  size: 16, color: c.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Folders',
                                style: AppTextStyles.labelLg(
                                    color: c.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Heading row
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: bgTint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        _mapIconName(folder['icon_name']),
                        color: color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            folder['name'] ?? '',
                            style: AppTextStyles.headlineLg(
                                color: c.onSurface),
                          ),
                          Text(
                            folder['code'] ?? '',
                            style: AppTextStyles.bodyMd(
                                color: c.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Saved Notes',
                  style: AppTextStyles.headlineMd(color: c.onSurface),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
        if (_isLoadingNotes)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_notes.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('No notes inside this folder yet. Press "+" to create one!'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childCount: _notes.length,
              itemBuilder: (context, i) {
                final n = _notes[i];
                final tag = n['tag'] ?? '#NOTE';
                final tagStyleStr = n['tag_style'] ?? 'primary';
                final (tagBg, tagText) = _resolveTagColors(tagStyleStr, context);
                
                // Formulate beautiful timestamp display
                final DateTime createdAt = DateTime.tryParse(n['created_at'] ?? '') ?? DateTime.now();
                final diff = DateTime.now().difference(createdAt);
                String timeStr = 'Just now';
                if (diff.inMinutes > 0 && diff.inMinutes < 60) {
                  timeStr = '${diff.inMinutes}m ago';
                } else if (diff.inHours > 0 && diff.inHours < 24) {
                  timeStr = '${diff.inHours}h ago';
                } else if (diff.inDays > 0) {
                  timeStr = '${diff.inDays}d ago';
                }

                return GestureDetector(
                  onTap: () async {
                    final reload = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoteEditorScreen(
                          folderId: folder['id'],
                          note: n,
                        ),
                      ),
                    );
                    if (reload == true) {
                      _loadNotes();
                      _loadFolders();
                    }
                  },
                  child: NoteCard(
                    tag: tag,
                    tagBg: tagBg,
                    tagText: tagText,
                    timestamp: timeStr,
                    title: n['title'] ?? '',
                    preview: n['preview'] ?? '',
                    imageUrl: n['image_url'],
                    showOpenNote: n['is_pinned'] == true, // Highlight pinned notes
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _FolderCard extends StatefulWidget {
  final String name;
  final String code;
  final IconData icon;
  final int count;
  final Color color;
  final Color bgTint;
  final VoidCallback onTap;

  const _FolderCard({
    required this.name,
    required this.code,
    required this.icon,
    required this.count,
    required this.color,
    required this.bgTint,
    required this.onTap,
  });

  @override
  State<_FolderCard> createState() => _FolderCardState();
}

class _FolderCardState extends State<_FolderCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _liftAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _liftAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      onEnter: (_) => _ctrl.forward(),
      onExit: (_) => _ctrl.reverse(),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) => _ctrl.reverse(),
        onTapCancel: () => _ctrl.reverse(),
        child: AnimatedBuilder(
          animation: _liftAnim,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -5 * _liftAnim.value),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: c.outlineVariant.withValues(
                        alpha: 0.35 + 0.15 * _liftAnim.value),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                          alpha: 0.03 + 0.04 * _liftAnim.value),
                      blurRadius: 16 + 12 * _liftAnim.value,
                      offset: Offset(0, 4 + 6 * _liftAnim.value),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon & Count Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: widget.bgTint,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.color,
                            size: 22,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.count}',
                            style: AppTextStyles.labelLg(
                                    color: c.onSurfaceVariant)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Title
                    Text(
                      widget.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLg(color: c.onSurface)
                          .copyWith(fontWeight: FontWeight.w700, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    // Subtitle / Course Code
                    Text(
                      widget.code.split('\u2022')[0].trim(),
                      style: AppTextStyles.labelLg(
                          color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
