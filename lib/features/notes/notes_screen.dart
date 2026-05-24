import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_text_styles.dart';
import 'widgets/note_card.dart';
import 'widgets/search_bar_widget.dart';

class _NoteData {
  final String tag;
  final Color tagBg;
  final Color tagText;
  final String timestamp;
  final String title;
  final String preview;
  final String? imageUrl;
  final bool showOpenNote;

  const _NoteData({
    required this.tag,
    required this.tagBg,
    required this.tagText,
    required this.timestamp,
    required this.title,
    required this.preview,
    this.imageUrl,
    this.showOpenNote = false,
  });
}

class _FolderData {
  final String name;
  final String code;
  final IconData icon;
  final Color color;
  final Color bgTint;
  final List<_NoteData> notes;

  const _FolderData({
    required this.name,
    required this.code,
    required this.icon,
    required this.color,
    required this.bgTint,
    required this.notes,
  });
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  _FolderData? _selectedFolder;

  static final List<_FolderData> _folders = [
    _FolderData(
      name: 'Algorithm Design',
      code: 'CS301 \u2022 Dr. Aris',
      icon: Icons.terminal_rounded,
      color: AppColors.primary,
      bgTint: AppColors.primary.withValues(alpha: 0.1),
      notes: const [
        _NoteData(
          tag: '#AI',
          tagBg: AppColors.primaryFixed,
          tagText: AppColors.onPrimaryFixedVariant,
          timestamp: '2h ago',
          title: 'Neural Networks Intro',
          preview:
              'Understanding the basic architecture of perceptrons and the backpropagation algorithm in deep learning frameworks.',
          showOpenNote: true,
        ),
        _NoteData(
          tag: '#DESIGN',
          tagBg: AppColors.primaryFixed,
          tagText: AppColors.onPrimaryFixedVariant,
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
      color: AppColors.secondary,
      bgTint: AppColors.secondary.withValues(alpha: 0.1),
      notes: const [
        _NoteData(
          tag: '#PYTHON',
          tagBg: AppColors.secondaryContainer,
          tagText: AppColors.onSecondaryContainer,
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
      color: AppColors.tertiary,
      bgTint: AppColors.tertiary.withValues(alpha: 0.1),
      notes: const [
        _NoteData(
          tag: '#WEBDEV',
          tagBg: AppColors.secondaryContainer,
          tagText: AppColors.onSecondaryContainer,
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
      color: AppColors.surfaceTint,
      bgTint: AppColors.surfaceTint.withValues(alpha: 0.1),
      notes: const [
        _NoteData(
          tag: '#PHYSICS',
          tagBg: AppColors.primaryFixed,
          tagText: AppColors.onPrimaryFixedVariant,
          timestamp: 'Oct 24',
          title: 'Quantum Mechanics',
          preview:
              "Review of Schrödinger's equation and particle-wave duality principles.",
          imageUrl:
              'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=600&q=80',
        ),
      ],
    ),
    _FolderData(
      name: 'Discrete Math',
      code: 'MA201 \u2022 Prof. Ray',
      icon: Icons.calculate_rounded,
      color: AppColors.primaryContainer,
      bgTint: AppColors.primaryContainer.withValues(alpha: 0.1),
      notes: const [
        _NoteData(
          tag: '#MATH',
          tagBg: AppColors.tertiaryFixed,
          tagText: AppColors.onTertiaryFixedVariant,
          timestamp: '3 days ago',
          title: 'Linear Algebra Finals',
          preview:
              'Summary of Eigenvalues and Eigenvectors. Focus on diagonal matrices and their applications in graph theory.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                  style: AppTextStyles.headlineMd(color: AppColors.onSurface),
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
                return _FolderCard(
                  folder: folder,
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
    final folder = _selectedFolder!;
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
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.outlineVariant.withValues(
                                  alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.arrow_back_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Folders',
                                style: AppTextStyles.labelLg(
                                    color: AppColors.primary),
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
                        color: folder.bgTint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        folder.icon,
                        color: folder.color,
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
                                color: AppColors.onSurface),
                          ),
                          Text(
                            folder.code,
                            style: AppTextStyles.bodyMd(
                                color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Saved Notes',
                  style: AppTextStyles.headlineMd(color: AppColors.onSurface),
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
                return NoteCard(
                  tag: n.tag,
                  tagBg: n.tagBg,
                  tagText: n.tagText,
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
  final VoidCallback onTap;

  const _FolderCard({
    required this.folder,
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
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(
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
                            color: widget.folder.bgTint,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            widget.folder.icon,
                            color: widget.folder.color,
                            size: 22,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.folder.notes.length}',
                            style: AppTextStyles.labelLg(
                                    color: AppColors.onSurfaceVariant)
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
                      style: AppTextStyles.bodyLg(color: AppColors.onSurface)
                          .copyWith(fontWeight: FontWeight.w700, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    // Subtitle / Course Code
                    Text(
                      widget.folder.code.split('\u2022')[0].trim(),
                      style: AppTextStyles.labelLg(
                          color: AppColors.onSurfaceVariant),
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

