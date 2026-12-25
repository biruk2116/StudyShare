import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../document_demo.dart';
import '../widgets/common_states.dart';
import '../widgets/resource_badges.dart';
import '../widgets/resource_card.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.user,
    required this.documents,
    required this.departmentCount,
    required this.savedCount,
    required this.unreadNotificationsCount,
    required this.onOpenMyUploads,
    required this.onOpenModeration,
    required this.onOpenManageDepartments,
    required this.onOpenSaved,
    required this.onOpenNotifications,
    required this.onShowInfo,
    required this.onLogout,
    required this.onBack,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final int departmentCount;
  final int savedCount;
  final int unreadNotificationsCount;
  final VoidCallback onOpenMyUploads;
  final VoidCallback onOpenModeration;
  final VoidCallback onOpenManageDepartments;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenNotifications;
  final void Function(String title, String message) onShowInfo;
  final VoidCallback onLogout;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final themeController = context.watch<ThemeController>();
    final myDocs = documents.where((d) => d.ownerId == user.id).toList();
    final downloadsReceived = myDocs.fold<int>(
      0,
      (sum, d) => sum + d.downloadCount,
    );
    final pendingCount = documents
        .where((d) => d.status == ReviewStatus.pending)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        PageTopBar(
          title: 'Profile',
          onBack: onBack,
          trailing: IconButton(
            onPressed: onOpenNotifications,
            tooltip: 'Notifications',
            icon: Icon(
              Icons.notifications_outlined,
              color: palette.ink,
              size: 21,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: palette.primarySoft,
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: AppTypography.style(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: palette.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: AppTypography.style(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: AppTypography.style(
                  fontSize: 12.5,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 8),
              InfoBadge(
                text: user.role.name.toUpperCase(),
                icon: Icons.verified_user_outlined,
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: palette.border),
              const SizedBox(height: 12),
              Row(
                children: [
                  _ProfileStat(value: '${myDocs.length}', label: 'Uploads'),
                  _ProfileStat(value: '$downloadsReceived', label: 'Downloads'),
                  _ProfileStat(value: '$savedCount', label: 'Saved'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Academic Information',
          style: AppTypography.style(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              _AcademicInfoTile(
                icon: Icons.location_city_outlined,
                label: 'University',
                value: user.university,
              ),
              Divider(height: 1, indent: 48, color: palette.border),
              _AcademicInfoTile(
                icon: Icons.account_balance_outlined,
                label: 'Department',
                value: user.department,
              ),
              if (user.role == UserRole.student) ...[
                Divider(height: 1, indent: 48, color: palette.border),
                _AcademicInfoTile(
                  icon: Icons.school_outlined,
                  label: 'Academic Year & Semester',
                  value: '${user.year} • ${user.semester}',
                ),
                Divider(height: 1, indent: 48, color: palette.border),
                _AcademicInfoTile(
                  icon: Icons.badge_outlined,
                  label: 'Student ID',
                  value: user.id,
                ),
              ],
              Divider(height: 1, indent: 48, color: palette.border),
              _AcademicInfoTile(
                icon: Icons.verified_user_outlined,
                label: 'Account Role',
                value:
                    '${user.role.name[0].toUpperCase()}${user.role.name.substring(1)}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Appearance',
          style: AppTypography.style(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              _ThemeOptionButton(
                label: 'Light',
                icon: Icons.light_mode_outlined,
                selected: themeController.mode == ThemeMode.light,
                onTap: () => themeController.setMode(ThemeMode.light),
              ),
              const SizedBox(width: 4),
              _ThemeOptionButton(
                label: 'Dark',
                icon: Icons.dark_mode_outlined,
                selected: themeController.mode == ThemeMode.dark,
                onTap: () => themeController.setMode(ThemeMode.dark),
              ),
              const SizedBox(width: 4),
              _ThemeOptionButton(
                label: 'System',
                icon: Icons.settings_suggest_outlined,
                selected: themeController.mode == ThemeMode.system,
                onTap: () => themeController.setMode(ThemeMode.system),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Workspace & Account',
          style: AppTypography.style(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 8),
        if (user.role == UserRole.admin) ...[
          _ProfileActionTile(
            icon: Icons.fact_check_outlined,
            title: 'Review Queue',
            subtitle: '$pendingCount pending submissions',
            badgeCount: pendingCount,
            onTap: onOpenModeration,
          ),
          _ProfileActionTile(
            icon: Icons.account_balance_outlined,
            title: 'Manage Departments',
            subtitle: '$departmentCount active departments',
            onTap: onOpenManageDepartments,
          ),
        ],
        _ProfileActionTile(
          icon: Icons.folder_copy_outlined,
          title: 'My Uploads',
          subtitle: '${myDocs.length} submitted materials',
          onTap: onOpenMyUploads,
        ),
        _ProfileActionTile(
          icon: Icons.bookmark_outline_rounded,
          title: 'Saved Library',
          subtitle: '$savedCount bookmarked resources',
          onTap: onOpenSaved,
        ),
        _ProfileActionTile(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          subtitle: 'Status updates & review alerts',
          badgeCount: unreadNotificationsCount,
          onTap: onOpenNotifications,
        ),
        _ProfileActionTile(
          icon: Icons.settings_outlined,
          title: 'Account Settings',
          subtitle: 'Storage & local preferences',
          onTap: () => onShowInfo(
            'Account Settings',
            'Your session, bookmarks, theme preference, and submitted resources are stored securely on this device.',
          ),
        ),
        _ProfileActionTile(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          subtitle: 'Academic guidelines & admin help',
          onTap: () => onShowInfo(
            'Help & Support',
            'Contact your university StudyShare administrator for account verification, course categorization, or review inquiries.',
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 46,
          child: OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: Text(
              'Sign Out',
              style: AppTypography.style(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.errorBg.withValues(
                alpha: palette.isDark ? 0.16 : 0.55,
              ),
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.35)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out of StudyShare?'),
        content: const Text(
          'You can sign back in anytime with your university credentials.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onLogout();
    }
  }
}

class MyUploadsView extends StatefulWidget {
  const MyUploadsView({
    super.key,
    required this.user,
    required this.documents,
    required this.savedIds,
    required this.likedIds,
    required this.downloadedIds,
    required this.onBack,
    required this.onOpenUpload,
    required this.onOpenDocument,
    required this.onToggleSave,
    required this.onToggleLike,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final Set<String> savedIds;
  final Set<String> likedIds;
  final Set<String> downloadedIds;
  final VoidCallback onBack;
  final VoidCallback onOpenUpload;
  final ValueChanged<StudyDocument> onOpenDocument;
  final ValueChanged<StudyDocument> onToggleSave;
  final ValueChanged<StudyDocument> onToggleLike;

  @override
  State<MyUploadsView> createState() => _MyUploadsViewState();
}

class _MyUploadsViewState extends State<MyUploadsView> {
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final mine =
        widget.documents.where((doc) => doc.ownerId == widget.user.id).toList()
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

    final filtered = mine
        .where(
          (doc) =>
              _statusFilter == 'All' ||
              doc.status.name.toLowerCase() == _statusFilter.toLowerCase(),
        )
        .toList();

    return Column(
      children: [
        PageTopBar(
          title: 'My Uploads',
          subtitle: 'Track review status & manage submissions',
          onBack: widget.onBack,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                children: [
                  StatSummaryTile(
                    icon: Icons.cloud_upload_rounded,
                    value: '${mine.length}',
                    label: 'Total',
                    accent: palette.primary,
                  ),
                  const SizedBox(width: 8),
                  StatSummaryTile(
                    icon: Icons.check_circle_rounded,
                    value:
                        '${mine.where((d) => d.status == ReviewStatus.approved).length}',
                    label: 'Approved',
                    accent: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  StatSummaryTile(
                    icon: Icons.schedule_rounded,
                    value:
                        '${mine.where((d) => d.status == ReviewStatus.pending).length}',
                    label: 'Pending',
                    accent: AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Pending', 'Approved', 'Rejected']
                      .map(
                        (status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              status,
                              style: AppTypography.style(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _statusFilter == status
                                    ? Colors.white
                                    : palette.ink,
                              ),
                            ),
                            selected: _statusFilter == status,
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                            selectedColor: palette.primary,
                            backgroundColor: palette.card,
                            side: BorderSide(
                              color: _statusFilter == status
                                  ? palette.primary
                                  : palette.border,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                EmptyStateCard(
                  icon: Icons.cloud_upload_outlined,
                  title:
                      'No ${_statusFilter == 'All' ? '' : '${_statusFilter.toLowerCase()} '}uploads yet',
                  message: canUpload(widget.user)
                      ? 'Share lecture notes, past exams, or assignments to help fellow students.'
                      : 'Resources submitted under your account will appear here.',
                  actionLabel: canUpload(widget.user)
                      ? 'Upload Resource'
                      : null,
                  onAction: canUpload(widget.user) ? widget.onOpenUpload : null,
                )
              else
                ...filtered.map(
                  (doc) => ResourceCard(
                    document: doc,
                    isSaved: widget.savedIds.contains(doc.id),
                    isLiked: widget.likedIds.contains(doc.id),
                    isDownloaded: widget.downloadedIds.contains(doc.id),
                    showStatus: true,
                    showRejectionReason: true,
                    onTap: () => widget.onOpenDocument(doc),
                    onToggleSave: () => widget.onToggleSave(doc),
                    onToggleLike: () => widget.onToggleLike(doc),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ModerationQueueView extends StatelessWidget {
  const ModerationQueueView({
    super.key,
    required this.user,
    required this.documents,
    required this.reviewingIds,
    required this.onBack,
    required this.onOpenDocument,
    required this.onAdminReview,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final Set<String> reviewingIds;
  final VoidCallback onBack;
  final ValueChanged<StudyDocument> onOpenDocument;
  final void Function(StudyDocument doc, String action) onAdminReview;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final pending =
        documents.where((d) => d.status == ReviewStatus.pending).toList()
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

    return Column(
      children: [
        PageTopBar(
          title: 'Review Queue',
          subtitle: '${pending.length} pending submissions',
          onBack: onBack,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (pending.isEmpty)
                const EmptyStateCard(
                  icon: Icons.verified_rounded,
                  title: 'All Caught Up',
                  message: 'There are no pending documents to review.',
                )
              else
                ...pending.map((doc) {
                  final busy = reviewingIds.contains(doc.id);
                  return Column(
                    children: [
                      ResourceCard(
                        document: doc,
                        showStatus: true,
                        onTap: () => onOpenDocument(doc),
                        onAdminReview: busy
                            ? null
                            : (action) => onAdminReview(doc, action),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => onAdminReview(doc, 'reject'),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                                label: Text(
                                  'Reject',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.style(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.error,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: AppColors.error.withValues(
                                      alpha: 0.4,
                                    ),
                                  ),
                                  backgroundColor: palette.card,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => onAdminReview(doc, 'approve'),
                                icon: busy
                                    ? const SizedBox.square(
                                        dimension: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded, size: 18),
                                label: const Text(
                                  'Approve',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}

class DocumentDetailsView extends StatefulWidget {
  const DocumentDetailsView({
    super.key,
    required this.user,
    required this.document,
    required this.isSaved,
    required this.isLiked,
    required this.isDownloaded,
    required this.onBack,
    required this.onToggleSave,
    required this.onToggleLike,
    required this.onDownload,
    required this.onDelete,
    required this.onAdminReview,
    required this.onMessage,
  });

  final DemoUser user;
  final StudyDocument document;
  final bool isSaved;
  final bool isLiked;
  final bool isDownloaded;
  final VoidCallback onBack;
  final VoidCallback onToggleSave;
  final VoidCallback onToggleLike;
  final Future<void> Function() onDownload;
  final Future<void> Function() onDelete;
  final Future<void> Function(String action) onAdminReview;
  final ValueChanged<String> onMessage;

  @override
  State<DocumentDetailsView> createState() => _DocumentDetailsViewState();
}

class _DocumentDetailsViewState extends State<DocumentDetailsView> {
  bool _downloading = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final doc = widget.document;
    if (!canAccess(widget.user, doc)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMessage(
          'Access denied: this resource belongs to another department.',
        );
        widget.onBack();
      });
      return const Center(
        child: Text('Access denied: department restriction.'),
      );
    }

    final fileStyle = FileTypeStyle.fromFileName(doc.fileName);
    final canDownload =
        doc.status == ReviewStatus.approved || canManage(widget.user, doc);

    return Column(
      children: [
        PageTopBar(
          title: 'Resource Details',
          onBack: widget.onBack,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: widget.onToggleSave,
                tooltip: widget.isSaved ? 'Remove bookmark' : 'Bookmark',
                icon: Icon(
                  widget.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: widget.isSaved ? palette.primary : palette.ink,
                ),
              ),
              IconButton(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text:
                          '${doc.title} (${doc.course} • ${doc.department}) — Shared on StudyShare',
                    ),
                  );
                  widget.onMessage('Resource details copied to clipboard.');
                },
                tooltip: 'Share',
                icon: Icon(Icons.share_outlined, color: palette.ink),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  children: [
                    FileTypeAvatar(fileName: doc.fileName, size: 52),
                    const SizedBox(height: 10),
                    Text(
                      doc.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.style(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        InfoBadge(
                          text:
                              '${fileStyle.label} • ${formatFileSize(doc.fileSize)}',
                          foreground: fileStyle.foreground,
                          background: palette.isDark
                              ? fileStyle.foreground.withValues(alpha: 0.16)
                              : fileStyle.background,
                        ),
                        InfoBadge(text: doc.category),
                        StatusPill(status: doc.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: palette.border),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _DetailMetric(
                          icon: Icons.download_rounded,
                          value: '${doc.downloadCount}',
                          label: 'Downloads',
                        ),
                        _DetailMetric(
                          icon: widget.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          value: '${doc.likeCount}',
                          label: 'Likes',
                          color: widget.isLiked ? AppColors.pdfFg : palette.ink,
                          onTap: widget.onToggleLike,
                        ),
                        _DetailMetric(
                          icon: widget.isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          value: widget.isSaved ? 'Saved' : 'Save',
                          label: 'Bookmark',
                          color: widget.isSaved ? palette.primary : palette.ink,
                          onTap: widget.onToggleSave,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (doc.status == ReviewStatus.rejected &&
                  doc.reason.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg.withValues(
                      alpha: palette.isDark ? 0.22 : 1.0,
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 19,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Rejection reason: ${doc.reason}',
                          style: AppTypography.style(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openPreviewSheet(context, doc),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('Preview'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: canDownload && !_downloading
                          ? () async {
                              setState(() => _downloading = true);
                              try {
                                await widget.onDownload();
                              } finally {
                                if (mounted) {
                                  setState(() => _downloading = false);
                                }
                              }
                            }
                          : null,
                      icon: _downloading
                          ? const SizedBox.square(
                              dimension: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              widget.isDownloaded
                                  ? Icons.download_done_rounded
                                  : Icons.download_rounded,
                              size: 19,
                            ),
                      label: Text(
                        _downloading
                            ? 'Downloading…'
                            : widget.isDownloaded
                            ? 'Download Again'
                            : doc.status == ReviewStatus.approved
                            ? 'Download'
                            : 'Pending Approval',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  children: [
                    _MetaRow(
                      icon: Icons.school_outlined,
                      label: 'Course / Subject',
                      value: doc.course,
                    ),
                    Divider(height: 1, indent: 44, color: palette.border),
                    _MetaRow(
                      icon: Icons.location_city_outlined,
                      label: 'University',
                      value: doc.university,
                    ),
                    Divider(height: 1, indent: 44, color: palette.border),
                    _MetaRow(
                      icon: Icons.account_balance_outlined,
                      label: 'Department',
                      value: doc.department,
                    ),
                    Divider(height: 1, indent: 44, color: palette.border),
                    _MetaRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Year & Semester',
                      value: '${doc.year} • ${doc.semester}',
                    ),
                    Divider(height: 1, indent: 44, color: palette.border),
                    _MetaRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Uploaded by',
                      value: '${doc.ownerName} (${doc.ownerId})',
                    ),
                    Divider(height: 1, indent: 44, color: palette.border),
                    _MetaRow(
                      icon: Icons.schedule_rounded,
                      label: 'Uploaded',
                      value: formatShortDate(doc.uploadedAt),
                    ),
                    Divider(height: 1, indent: 44, color: palette.border),
                    _MetaRow(
                      icon: Icons.attach_file_rounded,
                      label: 'File Name',
                      value: doc.fileName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: AppTypography.style(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      doc.description.isEmpty
                          ? 'No additional description provided by the contributor.'
                          : doc.description,
                      style: AppTypography.style(
                        fontSize: 13,
                        height: 1.48,
                        color: palette.slate,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.user.role == UserRole.admin &&
                  doc.status == ReviewStatus.pending) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => widget.onAdminReview('reject'),
                        icon: const Icon(
                          Icons.cancel_outlined,
                          color: AppColors.error,
                          size: 18,
                        ),
                        label: Text(
                          'Reject',
                          style: AppTypography.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.error,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => widget.onAdminReview('approve'),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Approve'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (canManage(widget.user, doc)) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 18,
                  ),
                  label: Text(
                    'Delete Resource',
                    style: AppTypography.style(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete resource?'),
        content: Text(
          'Are you sure you want to remove “${widget.document.title}” from StudyShare?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onDelete();
    }
  }

  void _openPreviewSheet(BuildContext context, StudyDocument doc) {
    final palette = AppPalette.of(context);
    final fileStyle = FileTypeStyle.fromFileName(doc.fileName);
    final readableText = doc.extractReadableText();
    final storedBytes = doc.decodeFileBytes();
    final canDownload =
        doc.status == ReviewStatus.approved || canManage(widget.user, doc);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.card,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          children: [
            Row(
              children: [
                FileTypeAvatar(fileName: doc.fileName, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Document Preview',
                        style: AppTypography.style(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      Text(
                        '${doc.fileName} • ${formatFileSize(doc.fileSize)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.style(
                          fontSize: 12,
                          color: palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close preview',
                  onPressed: () => Navigator.pop(sheetContext),
                  icon: Icon(Icons.close_rounded, color: palette.slate),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      InfoBadge(
                        text: storedBytes != null
                            ? 'Verified ${fileStyle.label} (${formatFileSize(storedBytes.length)})'
                            : '${fileStyle.label} Metadata & Outline',
                        foreground: fileStyle.foreground,
                        background: palette.isDark
                            ? fileStyle.foreground.withValues(alpha: 0.16)
                            : fileStyle.background,
                      ),
                      InfoBadge(text: doc.course),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (readableText != null)
                    SelectableText(
                      readableText,
                      style: AppTypography.style(
                        fontSize: 13,
                        height: 1.55,
                        color: palette.ink,
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${fileStyle.label} binary files cannot be rendered page-by-page inside this viewer.',
                          style: AppTypography.style(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          doc.description.isNotEmpty
                              ? doc.description
                              : 'Download the file to open it in a dedicated ${fileStyle.label} reader.',
                          style: AppTypography.style(
                            fontSize: 12.5,
                            height: 1.45,
                            color: palette.slate,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (canDownload) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  widget.onDownload();
                },
                icon: const Icon(Icons.download_rounded, size: 19),
                label: Text(
                  storedBytes != null
                      ? 'Download ${fileStyle.label} Copy'
                      : 'Export Study Summary',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NotificationsView extends StatefulWidget {
  const NotificationsView({
    super.key,
    required this.user,
    required this.documents,
    required this.onBack,
    required this.onMarkedRead,
    required this.onOpenDocument,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final VoidCallback onBack;
  final VoidCallback onMarkedRead;
  final ValueChanged<StudyDocument> onOpenDocument;

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  String _filter = 'All';
  late Future<Set<String>> _readIdsFuture;

  @override
  void initState() {
    super.initState();
    _readIdsFuture = DocumentDemo.instance.readNotificationIds();
  }

  List<_DocumentNotice> _buildNotices() {
    final relevant = widget.user.role == UserRole.admin
        ? widget.documents
              .where((d) => d.status == ReviewStatus.pending)
              .toList()
        : widget.documents.where((d) => d.ownerId == widget.user.id).toList();
    relevant.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return relevant
        .map(
          (doc) => _DocumentNotice(
            id: '${doc.id}:${doc.status.name}',
            document: doc,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final allNotices = _buildNotices();

    return Column(
      children: [
        PageTopBar(
          title: 'Notifications',
          subtitle: widget.user.role == UserRole.admin
              ? 'Pending submission alerts'
              : 'Updates on your uploaded materials',
          onBack: widget.onBack,
        ),
        Expanded(
          child: FutureBuilder<Set<String>>(
            future: _readIdsFuture,
            builder: (context, snapshot) {
              final read = snapshot.data ?? <String>{};
              final notices = allNotices
                  .where(
                    (notice) =>
                        _filter == 'All' ||
                        (_filter == 'Read'
                            ? read.contains(notice.id)
                            : !read.contains(notice.id)),
                  )
                  .toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: ['All', 'Unread', 'Read'].map((label) {
                          final selected = _filter == label;
                          return ChoiceChip(
                            label: Text(
                              label,
                              style: AppTypography.style(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : palette.ink,
                              ),
                            ),
                            selected: selected,
                            onSelected: (_) => setState(() => _filter = label),
                            selectedColor: palette.primary,
                            backgroundColor: palette.card,
                            side: BorderSide(
                              color: selected
                                  ? palette.primary
                                  : palette.border,
                            ),
                          );
                        }).toList(),
                      ),
                      if (allNotices.isNotEmpty)
                        TextButton(
                          onPressed: () async {
                            await DocumentDemo.instance.markNotificationsRead(
                              allNotices.map((n) => n.id),
                            );
                            if (mounted) {
                              setState(
                                () => _readIdsFuture = DocumentDemo.instance
                                    .readNotificationIds(),
                              );
                              widget.onMarkedRead();
                            }
                          },
                          child: const Text('Mark all read'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (notices.isEmpty)
                    EmptyStateCard(
                      icon: Icons.notifications_none_rounded,
                      title:
                          'No ${_filter == 'All' ? '' : '${_filter.toLowerCase()} '}notifications',
                      message: widget.user.role == UserRole.admin
                          ? 'New student submissions awaiting moderation will appear here.'
                          : 'Status updates for your submitted academic resources will show up here.',
                    )
                  else
                    ...notices.map((notice) {
                      final doc = notice.document;
                      final isRead = read.contains(notice.id);
                      final (icon, color, message) = switch (doc.status) {
                        ReviewStatus.approved => (
                          Icons.check_circle_rounded,
                          AppColors.success,
                          'Your upload “${doc.title}” has been approved and is live in the library.',
                        ),
                        ReviewStatus.pending => (
                          Icons.schedule_rounded,
                          AppColors.warning,
                          widget.user.role == UserRole.admin
                              ? '${doc.ownerName} submitted “${doc.title}” for review.'
                              : 'Your upload “${doc.title}” is pending moderation review.',
                        ),
                        ReviewStatus.rejected => (
                          Icons.cancel_rounded,
                          AppColors.error,
                          'Your upload “${doc.title}” was rejected.${doc.reason.isNotEmpty ? ' Reason: ${doc.reason}' : ''}',
                        ),
                      };

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: isRead
                              ? palette.card
                              : palette.primarySoft.withValues(
                                  alpha: palette.isDark ? 0.45 : 0.7,
                                ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isRead
                                  ? palette.border
                                  : palette.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(icon, color: color, size: 20),
                            ),
                            title: Text(
                              message,
                              style: AppTypography.style(
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: isRead
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                color: palette.ink,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${doc.course} • ${formatRelativeTime(doc.uploadedAt)}',
                                style: AppTypography.style(
                                  fontSize: 11.5,
                                  color: palette.muted,
                                ),
                              ),
                            ),
                            trailing: !isRead
                                ? CircleAvatar(
                                    radius: 4.5,
                                    backgroundColor: palette.primary,
                                  )
                                : null,
                            onTap: () async {
                              await DocumentDemo.instance.markNotificationsRead(
                                [notice.id],
                              );
                              if (mounted) {
                                setState(
                                  () => _readIdsFuture = DocumentDemo.instance
                                      .readNotificationIds(),
                                );
                                widget.onMarkedRead();
                                widget.onOpenDocument(doc);
                              }
                            },
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DocumentNotice {
  const _DocumentNotice({required this.id, required this.document});
  final String id;
  final StudyDocument document;
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.style(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(fontSize: 11.5, color: palette.muted),
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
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
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected ? Colors.white : palette.slate,
                ),
                const SizedBox(width: 4),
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

class _AcademicInfoTile extends StatelessWidget {
  const _AcademicInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return ListTile(
      leading: Icon(icon, size: 19, color: palette.primary),
      title: Text(
        label,
        style: AppTypography.style(fontSize: 11.5, color: palette.muted),
      ),
      subtitle: Text(
        value,
        style: AppTypography.style(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: palette.ink,
        ),
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: palette.primary, size: 19),
          ),
          title: Text(
            title,
            style: AppTypography.style(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(fontSize: 11.5, color: palette.muted),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badgeCount > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: palette.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTypography.style(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Icon(Icons.chevron_right_rounded, color: palette.muted),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
    required this.icon,
    required this.value,
    required this.label,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final resolvedColor = color ?? palette.ink;
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Icon(icon, size: 19, color: resolvedColor),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: resolvedColor,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(fontSize: 11, color: palette.muted),
          ),
        ],
      ),
    );
    return Expanded(
      child: onTap == null
          ? child
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
              child: child,
            ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 17, color: palette.primary),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTypography.style(fontSize: 12.5, color: palette.slate),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ManageDepartmentsView extends StatefulWidget {
  const ManageDepartmentsView({
    super.key,
    required this.user,
    required this.departments,
    required this.documents,
    required this.onBack,
    required this.onChanged,
    required this.onMessage,
  });

  final DemoUser user;
  final List<String> departments;
  final List<StudyDocument> documents;
  final VoidCallback onBack;
  final Future<void> Function() onChanged;
  final ValueChanged<String> onMessage;

  @override
  State<ManageDepartmentsView> createState() => _ManageDepartmentsViewState();
}

class _ManageDepartmentsViewState extends State<ManageDepartmentsView> {
  final _nameController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addDepartment() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      widget.onMessage('Enter a valid department name.');
      return;
    }
    setState(() => _busy = true);
    try {
      await DocumentDemo.instance.addDepartment(widget.user, name);
      _nameController.clear();
      await widget.onChanged();
      widget.onMessage('Added “$name” department.');
    } catch (error) {
      widget.onMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeDepartment(String name) async {
    setState(() => _busy = true);
    try {
      await DocumentDemo.instance.removeDepartment(widget.user, name);
      await widget.onChanged();
      widget.onMessage('Removed “$name” department.');
    } catch (error) {
      widget.onMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    if (!canReview(widget.user)) {
      return const Center(
        child: Text('Only administrators can manage departments.'),
      );
    }

    return Column(
      children: [
        PageTopBar(
          title: 'Manage Departments',
          subtitle: '${widget.departments.length} active departments',
          onBack: widget.onBack,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Department',
                      style: AppTypography.style(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            enabled: !_busy,
                            style: AppTypography.style(
                              fontSize: 13.5,
                              color: palette.ink,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'e.g., Data Science',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _busy ? null : _addDepartment,
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...widget.departments.map((dept) {
                final count = widget.documents
                    .where((d) => d.department == dept)
                    .length;
                final pendingCount = widget.documents
                    .where(
                      (d) =>
                          d.department == dept &&
                          d.status == ReviewStatus.pending,
                    )
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: palette.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                      side: BorderSide(color: palette.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: palette.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.account_balance_outlined,
                          size: 19,
                          color: palette.primary,
                        ),
                      ),
                      title: Text(
                        dept,
                        style: AppTypography.style(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      subtitle: Text(
                        pendingCount > 0
                            ? '$count resources • $pendingCount pending'
                            : '$count resources',
                        style: AppTypography.style(
                          fontSize: 11.5,
                          color: palette.muted,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove $dept',
                        onPressed: _busy || count > 0
                            ? null
                            : () => _removeDepartment(dept),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: count > 0 ? palette.muted : AppColors.error,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
