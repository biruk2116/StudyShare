import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../document_demo.dart';
import '../widgets/common_states.dart';
import '../widgets/resource_badges.dart';
import '../widgets/resource_card.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({
    super.key,
    required this.user,
    required this.documents,
    required this.savedIds,
    required this.likedIds,
    required this.downloadedIds,
    required this.searchController,
    required this.selectedCategory,
    required this.selectedFileType,
    required this.selectedDepartment,
    required this.selectedYear,
    required this.selectedSort,
    required this.departments,
    required this.years,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onFileTypeChanged,
    required this.onDepartmentChanged,
    required this.onYearChanged,
    required this.onSortChanged,
    required this.onResetFilters,
    required this.onRefresh,
    required this.onOpenDocument,
    required this.onToggleSave,
    required this.onToggleLike,
    required this.onAdminReview,
    this.onBack,
  });

  final DemoUser user;
  final List<StudyDocument> documents;
  final Set<String> savedIds;
  final Set<String> likedIds;
  final Set<String> downloadedIds;
  final TextEditingController searchController;
  final String selectedCategory;
  final String selectedFileType;
  final String? selectedDepartment;
  final String? selectedYear;
  final String selectedSort;
  final List<String> departments;
  final List<String> years;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onFileTypeChanged;
  final ValueChanged<String?> onDepartmentChanged;
  final ValueChanged<String?> onYearChanged;
  final ValueChanged<String> onSortChanged;
  final VoidCallback onResetFilters;
  final Future<void> Function() onRefresh;
  final ValueChanged<StudyDocument> onOpenDocument;
  final ValueChanged<StudyDocument> onToggleSave;
  final ValueChanged<StudyDocument> onToggleLike;
  final void Function(StudyDocument doc, String action) onAdminReview;
  final VoidCallback? onBack;

  static const _fileTypes = ['All', 'PDF', 'PPT', 'DOC', 'TXT'];
  static const _sortOptions = [
    'Newest',
    'Most Downloaded',
    'Most Liked',
    'Title A–Z',
    'Oldest',
  ];

  bool get _hasActiveFilters =>
      searchController.text.trim().isNotEmpty ||
      selectedCategory != 'All' ||
      selectedFileType != 'All' ||
      selectedDepartment != null ||
      selectedYear != null;

  @override
  Widget build(BuildContext context) {
    final filtered = _filterDocuments();

    return Column(
      children: [
        PageTopBar(
          title: 'Explore Library',
          subtitle: 'Search across courses, exams, slides & notes',
          onBack: onBack,
          trailing: _hasActiveFilters
              ? TextButton(
                  onPressed: onResetFilters,
                  child: const Text('Reset'),
                )
              : null,
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.purple,
            onRefresh: onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  textInputAction: TextInputAction.search,
                  style: AppTypography.style(fontSize: 14, color: AppColors.navy),
                  decoration: InputDecoration(
                    hintText: 'Search by title, course, lecturer, or topic…',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.purple,
                      size: 21,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: AppColors.muted,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: 'All',
                        selected: selectedCategory == 'All',
                        onTap: () => onCategoryChanged('All'),
                      ),
                      ...StudyCategories.items.map(
                        (cat) => _FilterChipButton(
                          label: cat.label,
                          icon: cat.icon,
                          selected: selectedCategory == cat.id,
                          onTap: () => onCategoryChanged(cat.id),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _fileTypes
                        .map(
                          (type) => _FilterChipButton(
                            label: type == 'All' ? 'All Formats' : type,
                            selected: selectedFileType == type,
                            compact: true,
                            onTap: () => onFileTypeChanged(type),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _FilterDropdown(
                        hint: 'Department',
                        value: selectedDepartment,
                        options: departments,
                        onChanged: onDepartmentChanged,
                        allowClear: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterDropdown(
                        hint: 'Year',
                        value: selectedYear,
                        options: years,
                        onChanged: onYearChanged,
                        allowClear: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterDropdown(
                        hint: 'Sort',
                        value: selectedSort,
                        options: _sortOptions,
                        onChanged: (v) {
                          if (v != null) onSortChanged(v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      '${filtered.length} ${filtered.length == 1 ? 'resource' : 'resources'} found',
                      style: AppTypography.style(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate,
                      ),
                    ),
                    const Spacer(),
                    if (_hasActiveFilters)
                      Text(
                        'Filtered view',
                        style: AppTypography.style(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.purple,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  EmptyStateCard(
                    icon: Icons.search_off_rounded,
                    title: 'No matching resources',
                    message:
                        'Try adjusting your search keywords, category, or department filters.',
                    actionLabel: _hasActiveFilters ? 'Clear All Filters' : null,
                    onAction: _hasActiveFilters ? onResetFilters : null,
                  )
                else
                  ...filtered.map(
                    (doc) => ResourceCard(
                      document: doc,
                      isSaved: savedIds.contains(doc.id),
                      isLiked: likedIds.contains(doc.id),
                      isDownloaded: downloadedIds.contains(doc.id),
                      showStatus: doc.ownerId == user.id || user.role == UserRole.admin,
                      onTap: () => onOpenDocument(doc),
                      onToggleSave: () => onToggleSave(doc),
                      onToggleLike: () => onToggleLike(doc),
                      onAdminReview: user.role == UserRole.admin
                          ? (action) => onAdminReview(doc, action)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<StudyDocument> _filterDocuments() {
    final query = searchController.text.trim().toLowerCase();
    final result = documents.where((doc) {
      if (user.role != UserRole.admin &&
          doc.ownerId != user.id &&
          doc.status != ReviewStatus.approved) {
        return false;
      }
      final matchesSearch =
          query.isEmpty ||
          '${doc.title} ${doc.course} ${doc.description} ${doc.department} ${doc.ownerName} ${doc.fileName}'
              .toLowerCase()
              .contains(query);
      final matchesCategory = StudyCategories.matches(
        doc.category,
        selectedCategory,
      );
      final matchesType = _matchesFileType(doc.fileName, selectedFileType);
      final matchesDept =
          selectedDepartment == null || doc.department == selectedDepartment;
      final matchesYear = selectedYear == null || doc.year == selectedYear;
      return matchesSearch &&
          matchesCategory &&
          matchesType &&
          matchesDept &&
          matchesYear;
    }).toList();

    result.sort(
      (a, b) => switch (selectedSort) {
        'Oldest' => a.uploadedAt.compareTo(b.uploadedAt),
        'Most Downloaded' => b.downloadCount.compareTo(a.downloadCount),
        'Most Liked' => b.likeCount.compareTo(a.likeCount),
        'Title A–Z' => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        _ => b.uploadedAt.compareTo(a.uploadedAt),
      },
    );
    return result;
  }

  bool _matchesFileType(String fileName, String type) {
    if (type == 'All') return true;
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    return switch (type) {
      'PDF' => ext == 'pdf',
      'PPT' => ext == 'ppt' || ext == 'pptx',
      'DOC' => ext == 'doc' || ext == 'docx',
      'TXT' => ext == 'txt',
      _ => true,
    };
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Material(
      color: selected ? AppColors.purple : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 14,
            vertical: compact ? 7 : 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.purple : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? Colors.white : AppColors.purple,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTypography.style(
                  fontSize: compact ? 12 : 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
    this.allowClear = false,
  });

  final String hint;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final bool allowClear;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String?>(
    initialValue: value,
    isExpanded: true,
    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
    style: AppTypography.style(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: AppColors.navy,
    ),
    decoration: InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
    hint: Text(
      hint,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.style(fontSize: 12.5, color: AppColors.muted),
    ),
    items: [
      if (allowClear)
        DropdownMenuItem<String?>(
          value: null,
          child: Text(
            'All $hint',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(fontSize: 12.5, color: AppColors.slate),
          ),
        ),
      ...options.map(
        (item) => DropdownMenuItem<String?>(
          value: item,
          child: Text(
            item,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.style(fontSize: 12.5, color: AppColors.navy),
          ),
        ),
      ),
    ],
    onChanged: onChanged,
  );
}
