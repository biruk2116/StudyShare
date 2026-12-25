import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../document_demo.dart';
import '../widgets/common_states.dart';
import '../widgets/resource_badges.dart';
import '../widgets/resource_card.dart';

class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({
    super.key,
    required this.user,
    required this.documents,
    required this.savedIds,
    required this.likedIds,
    required this.downloadedIds,
    required this.unreadNotificationsCount,
    required this.onRefresh,
    required this.onOpenSearch,
    required this.onSelectCategory,
    required this.onOpenUpload,
    required this.onOpenSaved,
    required this.onOpenMyUploads,
    required this.onOpenModeration,
    required this.onOpenProfile,
    required this.onOpenNotifications,
    required this.onOpenExploreSorted,
    required this.onOpenDocument,
    required this.onToggleSave,
    required this.onToggleLike,
    required this.onAdminReview,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final Set<String> savedIds;
  final Set<String> likedIds;
  final Set<String> downloadedIds;
  final int unreadNotificationsCount;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenSearch;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onOpenUpload;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenMyUploads;
  final VoidCallback onOpenModeration;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenNotifications;
  final ValueChanged<String> onOpenExploreSorted;
  final ValueChanged<StudyDocument> onOpenDocument;
  final ValueChanged<StudyDocument> onToggleSave;
  final ValueChanged<StudyDocument> onToggleLike;
  final void Function(StudyDocument doc, String action) onAdminReview;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final textScale = MediaQuery.textScalerOf(context)
        .scale(1.0)
        .clamp(1.0, 1.4);

    final approvedDocs = documents
        .where((d) => d.status == ReviewStatus.approved)
        .toList();
    final visibleDocs = documents
        .where(
          (d) =>
              d.status == ReviewStatus.approved ||
              d.ownerId == user.id ||
              user.role == UserRole.admin,
        )
        .toList();
    final myDocs = documents.where((d) => d.ownerId == user.id).toList();
    final pendingDocs = documents
        .where((d) => d.status == ReviewStatus.pending)
        .toList();

    final recentDocs = [...approvedDocs]
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    final popularDocs = [...approvedDocs]
      ..sort((a, b) => b.downloadCount.compareTo(a.downloadCount));
    final examDocs =
        approvedDocs
            .where((d) => StudyCategories.matches(d.category, 'Exams'))
            .toList()
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

    final recommendedDocs = _buildRecommended(approvedDocs);
    final totalDownloads = visibleDocs.fold<int>(
      0,
      (sum, doc) => sum + doc.downloadCount,
    );

    return RefreshIndicator(
      color: palette.primary,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          _TopBrandBar(
            user: user,
            unreadCount: unreadNotificationsCount,
            onNotifications: onOpenNotifications,
            onProfile: onOpenProfile,
          ),
          const SizedBox(height: 12),
          _WelcomeHeader(user: user),
          const SizedBox(height: 12),
          _SearchTriggerBar(onTap: onOpenSearch),
          const SizedBox(height: 14),
          _QuickActionBanner(
            user: user,
            pendingCount: pendingDocs.length,
            onUpload: onOpenUpload,
            onModeration: onOpenModeration,
            onExplore: () => onOpenExploreSorted('Newest'),
          ),
          const SizedBox(height: 12),
          _StatsStrip(
            user: user,
            approvedCount: approvedDocs.length,
            myUploadsCount: myDocs.length,
            savedCount: savedIds.length,
            pendingCount: pendingDocs.length,
            totalDownloads: totalDownloads,
            onExplore: () => onOpenExploreSorted('Newest'),
            onMyUploads: onOpenMyUploads,
            onSaved: onOpenSaved,
            onModeration: onOpenModeration,
          ),
          if (user.role == UserRole.admin && pendingDocs.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Pending Review',
              subtitle: '${pendingDocs.length} awaiting moderation',
              actionLabel: 'Queue',
              onAction: onOpenModeration,
            ),
            const SizedBox(height: 8),
            ...pendingDocs
                .take(2)
                .map(
                  (doc) => ResourceCard(
                    document: doc,
                    isSaved: savedIds.contains(doc.id),
                    isLiked: likedIds.contains(doc.id),
                    isDownloaded: downloadedIds.contains(doc.id),
                    showStatus: true,
                    onTap: () => onOpenDocument(doc),
                    onToggleSave: () => onToggleSave(doc),
                    onToggleLike: () => onToggleLike(doc),
                    onAdminReview: (action) => onAdminReview(doc, action),
                  ),
                ),
          ],
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Browse Categories',
            subtitle: 'Explore by study format',
            actionLabel: 'See all',
            onAction: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 8),
          _CategoryGrid(
            approvedDocs: approvedDocs,
            onSelectCategory: onSelectCategory,
          ),
          if (recommendedDocs.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Recommended for You',
              subtitle: user.role == UserRole.admin
                  ? 'Top picks across departments'
                  : 'Curated for ${user.department}',
              actionLabel: 'See all',
              onAction: () => onOpenExploreSorted('Most Liked'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 210 * textScale,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recommendedDocs.take(5).length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final doc = recommendedDocs[index];
                  return CompactResourceCard(
                    document: doc,
                    isSaved: savedIds.contains(doc.id),
                    isLiked: likedIds.contains(doc.id),
                    highlightBadge: doc.department == user.department
                        ? 'Your Dept'
                        : null,
                    onTap: () => onOpenDocument(doc),
                    onToggleSave: () => onToggleSave(doc),
                    onToggleLike: () => onToggleLike(doc),
                  );
                },
              ),
            ),
          ],
          if (popularDocs.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Popular & Featured',
              subtitle: 'Most downloaded by students',
              actionLabel: 'See all',
              onAction: () => onOpenExploreSorted('Most Downloaded'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 210 * textScale,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: popularDocs.take(5).length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final doc = popularDocs[index];
                  return CompactResourceCard(
                    document: doc,
                    isSaved: savedIds.contains(doc.id),
                    isLiked: likedIds.contains(doc.id),
                    highlightBadge: '#${index + 1} Popular',
                    onTap: () => onOpenDocument(doc),
                    onToggleSave: () => onToggleSave(doc),
                    onToggleLike: () => onToggleLike(doc),
                  );
                },
              ),
            ),
          ],
          if (examDocs.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Latest Exam Papers',
              subtitle: 'Past midterms & finals',
              actionLabel: 'See all',
              onAction: () => onSelectCategory('Exams'),
            ),
            const SizedBox(height: 8),
            ...examDocs
                .take(2)
                .map(
                  (doc) => ResourceCard(
                    document: doc,
                    isSaved: savedIds.contains(doc.id),
                    isLiked: likedIds.contains(doc.id),
                    isDownloaded: downloadedIds.contains(doc.id),
                    onTap: () => onOpenDocument(doc),
                    onToggleSave: () => onToggleSave(doc),
                    onToggleLike: () => onToggleLike(doc),
                  ),
                ),
          ],
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Recently Uploaded',
            subtitle: 'Latest additions to StudyShare',
            actionLabel: 'See all',
            onAction: () => onOpenExploreSorted('Newest'),
          ),
          const SizedBox(height: 8),
          if (recentDocs.isEmpty)
            EmptyStateCard(
              icon: Icons.library_books_outlined,
              title: 'No approved resources yet',
              message: 'Share lecture notes, slides, or past exam papers to build the academic library.',
              actionLabel: canUpload(user) ? 'Upload Resource' : null,
              onAction: canUpload(user) ? onOpenUpload : null,
            )
          else
            ...recentDocs
                .take(4)
                .map(
                  (doc) => ResourceCard(
                    document: doc,
                    isSaved: savedIds.contains(doc.id),
                    isLiked: likedIds.contains(doc.id),
                    isDownloaded: downloadedIds.contains(doc.id),
                    onTap: () => onOpenDocument(doc),
                    onToggleSave: () => onToggleSave(doc),
                    onToggleLike: () => onToggleLike(doc),
                  ),
                ),
        ],
      ),
    );
  }

  List<StudyDocument> _buildRecommended(List<StudyDocument> approved) {
    final scored = [...approved];
    scored.sort((a, b) {
      final scoreA =
          (a.department == user.department ? 1000 : 0) +
          (a.year == user.year ? 400 : 0) +
          a.likeCount +
          (a.downloadCount ~/ 5);
      final scoreB =
          (b.department == user.department ? 1000 : 0) +
          (b.year == user.year ? 400 : 0) +
          b.likeCount +
          (b.downloadCount ~/ 5);
      return scoreB.compareTo(scoreA);
    });
    return scored;
  }
}

