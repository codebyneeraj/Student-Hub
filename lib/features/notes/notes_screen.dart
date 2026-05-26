import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/note_card.dart';
import 'widgets/search_bar_widget.dart';

class _NoteData {
  final String tag;
  final _TagStyle tagStyle;
  final String timestamp;
  final String title;
  final String preview;
  final String? imageUrl;
  final bool showOpenNote;

  const _NoteData({
    required this.tag,
    required this.tagStyle,
    required this.timestamp,
    required this.title,
    required this.preview,
    this.imageUrl,
    this.showOpenNote = false,
  });
}

enum _TagStyle { primary, secondary, tertiary }

class _FolderData {
  final String name;
  final String code;
  final IconData icon;
  final _FolderColorStyle colorStyle;
  final List<_NoteData> notes;

  const _FolderData({
    required this.name,
    required this.code,
    required this.icon,
    required this.colorStyle,
    required this.notes,
  });
}

enum _FolderColorStyle { primary, secondary, tertiary, surfaceTint, primaryContainer }

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  _FolderData? _selectedFolder;

  static const List<_FolderData> _folders = [
    _FolderData(
      name: 'Algorithm Design',
      code: 'CS301 \u2022 Dr. Aris',
      icon: Icons.terminal_rounded,
      colorStyle: _FolderColorStyle.primary,
      notes: [
        _NoteData(
          tag: '#AI',
          tagStyle: _TagStyle.primary,
          timestamp: '2h ago',
          title: 'Neural Networks Intro',
          preview:
              'Understanding the basic architecture of perceptrons and the backpropagation algorithm in deep learning frameworks.',
          showOpenNote: true,
        ),
        _NoteData(
          tag: '#DESIGN',
          tagStyle: _TagStyle.primary,
          timestamp: '1 week ago',
          title: 'Bento Grid Layouts',
          preview:
              'Exploring the Apple-inspired grid system for dashboard layouts. Emphasis on 24px radius and 16px gutter spacing for maximum aesthetics.',
        ),
      ],
    ),
    _FolderData(
      name: 'Operating Systems',
      code: 'CS304 \u2022 Prof. Miller',
      icon: Icons.settings_ethernet_rounded,
      colorStyle: _FolderColorStyle.secondary,
      notes: [
        _NoteData(
          tag: '#PYTHON',
          tagStyle: _TagStyle.secondary,
          timestamp: 'Yesterday',
          title: 'List Comprehensions',
          preview:
              'Pythonic ways to create lists using expressions. This is significantly faster for large datasets compared to traditional for-loops.',
        ),
      ],
    ),
    _FolderData(
      name: 'Database Systems',
      code: 'CS302 \u2022 Dr. Watson',
      icon: Icons.storage_rounded,
      colorStyle: _FolderColorStyle.tertiary,
      notes: [
        _NoteData(
          tag: '#WEBDEV',
          tagStyle: _TagStyle.secondary,
          timestamp: 'Oct 22',
          title: 'Tailwind Best Practices',
          preview:
              'Utility-first CSS strategies and why using a design system token-first approach is superior for scaling applications.',
        ),
      ],
    ),
    _FolderData(
      name: 'Physics & Optics',
      code: 'PH101 \u2022 Dr. Keller',
      icon: Icons.science_rounded,
      colorStyle: _FolderColorStyle.surfaceTint,
      notes: [
        _NoteData(
          tag: '#PHYSICS',
          tagStyle: _TagStyle.primary,
          timestamp: 'Oct 24',
          title: 'Quantum Mechanics',
          preview:
              "Review of Schrodinger's equation and particle-wave duality principles.",
          imageUrl:
              'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=600&q=80',
        ),
      ],
    ),
    _FolderData(
      name: 'Discrete Math',
      code: 'MA201 \u2022 Prof. Ray',
      icon: Icons.calculate_rounded,
      colorStyle: _FolderColorStyle.primaryContainer,
      notes: [
        _NoteData(
          tag: '#MATH',
          tagStyle: _TagStyle.tertiary,
          timestamp: '3 days ago',
          title: 'Linear Algebra Finals',
          preview:
              'Summary of Eigenvalues and Eigenvectors. Focus on diagonal matrices and their applications in graph theory.',
        ),
      ],
    ),
  ];

  Color _resolveColor(_FolderColorStyle style, ColorScheme c) {
    switch (style) {
      case _FolderColorStyle.primary:
        return c.primary;
      case _FolderColorStyle.secondary:
        return c.secondary;
      case _FolderColorStyle.tertiary:
        return c.tertiary;
      case _FolderColorStyle.surfaceTint:
        return c.surfaceTint;
      case _FolderColorStyle.primaryContainer:
        return c.primaryContainer;
    }
  }

  (Color bg, Color text) _resolveTagColors(_TagStyle style, BuildContext ctx) {
    final c = ctx.colors;
    final extra = ctx.extraColors;
    switch (style) {
      case _TagStyle.primary:
        return (extra.primaryFixed, extra.onPrimaryFixedVariant);
      case _TagStyle.secondary:
        return (c.secondaryContainer, c.onSecondaryContainer);
      case _TagStyle.tertiary:
        return (extra.tertiaryFixed, extra.onTertiaryFixedVariant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.surface,
      appBar: const StudentHubAppBar(title: 'StudentHub'),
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
    );
  }

  Widget _buildFolderView() {
    final c = context.colors;
    return CustomScrollView(
      key: const ValueKey('folders_view'),
      slivers: [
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
                final color = _resolveColor(folder.colorStyle, c);
                return _FolderCard(
                  folder: folder,
                  color: color,
                  bgTint: color.withValues(alpha: 0.1),
                  onTap: () {
                    setState(() {
                      _selectedFolder = folder;
                    });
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
    final color = _resolveColor(folder.colorStyle, c);
    final bgTint = color.withValues(alpha: 0.1);

    return CustomScrollView(
      key: ValueKey('notes_view_${folder.name}'),
      slivers: [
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
                        folder.icon,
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
                            folder.name,
                            style: AppTextStyles.headlineLg(
                                color: c.onSurface),
                          ),
                          Text(
                            folder.code,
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
        if (folder.notes.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text('No notes inside this folder yet.'),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childCount: folder.notes.length,
              itemBuilder: (context, i) {
                final n = folder.notes[i];
                final (tagBg, tagText) = _resolveTagColors(n.tagStyle, context);
                return NoteCard(
                  tag: n.tag,
                  tagBg: tagBg,
                  tagText: tagText,
                  timestamp: n.timestamp,
                  title: n.title,
                  preview: n.preview,
                  imageUrl: n.imageUrl,
                  showOpenNote: n.showOpenNote,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _FolderCard extends StatefulWidget {
  final _FolderData folder;
  final Color color;
  final Color bgTint;
  final VoidCallback onTap;

  const _FolderCard({
    required this.folder,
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
                            widget.folder.icon,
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
                            '${widget.folder.notes.length}',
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
                      widget.folder.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyLg(color: c.onSurface)
                          .copyWith(fontWeight: FontWeight.w700, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    // Subtitle / Course Code
                    Text(
                      widget.folder.code.split('\u2022')[0].trim(),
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
