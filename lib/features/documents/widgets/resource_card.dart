import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../document_demo.dart';
import 'resource_badges.dart';

class ResourceCard extends StatelessWidget {
  const ResourceCard({
    super.key,
    required this.document,
    required this.onTap,
    this.isSaved = false,
    this.isLiked = false,
    this.isDownloaded = false,
    this.showStatus = false,
    this.showRejectionReason = false,
    this.onToggleSave,
    this.onToggleLike,
    this.onAdminReview,
  });

  final StudyDocument document;
  final VoidCallback onTap;
  final bool isSaved;
  final bool isLiked;
  final bool isDownloaded;
  final bool showStatus;
  final bool showRejectionReason;
  final VoidCallback? onToggleSave;
  final VoidCallback? onToggleLike;
  final void Function(String action)? onAdminReview;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final categoryMeta = StudyCategories.metaFor(document.category);
    final fileStyle = FileTypeStyle.fromFileName(document.fileName);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        border: Border.all(color: palette.border),
        boxShadow: palette.isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FileTypeAvatar(fileName: document.fileName, size: 44),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              InfoBadge(
                                text: document.category,
                                foreground: categoryMeta.foreground,
                                background: palette.isDark
                                    ? categoryMeta.foreground.withValues(
                                        alpha: 0.16,
                                      )
                                    : categoryMeta.background,
                              ),
                              InfoBadge(
                                text:
                                    '${fileStyle.label} • ${formatFileSize(document.fileSize)}',
                                foreground: palette.slate,
                                background: palette.chipBg,
                              ),
                              if (showStatus ||
                                  document.status != ReviewStatus.approved)
                                StatusPill(status: document.status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            document.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.style(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              height: 1.28,
                              color: palette.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onAdminReview != null &&
                        document.status == ReviewStatus.pending)
                      PopupMenuButton<String>(
                        tooltip: 'Review submission',
                        onSelected: onAdminReview,
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'approve',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 18,
                                  color: AppColors.success,
                                ),
                                SizedBox(width: 8),
                                Text('Approve'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'reject',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.cancel_outlined,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                                SizedBox(width: 8),
                                Text('Reject'),
                              ],
                            ),
                          ),
                        ],
                      )
                    else if (onToggleSave != null)
                      IconButton(
                        onPressed: onToggleSave,
                        tooltip: isSaved
                            ? 'Remove from Saved'
                            : 'Save resource',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: isSaved ? palette.primary : palette.muted,
                          size: 21,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _MetaItem(
                      icon: Icons.school_outlined,
                      text: document.course,
                      emphasize: true,
                    ),
                    _MetaItem(
                      icon: Icons.account_balance_outlined,
                      text: '${document.department} • ${document.year}',
                    ),
                  ],
                ),
                if (showRejectionReason &&
                    document.status == ReviewStatus.rejected &&
                    document.reason.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorBg.withValues(
                        alpha: palette.isDark ? 0.2 : 0.75,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Rejection note: ${document.reason}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.style(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 9),
                Divider(height: 1, color: palette.border),
                const SizedBox(height: 8),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: palette.primarySoft,
                      child: Text(
                        document.ownerName.isEmpty
                            ? '?'
                            : document.ownerName[0].toUpperCase(),
                        style: AppTypography.style(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: palette.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${document.ownerName} • ${formatRelativeTime(document.uploadedAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.style(
                          fontSize: 11.5,
                          color: palette.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _MetricPill(
                      icon: isDownloaded
                          ? Icons.download_done_rounded
                          : Icons.download_rounded,
                      count: document.downloadCount,
                      active: isDownloaded,
                    ),
                    const SizedBox(width: 6),
                    _MetricPill(
                      icon: isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      count: document.likeCount,
                      active: isLiked,
                      activeColor: AppColors.pdfFg,
                      onTap: onToggleLike,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CompactResourceCard extends StatelessWidget {
  const CompactResourceCard({
    super.key,
    required this.document,
    required this.onTap,
    this.isSaved = false,
    this.isLiked = false,
    this.onToggleSave,
    this.onToggleLike,
    this.highlightBadge,
  });

  final StudyDocument document;
  final VoidCallback onTap;
  final bool isSaved;
  final bool isLiked;
  final VoidCallback? onToggleSave;
  final VoidCallback? onToggleLike;
  final String? highlightBadge;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final categoryMeta = StudyCategories.metaFor(document.category);
    final fileStyle = FileTypeStyle.fromFileName(document.fileName);

    return Container(
      width: 242,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        border: Border.all(color: palette.border),
        boxShadow: palette.isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FileTypeAvatar(fileName: document.fileName, size: 38),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InfoBadge(
                            text: highlightBadge ?? document.category,
                            foreground: categoryMeta.foreground,
                            background: palette.isDark
                                ? categoryMeta.foreground.withValues(
                                    alpha: 0.16,
                                  )
                                : categoryMeta.background,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${fileStyle.label} • ${formatFileSize(document.fileSize)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.style(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onToggleSave != null)
                      IconButton(
                        onPressed: onToggleSave,
                        tooltip: isSaved ? 'Unsave' : 'Save',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: isSaved ? palette.primary : palette.muted,
                          size: 19,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  document.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  document.course,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${document.department} • ${document.year}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 11,
                    color: palette.muted,
                  ),
                ),
                const Spacer(),
                Divider(height: 1, color: palette.border),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        document.ownerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.style(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: palette.slate,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _MetricPill(
                      icon: Icons.download_rounded,
                      count: document.downloadCount,
                    ),
                    const SizedBox(width: 4),
                    _MetricPill(
                      icon: isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      count: document.likeCount,
                      active: isLiked,
                      activeColor: AppColors.pdfFg,
                      onTap: onToggleLike,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
    this.emphasize = false,
  });

  final IconData icon;
  final String text;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: emphasize ? palette.primary : palette.muted,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(
              fontSize: 12,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
              color: emphasize ? palette.ink : palette.slate,
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.count,
    this.active = false,
    this.activeColor,
    this.onTap,
  });

  final IconData icon;
  final int count;
  final bool active;
  final Color? activeColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final resolvedActive = activeColor ?? palette.primary;
    final fg = active ? resolvedActive : palette.slate;
    final bg = active ? resolvedActive.withValues(alpha: 0.12) : palette.chipBg;

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 3),
          Text(
            '$count',
            style: AppTypography.style(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: content,
    );
  }
}
