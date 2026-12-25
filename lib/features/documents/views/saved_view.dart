import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../document_demo.dart';
import '../widgets/common_states.dart';
import '../widgets/resource_card.dart';

class SavedResourcesView extends StatefulWidget {
  const SavedResourcesView({
    super.key,
    required this.user,
    required this.documents,
    required this.savedIds,
    required this.likedIds,
    required this.downloadedIds,
    required this.onRefresh,
    required this.onOpenDocument,
    required this.onToggleSave,
    required this.onToggleLike,
    required this.onExplore,
    required this.onBack,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final Set<String> savedIds;
  final Set<String> likedIds;
  final Set<String> downloadedIds;
  final Future<void> Function() onRefresh;
  final ValueChanged<StudyDocument> onOpenDocument;
  final ValueChanged<StudyDocument> onToggleSave;
  final ValueChanged<StudyDocument> onToggleLike;
  final VoidCallback onExplore;
  final VoidCallback onBack;

  @override
  State<SavedResourcesView> createState() => _SavedResourcesViewState();
}

class _SavedResourcesViewState extends State<SavedResourcesView> {
  String _filter = 'Bookmarked';

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final accessible = widget.documents.where(
      (doc) =>
          doc.status == ReviewStatus.approved ||
          doc.ownerId == widget.user.id ||
          widget.user.role == UserRole.admin,
    );

    final bookmarked = accessible
        .where((doc) => widget.savedIds.contains(doc.id))
        .toList();
    final downloaded = accessible
        .where((doc) => widget.downloadedIds.contains(doc.id))
        .toList();
    final activeList = _filter == 'Bookmarked' ? bookmarked : downloaded;

    return Column(
      children: [
        PageTopBar(
          title: 'Saved Library',
          subtitle: 'Bookmarks & downloaded resources',
          onBack: widget.onBack,
        ),
        Expanded(
          child: RefreshIndicator(
            color: palette.primary,
            onRefresh: widget.onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    children: [
                      _SegmentButton(
                        label: 'Bookmarked (${bookmarked.length})',
                        icon: Icons.bookmark_rounded,
                        selected: _filter == 'Bookmarked',
                        onTap: () => setState(() => _filter = 'Bookmarked'),
                      ),
                      const SizedBox(width: 4),
                      _SegmentButton(
                        label: 'Downloaded (${downloaded.length})',
                        icon: Icons.download_done_rounded,
                        selected: _filter == 'Downloaded',
                        onTap: () => setState(() => _filter = 'Downloaded'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (activeList.isEmpty)
                  EmptyStateCard(
                    icon: _filter == 'Bookmarked'
                        ? Icons.bookmark_border_rounded
                        : Icons.download_for_offline_outlined,
                    title: _filter == 'Bookmarked'
                        ? 'No saved resources yet'
                        : 'No downloaded resources yet',
                    message: _filter == 'Bookmarked'
                        ? 'Bookmark lecture notes, slides, or past exams to access them quickly.'
                        : 'Materials you download will appear here for quick reference.',
                    actionLabel: 'Explore Resources',
                    onAction: widget.onExplore,
                  )
                else
                  ...activeList.map(
                    (doc) => ResourceCard(
                      document: doc,
                      isSaved: widget.savedIds.contains(doc.id),
                      isLiked: widget.likedIds.contains(doc.id),
                      isDownloaded: widget.downloadedIds.contains(doc.id),
                      onTap: () => widget.onOpenDocument(doc),
                      onToggleSave: () => widget.onToggleSave(doc),
                      onToggleLike: () => widget.onToggleLike(doc),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Material(
        color: selected ? palette.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected ? Colors.white : palette.slate,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.style(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
