import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../document_demo.dart';

class CategoryMeta {
  const CategoryMeta({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String id;
  final String label;
  final String shortLabel;
  final IconData icon;
  final Color foreground;
  final Color background;
}

abstract final class StudyCategories {
  static const List<CategoryMeta> items = [
    CategoryMeta(
      id: 'Lecture Notes',
      label: 'Lecture Notes',
      shortLabel: 'Notes',
      icon: Icons.menu_book_rounded,
      foreground: Color(0xFF2563EB),
      background: Color(0xFFEFF6FF),
    ),
    CategoryMeta(
      id: 'Slides',
      label: 'Slides (PPT)',
      shortLabel: 'Slides',
      icon: Icons.slideshow_rounded,
      foreground: Color(0xFFEA580C),
      background: Color(0xFFFFF7ED),
    ),
    CategoryMeta(
      id: 'Exams',
      label: 'Past Exams',
      shortLabel: 'Exams',
      icon: Icons.quiz_rounded,
      foreground: Color(0xFFE11D48),
      background: Color(0xFFFFF1F2),
    ),
    CategoryMeta(
      id: 'Assignments',
      label: 'Assignments',
      shortLabel: 'Labs',
      icon: Icons.assignment_rounded,
      foreground: Color(0xFF0284C7),
      background: Color(0xFFF0F9FF),
    ),
    CategoryMeta(
      id: 'Study Guides',
      label: 'Study Guides',
      shortLabel: 'Guides',
      icon: Icons.auto_stories_rounded,
      foreground: Color(0xFF0D9488),
      background: Color(0xFFF0FDFA),
    ),
    CategoryMeta(
      id: 'Research Papers',
      label: 'Research & Books',
      shortLabel: 'Research',
      icon: Icons.science_rounded,
      foreground: Color(0xFF4F46E5),
      background: Color(0xFFEEF2FF),
    ),
  ];

  static bool matches(String docCategory, String selectedCategory) {
    if (selectedCategory == 'All') return true;
    final docLower = docCategory.toLowerCase();
    final selLower = selectedCategory.toLowerCase();
    if (docLower == selLower || docLower.contains(selLower)) return true;
    if (selLower == 'lecture notes' && docLower.contains('note')) return true;
    if (selLower == 'research papers' &&
        (docLower.contains('book') || docLower.contains('research'))) {
      return true;
    }
    return false;
  }

  static CategoryMeta metaFor(String category) {
    for (final item in items) {
      if (matches(category, item.id)) return item;
    }
    return items.first;
  }
}

class FileTypeStyle {
  const FileTypeStyle({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;

  factory FileTypeStyle.fromFileName(String fileName) {
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    if (ext == 'pdf') {
      return const FileTypeStyle(
        label: 'PDF',
        icon: Icons.picture_as_pdf_rounded,
        foreground: AppColors.pdfFg,
        background: AppColors.pdfBg,
      );
    }
    if (ext == 'ppt' || ext == 'pptx') {
      return FileTypeStyle(
        label: ext.toUpperCase(),
        icon: Icons.slideshow_rounded,
        foreground: AppColors.pptFg,
        background: AppColors.pptBg,
      );
    }
    if (ext == 'doc' || ext == 'docx') {
      return FileTypeStyle(
        label: ext.toUpperCase(),
        icon: Icons.article_rounded,
        foreground: AppColors.docFg,
        background: AppColors.docBg,
      );
    }
    if (ext == 'txt') {
      return const FileTypeStyle(
        label: 'TXT',
        icon: Icons.text_snippet_rounded,
        foreground: AppColors.txtFg,
        background: AppColors.txtBg,
      );
    }
    return FileTypeStyle(
      label: ext.isEmpty ? 'FILE' : ext.toUpperCase(),
      icon: Icons.insert_drive_file_rounded,
      foreground: AppColors.primary,
      background: AppColors.primarySoft,
    );
  }
}

class FileTypeAvatar extends StatelessWidget {
  const FileTypeAvatar({
    super.key,
    required this.fileName,
    this.size = 44,
    this.showExtensionBadge = true,
  });

  final String fileName;
  final double size;
  final bool showExtensionBadge;

  @override
  Widget build(BuildContext context) {
    final style = FileTypeStyle.fromFileName(fileName);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? style.foreground.withValues(alpha: 0.16)
        : style.background;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: style.foreground.withValues(alpha: 0.22)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            style.icon,
            color: style.foreground,
            size: showExtensionBadge ? size * 0.43 : size * 0.52,
          ),
          if (showExtensionBadge) ...[
            const SizedBox(height: 1),
            Text(
              style.label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: AppTypography.style(
                fontSize: (size * 0.19).clamp(8.5, 10.5),
                fontWeight: FontWeight.w800,
                color: style.foreground,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final ReviewStatus status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (label, fg, bg, icon) = switch (status) {
      ReviewStatus.approved => (
        'Approved',
        isDark ? const Color(0xFF4ADE80) : AppColors.success,
        isDark
            ? const Color(0xFF14532D).withValues(alpha: 0.55)
            : AppColors.successBg,
        Icons.check_circle_rounded,
      ),
      ReviewStatus.pending => (
        'Pending',
        isDark ? const Color(0xFFFBBF24) : AppColors.warning,
        isDark
            ? const Color(0xFF78350F).withValues(alpha: 0.55)
            : AppColors.warningBg,
        Icons.schedule_rounded,
      ),
      ReviewStatus.rejected => (
        'Rejected',
        isDark ? const Color(0xFFF87171) : AppColors.error,
        isDark
            ? const Color(0xFF7F1D1D).withValues(alpha: 0.55)
            : AppColors.errorBg,
        Icons.cancel_rounded,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.style(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoBadge extends StatelessWidget {
  const InfoBadge({
    super.key,
    required this.text,
    this.foreground,
    this.background,
    this.icon,
  });

  final String text;
  final Color? foreground;
  final Color? background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final fg = foreground ?? palette.primary;
    final bg =
        background ??
        (palette.isDark ? fg.withValues(alpha: 0.16) : palette.primarySoft);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