class _TopBrandBar extends StatelessWidget {
  const _TopBrandBar({
    required this.user,
    required this.unreadCount,
    required this.onNotifications,
    required this.onProfile,
  });

  final DemoUser user;
  final int unreadCount;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        SvgPicture.asset('assets/images/logo.svg', width: 30, height: 30),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: AppTypography.style(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: palette.ink,
              ),
              children: [
                const TextSpan(text: 'Study'),
                TextSpan(
                  text: 'Share',
                  style: TextStyle(color: palette.primary),
                ),
              ],
            ),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: palette.border),
              ),
              child: IconButton(
                onPressed: onNotifications,
                tooltip: 'Notifications',
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: Icon(
                  Icons.notifications_outlined,
                  color: palette.ink,
                  size: 20,
                ),
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                right: -3,
                top: -3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pdfFg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.canvas, width: 1.5),
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: AppTypography.style(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onProfile,
          borderRadius: BorderRadius.circular(20),
          child: Semantics(
            label: 'Open profile',
            button: true,
            child: CircleAvatar(
              radius: 19,
              backgroundColor: palette.primarySoft,
              child: Text(
                user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                style: AppTypography.style(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: palette.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.user});

  final DemoUser user;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final firstName = user.name.trim().split(RegExp(r'\s+')).first;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    final roleBadge =
        '${user.role.name[0].toUpperCase()}${user.role.name.substring(1)}';
    final contextLabel = user.role == UserRole.student
        ? '$roleBadge • ${user.department} • ${user.year}'
        : '$roleBadge • ${user.department}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [InfoBadge(text: contextLabel)],
        ),
        const SizedBox(height: 6),
        Text(
          '$greeting, $firstName',
          style: AppTypography.style(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            height: 1.18,
            letterSpacing: -0.4,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          user.role == UserRole.admin
              ? 'Moderate submissions and keep university resources verified.'
              : user.role == UserRole.lecturer
              ? 'Share lecture slides and discover course materials.'
              : 'Discover notes, past papers, and study guides for your courses.',
          style: AppTypography.style(
            fontSize: 13,
            height: 1.38,
            color: palette.slate,
          ),
        ),
      ],
    );
  }
}

