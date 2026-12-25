import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../document_demo.dart';
import '../widgets/common_states.dart';
import '../widgets/resource_badges.dart';
import '../widgets/resource_card.dart';

class ExploreView extends StatefulWidget {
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

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  static const _fileTypes = ['All', 'PDF', 'PPT', 'DOC', 'TXT'];
  static const _sortOptions = [
    'Newest',
    'Most Downloaded',
    'Most Liked',
    'Title A–Z',
    'Oldest',
  ];
  static const _suggestions = [
    'Data Structures',
    'Database',
    'Exam',
    'Networks',
    'Operating Systems',
  ];

  Timer? _debounce;
  String _appliedQuery = '';

  @override
  void initState() {
    super.initState();
    _appliedQuery = widget.searchController.text;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _handleSearchInput(String value) {
    setState(() => _appliedQuery = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) widget.onSearchChanged(value);
    });
  }

  bool get _hasActiveFilters =>
      widget.searchController.text.trim().isNotEmpty ||
      widget.selectedCategory != 'All' ||
      widget.selectedFileType != 'All' ||
      widget.selectedDepartment != null ||
      widget.selectedYear != null;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final filtered = _filterDocuments();

    return Column(
      children: [
        PageTopBar(
          title: 'Explore Library',
          subtitle: 'Search courses, exams, slides & notes',
          onBack: widget.onBack,
          trailing: _hasActiveFilters
              ? TextButton(
                  onPressed: () {
                    setState(() => _appliedQuery = '');
                    widget.onResetFilters();
                  },
                  child: const Text('Reset'),
                )
              : null,
        ),
        Expanded(
          child: RefreshIndicator(
            color: palette.primary,
            onRefresh: widget.onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                TextField(
                  controller: widget.searchController,
                  onChanged: _handleSearchInput,
                  textInputAction: TextInputAction.search,
                  style: AppTypography.style(
                    fontSize: 13.5,
                    color: palette.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search title, course, lecturer, or topic…',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: palette.primary,
                      size: 20,
                    ),
                    suffixIcon: widget.searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              widget.searchController.clear();
                              _handleSearchInput('');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: palette.muted,
                            ),
                          )
                        : null,
                  ),
                ),
                if (widget.searchController.text.trim().isEmpty) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            'Quick:',
                            style: AppTypography.style(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: palette.muted,
                            ),
                          ),
                        ),
                        ..._suggestions.map(
                          (term) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              label: Text(
                                term,
                                style: AppTypography.style(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.primary,
                                ),
                              ),
                              backgroundColor: palette.primarySoft,
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              onPressed: () {
                                widget.searchController.text = term;
                                _handleSearchInput(term);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: 'All',
                        selected: widget.selectedCategory == 'All',
                        onTap: () => widget.onCategoryChanged('All'),
                      ),
                      ...StudyCategories.items.map(
                        (cat) => _FilterChipButton(
                          label: cat.label,
                          icon: cat.icon,
                          selected: widget.selectedCategory == cat.id,
                          onTap: () => widget.onCategoryChanged(cat.id),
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
                            selected: widget.selectedFileType == type,
                            compact: true,
                            onTap: () => widget.onFileTypeChanged(type),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final deptDropdown = _FilterDropdown(
                      hint: 'Department',
                      value: widget.selectedDepartment,
                      options: widget.departments,
                      onChanged: widget.onDepartmentChanged,
                      allowClear: true,
                    );
                    final yearDropdown = _FilterDropdown(
                      hint: 'Year',
                      value: widget.selectedYear,
                      options: widget.years,
                      onChanged: widget.onYearChanged,
                      allowClear: true,
                    );
                    final sortDropdown = _FilterDropdown(
                      hint: 'Sort',
                      value: widget.selectedSort,
                      options: _sortOptions,
                      onChanged: (v) {
                        if (v != null) widget.onSortChanged(v);
                      },
                    );

                    if (constraints.maxWidth < 360) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: deptDropdown),
                              const SizedBox(width: 8),
                              Expanded(child: yearDropdown),
                            ],
                          ),
                          const SizedBox(height: 8),
                          sortDropdown,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: deptDropdown),
                        const SizedBox(width: 8),
                        Expanded(child: yearDropdown),
                        const SizedBox(width: 8),
                        Expanded(child: sortDropdown),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${filtered.length} ${filtered.length == 1 ? 'resource' : 'resources'} found',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.style(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: palette.slate,
                        ),
                      ),
                    ),
                    if (_hasActiveFilters)
                      Text(
                        'Filtered',
                        style: AppTypography.style(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  EmptyStateCard(
                    icon: Icons.search_off_rounded,
                    title: 'No matching resources',
                    message: 'Try adjusting your search keywords, category, or department filters.',
                    actionLabel: _hasActiveFilters ? 'Clear All Filters' : null,
                    onAction: _hasActiveFilters
                        ? () {
                            setState(() => _appliedQuery = '');
                            widget.onResetFilters();
                          }
                        : null,
                  )
                else
                  ...filtered.map(
                    (doc) => ResourceCard(
                      document: doc,
                      isSaved: widget.savedIds.contains(doc.id),
                      isLiked: widget.likedIds.contains(doc.id),
                      isDownloaded: widget.downloadedIds.contains(doc.id),
                      showStatus:
                          doc.ownerId == widget.user.id ||
                          widget.user.role == UserRole.admin,
                      onTap: () => widget.onOpenDocument(doc),
                      onToggleSave: () => widget.onToggleSave(doc),
                      onToggleLike: () => widget.onToggleLike(doc),
                      onAdminReview: widget.user.role == UserRole.admin
                          ? (action) => widget.onAdminReview(doc, action)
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
    final query = _appliedQuery.trim().toLowerCase();
    final result = widget.documents.where((doc) {
      if (widget.user.role != UserRole.admin &&
          doc.ownerId != widget.user.id &&
          doc.status != ReviewStatus.approved) {
        return false;
      }
      final matchesSearch =
          query.isEmpty ||
          '${doc.title} ${doc.course} ${doc.description} ${doc.department} ${doc.ownerName} ${doc.fileName} ${doc.category}'
              .toLowerCase()
              .contains(query);
      final matchesCategory = StudyCategories.matches(
        doc.category,
        widget.selectedCategory,
      );
      final matchesType = _matchesFileType(
        doc.fileName,
        widget.selectedFileType,
      );
      final matchesDept =
          widget.selectedDepartment == null ||
          doc.department == widget.selectedDepartment;
      final matchesYear =
          widget.selectedYear == null || doc.year == widget.selectedYear;
      return matchesSearch &&
          matchesCategory &&
          matchesType &&
          matchesDept &&
          matchesYear;
    }).toList();

    result.sort(
      (a, b) => switch (widget.selectedSort) {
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
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? palette.primary : palette.card,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 11 : 13,
              vertical: compact ? 6 : 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? palette.primary : palette.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 14,
                    color: selected ? Colors.white : palette.primary,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: AppTypography.style(
                    fontSize: compact ? 11.5 : 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : palette.ink,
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
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 18,
        color: palette.ink,
      ),
      style: AppTypography.style(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: palette.ink,
      ),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        filled: true,
        fillColor: palette.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: palette.border),
        ),
      ),
      hint: Text(
        hint,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.style(fontSize: 12, color: palette.muted),
      ),
      items: [
        if (allowClear)
          DropdownMenuItem<String?>(
            value: null,
            child: Text(
              'All $hint',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(fontSize: 12, color: palette.slate),
            ),
          ),
        ...options.map(
          (item) => DropdownMenuItem<String?>(
            value: item,
            child: Text(
              item,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(fontSize: 12, color: palette.ink),
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
