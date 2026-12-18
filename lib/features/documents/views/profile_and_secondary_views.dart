import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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
    required this.savedCount,
    required this.unreadNotificationsCount,
    required this.onOpenMyUploads,
    required this.onOpenModeration,
    required this.onOpenSaved,
    required this.onOpenNotifications,
    required this.onShowInfo,
    required this.onLogout,
    required this.onBack,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final int savedCount;
  final int unreadNotificationsCount;
  final VoidCallback onOpenMyUploads;
  final VoidCallback onOpenModeration;
  final VoidCallback onOpenSaved;
  final VoidCallback onOpenNotifications;
  final void Function(String title, String message) onShowInfo;
  final VoidCallback onLogout;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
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
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppColors.navy,
              size: 22,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.surfaceTint,
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: AppTypography.style(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.purple,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: AppTypography.style(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                user.email,
                style: AppTypography.style(
                  fontSize: 13,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 10),
              InfoBadge(
                text: user.role.name.toUpperCase(),
                icon: Icons.verified_user_outlined,
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ProfileStat(
                    value: '${myDocs.length}',
                    label: 'Uploads',
                  ),
                  _ProfileStat(
                    value: '$downloadsReceived',
                    label: 'Downloads',
                  ),
                  _ProfileStat(
                    value: '$savedCount',
                    label: 'Saved',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Academic Details',
          style: AppTypography.style(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _AcademicInfoTile(
                icon: Icons.account_balance_outlined,
                label: 'Department',
                value: user.department,
              ),
              const Divider(height: 1, indent: 48, color: AppColors.border),
              _AcademicInfoTile(
                icon: Icons.school_outlined,
                label: 'Academic Year',
                value: user.year,
              ),
              const Divider(height: 1, indent: 48, color: AppColors.border),
              _AcademicInfoTile(
                icon: Icons.badge_outlined,
                label: 'Account Role',
                value:
                    '${user.role.name[0].toUpperCase()}${user.role.name.substring(1)}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Library & Workspace',
          style: AppTypography.style(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        if (user.role == UserRole.admin)
          _ProfileActionTile(
            icon: Icons.fact_check_outlined,
            title: 'Review Queue',
            subtitle: '$pendingCount pending student submissions',
            badgeCount: pendingCount,
            onTap: onOpenModeration,
          ),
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
          subtitle: 'Review status updates & alerts',
          badgeCount: unreadNotificationsCount,
          onTap: onOpenNotifications,
        ),
        _ProfileActionTile(
          icon: Icons.settings_outlined,
          title: 'Preferences',
          subtitle: 'Local storage & study profile info',
          onTap: () => onShowInfo(
            'Preferences',
            'Profile preferences and saved resources are stored securely on this device.',
          ),
        ),
        _ProfileActionTile(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          subtitle: 'Guidelines & administrator support',
          onTap: () => onShowInfo(
            'Help & Support',
            'Contact your university StudyShare administrator for account verification, course tags, or document review assistance.',
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: Text(
              'Sign Out',
              style: AppTypography.style(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.errorBg.withValues(alpha: 0.45),
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ],
    );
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
    final mine = widget.documents
        .where((doc) => doc.ownerId == widget.user.id)
        .toList()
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
                    accent: AppColors.purple,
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
              const SizedBox(height: 14),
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
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _statusFilter == status
                                    ? Colors.white
                                    : AppColors.navy,
                              ),
                            ),
                            selected: _statusFilter == status,
                            onSelected: (_) =>
                                setState(() => _statusFilter = status),
                            selectedColor: AppColors.purple,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _statusFilter == status
                                  ? AppColors.purple
                                  : AppColors.border,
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
                  title: 'No ${_statusFilter == 'All' ? '' : '${_statusFilter.toLowerCase()} '}uploads yet',
                  message: widget.user.role == UserRole.student
                      ? 'Share lecture notes, past exams, or assignments to help fellow students.'
                      : 'Resources submitted under your account will appear here.',
                  actionLabel: widget.user.role == UserRole.student
                      ? 'Upload Resource'
                      : null,
                  onAction: widget.user.role == UserRole.student
                      ? widget.onOpenUpload
                      : null,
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
    required this.onBack,
    required this.onOpenDocument,
    required this.onAdminReview,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final VoidCallback onBack;
  final ValueChanged<StudyDocument> onOpenDocument;
  final void Function(StudyDocument doc, String action) onAdminReview;

  @override
  Widget build(BuildContext context) {
    final pending = documents
        .where((d) => d.status == ReviewStatus.pending)
        .toList()
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

    return Column(
      children: [
        PageTopBar(
          title: 'Review Queue',
          subtitle: '${pending.length} pending student submissions',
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
                  message:
                      'There are no pending student document submissions to review right now.',
                )
              else
                ...pending.map(
                  (doc) => Column(
                    children: [
                      ResourceCard(
                        document: doc,
                        showStatus: true,
                        onTap: () => onOpenDocument(doc),
                        onAdminReview: (action) => onAdminReview(doc, action),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => onAdminReview(doc, 'reject'),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                                label: Text(
                                  'Reject',
                                  style: AppTypography.style(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.error,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: AppColors.error.withValues(alpha: 0.4),
                                  ),
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => onAdminReview(doc, 'approve'),
                                icon: const Icon(Icons.check_rounded, size: 18),
                                label: const Text('Approve'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
    final doc = widget.document;
    if (!canManage(widget.user, doc) && doc.status != ReviewStatus.approved) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onBack());
      return const Center(child: Text('Access denied'));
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
                  color: widget.isSaved ? AppColors.purple : AppColors.navy,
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
                icon: const Icon(Icons.share_outlined, color: AppColors.navy),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    FileTypeAvatar(fileName: doc.fileName, size: 60),
                    const SizedBox(height: 12),
                    Text(
                      doc.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.style(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        InfoBadge(
                          text:
                              '${fileStyle.label} • ${formatFileSize(doc.fileSize)}',
                          foreground: fileStyle.foreground,
                          background: fileStyle.background,
                        ),
                        InfoBadge(text: doc.category),
                        StatusPill(status: doc.status),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 12),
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
                          color: widget.isLiked
                              ? AppColors.pdfFg
                              : AppColors.navy,
                          onTap: widget.onToggleLike,
                        ),
                        _DetailMetric(
                          icon: widget.isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          value: widget.isSaved ? 'Saved' : 'Save',
                          label: 'Bookmark',
                          color: widget.isSaved
                              ? AppColors.purple
                              : AppColors.navy,
                          onTap: widget.onToggleSave,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (doc.status == ReviewStatus.rejected && doc.reason.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Rejection reason: ${doc.reason}',
                          style: AppTypography.style(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _MetaRow(
                      icon: Icons.school_outlined,
                      label: 'Course / Subject',
                      value: doc.course,
                    ),
                    const Divider(height: 1, indent: 44, color: AppColors.border),
                    _MetaRow(
                      icon: Icons.account_balance_outlined,
                      label: 'Department',
                      value: doc.department,
                    ),
                    const Divider(height: 1, indent: 44, color: AppColors.border),
                    _MetaRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Academic Year',
                      value: doc.year,
                    ),
                    const Divider(height: 1, indent: 44, color: AppColors.border),
                    _MetaRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Contributor',
                      value: doc.ownerName,
                    ),
                    const Divider(height: 1, indent: 44, color: AppColors.border),
                    _MetaRow(
                      icon: Icons.schedule_rounded,
                      label: 'Uploaded',
                      value: formatShortDate(doc.uploadedAt),
                    ),
                    const Divider(height: 1, indent: 44, color: AppColors.border),
                    _MetaRow(
                      icon: Icons.attach_file_rounded,
                      label: 'File Name',
                      value: doc.fileName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About this Resource',
                      style: AppTypography.style(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      doc.description.isEmpty
                          ? 'No additional description provided by the contributor.'
                          : doc.description,
                      style: AppTypography.style(
                        fontSize: 13.5,
                        height: 1.5,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openPreviewSheet(context, doc),
                      icon: const Icon(Icons.visibility_outlined, size: 19),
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
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              widget.isDownloaded
                                  ? Icons.download_done_rounded
                                  : Icons.download_rounded,
                              size: 20,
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
                          size: 19,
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
                        icon: const Icon(Icons.check_circle_outline, size: 19),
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
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 19,
                  ),
                  label: Text(
                    'Delete Resource',
                    style: AppTypography.style(
                      fontSize: 13.5,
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
    final fileStyle = FileTypeStyle.fromFileName(doc.fileName);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.68,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Row(
              children: [
                FileTypeAvatar(fileName: doc.fileName, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Document Preview',
                        style: AppTypography.style(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        '${doc.fileName} • ${formatFileSize(doc.fileSize)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.style(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InfoBadge(
                        text: '${fileStyle.label} Outline & Content',
                        foreground: fileStyle.foreground,
                        background: fileStyle.background,
                      ),
                      const Spacer(),
                      Text(
                        doc.course,
                        style: AppTypography.style(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    doc.previewSnippet != null && doc.previewSnippet!.isNotEmpty
                        ? doc.previewSnippet!
                        : (doc.description.isNotEmpty
                              ? doc.description
                              : 'No inline preview text is available for this ${fileStyle.label} document. Use Download to save a copy for offline study.'),
                    style: AppTypography.style(
                      fontSize: 13.5,
                      height: 1.55,
                      color: AppColors.navy,
                    ),
                  ),
                  if (doc.localPath != null) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 8),
                    Text(
                      'Local file attached: ${doc.localPath}',
                      style: AppTypography.style(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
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
        : widget.documents
              .where((d) => d.ownerId == widget.user.id)
              .toList();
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
    final allNotices = _buildNotices();
    return Column(
      children: [
        PageTopBar(
          title: 'Notifications',
          subtitle: widget.user.role == UserRole.admin
              ? 'Pending student submission alerts'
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
                  Row(
                    children: [
                      ...['All', 'Unread', 'Read'].map(
                        (label) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              label,
                              style: AppTypography.style(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _filter == label
                                    ? Colors.white
                                    : AppColors.navy,
                              ),
                            ),
                            selected: _filter == label,
                            onSelected: (_) => setState(() => _filter = label),
                            selectedColor: AppColors.purple,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: _filter == label
                                  ? AppColors.purple
                                  : AppColors.border,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (allNotices.isNotEmpty)
                        TextButton(
                          onPressed: () async {
                            await DocumentDemo.instance.markNotificationsRead(
                              allNotices.map((n) => n.id),
                            );
                            if (mounted) {
                              setState(
                                () => _readIdsFuture =
                                    DocumentDemo.instance.readNotificationIds(),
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
                      title: 'No ${_filter == 'All' ? '' : '${_filter.toLowerCase()} '}notifications',
                      message:
                          'Status updates for your submitted academic resources will show up here.',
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
                              : 'Your upload “${doc.title}” is pending admin review.',
                        ),
                        ReviewStatus.rejected => (
                          Icons.cancel_rounded,
                          AppColors.error,
                          'Your upload “${doc.title}” was rejected.${doc.reason.isNotEmpty ? ' Reason: ${doc.reason}' : ''}',
                        ),
                      };

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isRead
                              ? Colors.white
                              : AppColors.surfaceTint.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isRead
                                ? AppColors.border
                                : AppColors.purple.withValues(alpha: 0.35),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: color, size: 22),
                          ),
                          title: Text(
                            message,
                            style: AppTypography.style(
                              fontSize: 13.5,
                              height: 1.35,
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${doc.course} • ${formatRelativeTime(doc.uploadedAt)}',
                              style: AppTypography.style(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          trailing: !isRead
                              ? const CircleAvatar(
                                  radius: 4.5,
                                  backgroundColor: AppColors.purple,
                                )
                              : null,
                          onTap: () async {
                            await DocumentDemo.instance
                                .markNotificationsRead([notice.id]);
                            if (mounted) {
                              setState(
                                () => _readIdsFuture =
                                    DocumentDemo.instance.readNotificationIds(),
                              );
                              widget.onMarkedRead();
                              widget.onOpenDocument(doc);
                            }
                          },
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
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: AppTypography.style(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.style(fontSize: 12, color: AppColors.muted),
        ),
      ],
    ),
  );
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
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, size: 20, color: AppColors.purple),
    title: Text(
      label,
      style: AppTypography.style(fontSize: 12, color: AppColors.muted),
    ),
    subtitle: Text(
      value,
      style: AppTypography.style(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
    ),
  );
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
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceTint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.purple, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.style(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.style(fontSize: 12, color: AppColors.muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.purple,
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
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
      onTap: onTap,
    ),
  );
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
    required this.icon,
    required this.value,
    required this.label,
    this.color = AppColors.navy,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.style(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: AppTypography.style(fontSize: 11.5, color: AppColors.muted),
          ),
        ],
      ),
    );
    return Expanded(
      child: onTap == null
          ? child
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.purple),
        const SizedBox(width: 10),
        Text(
          label,
          style: AppTypography.style(fontSize: 13, color: AppColors.slate),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    ),
  );
}