class _SearchTriggerBar extends StatelessWidget {
  const _SearchTriggerBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: palette.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search notes, exams, courses…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 13,
                    color: palette.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: palette.primary,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionBanner extends StatelessWidget {
  const _QuickActionBanner({
    required this.user,
    required this.pendingCount,
    required this.onUpload,
    required this.onModeration,
    required this.onExplore,
  });

  final DemoUser user;
  final int pendingCount;
  final VoidCallback onUpload;
  final VoidCallback onModeration;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final canContribute = canUpload(user);
    final isAdmin = user.role == UserRole.admin;

    final title = canContribute
        ? (user.role == UserRole.lecturer
              ? 'Share Teaching Materials'
              : 'Share Your Study Material')
        : isAdmin
        ? 'Moderation Queue'
        : 'Academic Resource Library';
    final subtitle = canContribute
        ? 'Upload notes, slides, or past exams for your department.'
        : isAdmin
        ? (pendingCount > 0
              ? '$pendingCount submissions awaiting review.'
              : 'All submissions are up to date.')
        : 'Browse verified academic materials.';
    final buttonLabel = canContribute
        ? 'Upload'
        : isAdmin
        ? 'Review'
        : 'Browse';
    final icon = canContribute
        ? Icons.cloud_upload_rounded
        : isAdmin
        ? Icons.verified_user_rounded
        : Icons.auto_stories_rounded;
    final action = canContribute
        ? onUpload
        : isAdmin
        ? onModeration
        : onExplore;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.style(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.style(
                    fontSize: 12,
                    height: 1.35,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: action,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size(68, 38),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              buttonLabel,
              style: AppTypography.style(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({
    required this.user,
    required this.approvedCount,
    required this.myUploadsCount,
    required this.savedCount,
    required this.pendingCount,
    required this.totalDownloads,
    required this.onExplore,
    required this.onMyUploads,
    required this.onSaved,
    required this.onModeration,
  });

  final DemoUser user;
  final int approvedCount;
  final int myUploadsCount;
  final int savedCount;
  final int pendingCount;
  final int totalDownloads;
  final VoidCallback onExplore;
  final VoidCallback onMyUploads;
  final VoidCallback onSaved;
  final VoidCallback onModeration;

  @override
  Widget build(BuildContext context) {
    if (user.role == UserRole.admin) {
      return Row(
        children: [
          StatSummaryTile(
            icon: Icons.pending_actions_rounded,
            value: '$pendingCount',
            label: 'Pending',
            accent: AppColors.warning,
            onTap: onModeration,
          ),
          const SizedBox(width: 8),
          StatSummaryTile(
            icon: Icons.check_circle_rounded,
            value: '$approvedCount',
            label: 'Approved',
            accent: AppColors.success,
            onTap: onExplore,
          ),
          const SizedBox(width: 8),
          StatSummaryTile(
            icon: Icons.download_rounded,
            value: '$totalDownloads',
            label: 'Downloads',
            accent: AppColors.primary,
          ),
        ],
      );
    }

    return Row(
      children: [
        StatSummaryTile(
          icon: Icons.library_books_rounded,
          value: '$approvedCount',
          label: 'Library',
          accent: AppColors.primary,
          onTap: onExplore,
        ),
        const SizedBox(width: 8),
        StatSummaryTile(
          icon: Icons.folder_shared_rounded,
          value: '$myUploadsCount',
          label: 'My Uploads',
          accent: const Color(0xFF0284C7),
          onTap: onMyUploads,
        ),
        const SizedBox(width: 8),
        StatSummaryTile(
          icon: Icons.bookmark_rounded,
          value: '$savedCount',
          label: 'Saved',
          accent: AppColors.teal,
          onTap: onSaved,
        ),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.approvedDocs,
    required this.onSelectCategory,
  });

  final List<StudyDocument> approvedDocs;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context)
        .scale(1.0)
        .clamp(1.0, 1.4);
    final crossAxisCount = width >= 540 ? 3 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: StudyCategories.items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 62 * textScale,
      ),
      itemBuilder: (context, index) {
        final item = StudyCategories.items[index];
        final count = approvedDocs
            .where((d) => StudyCategories.matches(d.category, item.id))
            .length;
        return Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: palette.border),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              onTap: () => onSelectCategory(item.id),
              borderRadius: BorderRadius.circular(13),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: palette.isDark
                            ? item.foreground.withValues(alpha: 0.16)
                            : item.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.icon, color: item.foreground, size: 19),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.style(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: palette.ink,
                            ),
                          ),
                          Text(
                            '$count ${count == 1 ? 'item' : 'items'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.style(
                              fontSize: 11,
                              color: palette.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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
}
