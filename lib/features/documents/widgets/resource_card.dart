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
    final categoryMeta = StudyCategories.metaFor(document.category);
    final fileStyle = FileTypeStyle.fromFileName(document.fileName);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FileTypeAvatar(fileName: document.fileName, size: 46),
                    const SizedBox(width: 12),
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
                                background: categoryMeta.background,
                              ),
                              InfoBadge(
                                text:
                                    '${fileStyle.label} • ${formatFileSize(document.fileSize)}',
                                foreground: AppColors.slate,
                                background: const Color(0xFFF3F2F8),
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
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.28,
                              color: AppColors.navy,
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
                        tooltip: isSaved ? 'Remove from Saved' : 'Save resource',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        icon: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: isSaved ? AppColors.purple : AppColors.muted,
                          size: 22,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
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
                      color: AppColors.errorBg.withValues(alpha: 0.7),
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
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 9),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: AppColors.surfaceTint,
                      child: Text(
                        document.ownerName.isEmpty
                            ? '?'
                            : document.ownerName[0].toUpperCase(),
                        style: AppTypography.style(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.purple,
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
                          fontSize: 12,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _MetricPill(
                      icon: isDownloaded
                          ? Icons.download_done_rounded
                          : Icons.download_rounded,
                      count: document.downloadCount,
                      active: isDownloaded,
                    ),
                    const SizedBox(width: 8),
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
    final categoryMeta = StudyCategories.metaFor(document.category);
    final fileStyle = FileTypeStyle.fromFileName(document.fileName);

    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpace.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FileTypeAvatar(fileName: document.fileName, size: 40),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InfoBadge(
                            text: highlightBadge ?? document.category,
                            foreground: categoryMeta.foreground,
                            background: categoryMeta.background,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${fileStyle.label} • ${formatFileSize(document.fileSize)}',
                            style: AppTypography.style(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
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
                          color: isSaved ? AppColors.purple : AppColors.muted,
                          size: 20,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  document.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  document.course,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.purple,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${document.department} • ${document.year}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
                const Spacer(),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        document.ownerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.style(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slate,
                        ),
                      ),
                    ),
                    _MetricPill(
                      icon: Icons.download_rounded,
                      count: document.downloadCount,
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
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        size: 14,
        color: emphasize ? AppColors.purple : AppColors.muted,
      ),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.style(
            fontSize: 12.5,
            fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
            color: emphasize ? AppColors.navy : AppColors.slate,
          ),
        ),
      ),
    ],
  );
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.count,
    this.active = false,
    this.activeColor = AppColors.purple,
    this.onTap,
  });

  final IconData icon;
  final int count;
  final bool active;
  final Color activeColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? activeColor : AppColors.slate;
    final bg = active
        ? activeColor.withValues(alpha: 0.1)
        : const Color(0xFFF3F2F8);

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: AppTypography.style(
              fontSize: 11.5,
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
      borderRadius: BorderRadius.circular(20),
      child: content,
    );
  }
}
