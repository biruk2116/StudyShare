import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../document_demo.dart';
import '../widgets/common_states.dart';
import '../widgets/resource_badges.dart';

class UploadMaterialView extends StatefulWidget {
  const UploadMaterialView({
    super.key,
    required this.user,
    required this.departments,
    required this.years,
    required this.onSubmitted,
    required this.onBack,
    required this.onExplore,
    required this.onOpenModeration,
  });

  final DemoUser user;
  final List<String> departments;
  final List<String> years;
  final VoidCallback onSubmitted;
  final VoidCallback onBack;
  final VoidCallback onExplore;
  final VoidCallback onOpenModeration;

  @override
  State<UploadMaterialView> createState() => _UploadMaterialViewState();
}

class _UploadMaterialViewState extends State<UploadMaterialView> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _course = TextEditingController();
  final _description = TextEditingController();

  String? _department;
  String? _year;
  String? _category;
  PlatformFile? _file;
  bool _busy = false;

  static final List<String> _categories = StudyCategories.items
      .map((item) => item.id)
      .toList();

  @override
  void initState() {
    super.initState();
    if (widget.departments.contains(widget.user.department)) {
      _department = widget.user.department;
    }
    if (widget.years.contains(widget.user.year)) {
      _year = widget.user.year;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.role != UserRole.student) {
      return Column(
        children: [
          PageTopBar(
            title: 'Upload Material',
            subtitle: 'Contributor Guidelines',
            onBack: widget.onBack,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: EmptyStateCard(
                  icon: widget.user.role == UserRole.admin
                      ? Icons.verified_user_outlined
                      : Icons.info_outline_rounded,
                  title: widget.user.role == UserRole.admin
                      ? 'Administrator Accounts Review Submissions'
                      : 'Student Upload Access Only',
                  message: widget.user.role == UserRole.admin
                      ? 'Admin accounts moderate and approve student uploads. Open the Review Queue to inspect pending materials.'
                      : 'Lecturer document submissions are not enabled in this local demo. You can still browse, bookmark, and download library materials.',
                  actionLabel: widget.user.role == UserRole.admin
                      ? 'Open Review Queue'
                      : 'Explore Library',
                  onAction: widget.user.role == UserRole.admin
                      ? widget.onOpenModeration
                      : widget.onExplore,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        PageTopBar(
          title: 'Upload Resource',
          subtitle: 'Share notes, slides, exams, or guides',
          onBack: widget.onBack,
        ),
        Expanded(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                _FileDropzone(file: _file, onPick: _pickFile),
                if (_file != null) ...[
                  const SizedBox(height: 10),
                  _SelectedFileCard(
                    file: _file!,
                    onClear: () => setState(() => _file = null),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resource Information',
                        style: AppTypography.style(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Accurate titles and course tags help classmates find your upload faster.',
                        style: AppTypography.style(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _FieldLabel(
                        icon: Icons.title_rounded,
                        label: 'Resource Title *',
                      ),
                      TextFormField(
                        controller: _title,
                        validator: _required,
                        textInputAction: TextInputAction.next,
                        style: AppTypography.style(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'e.g., Data Structures Lecture Notes Ch. 1-4',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(
                        icon: Icons.school_outlined,
                        label: 'Course / Subject Name *',
                      ),
                      TextFormField(
                        controller: _course,
                        validator: _required,
                        textInputAction: TextInputAction.next,
                        style: AppTypography.style(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'e.g., CS201 Data Structures',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(
                        icon: Icons.category_outlined,
                        label: 'Category *',
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        validator: (v) => v == null ? 'Select a category' : null,
                        style: AppTypography.style(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Select resource category',
                        ),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _category = v),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel(
                                  icon: Icons.account_balance_outlined,
                                  label: 'Department *',
                                ),
                                DropdownButtonFormField<String>(
                                  initialValue: _department,
                                  isExpanded: true,
                                  validator: (v) =>
                                      v == null ? 'Required' : null,
                                  style: AppTypography.style(fontSize: 13.5),
                                  decoration: const InputDecoration(
                                    hintText: 'Department',
                                  ),
                                  items: widget.departments
                                      .map(
                                        (d) => DropdownMenuItem(
                                          value: d,
                                          child: Text(
                                            d,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _department = v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel(
                                  icon: Icons.calendar_today_outlined,
                                  label: 'Year *',
                                ),
                                DropdownButtonFormField<String>(
                                  initialValue: _year,
                                  isExpanded: true,
                                  validator: (v) =>
                                      v == null ? 'Required' : null,
                                  style: AppTypography.style(fontSize: 13.5),
                                  decoration: const InputDecoration(
                                    hintText: 'Academic year',
                                  ),
                                  items: widget.years
                                      .map(
                                        (y) => DropdownMenuItem(
                                          value: y,
                                          child: Text(
                                            y,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) => setState(() => _year = v),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(
                        icon: Icons.notes_rounded,
                        label: 'Description (Optional)',
                      ),
                      TextFormField(
                        controller: _description,
                        maxLines: 3,
                        style: AppTypography.style(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText:
                              'Topics covered, exam semester, or study tips for students…',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.purple,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'New uploads enter a brief admin review before appearing in the public library.',
                          style: AppTypography.style(
                            fontSize: 12.5,
                            color: AppColors.navy,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _submit,
                    icon: _busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload_rounded, size: 20),
                    label: Text(
                      _busy ? 'Submitting…' : 'Submit for Review',
                      style: AppTypography.style(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt'],
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final file = result.files.single;
      if (file.size > 20 * 1024 * 1024) {
        _showMessage('Please choose a file up to 20 MB.');
        return;
      }
      setState(() {
        _file = file;
        if (_title.text.trim().isEmpty) {
          final baseName = file.name.contains('.')
              ? file.name.substring(0, file.name.lastIndexOf('.'))
              : file.name;
          _title.text = baseName.replaceAll('_', ' ').replaceAll('-', ' ');
        }
      });
    } catch (error) {
      _showMessage('Could not select file: $error');
    }
  }

  Future<String?> _readTextPreview(PlatformFile file) async {
    if (file.extension?.toLowerCase() != 'txt') return null;
    if (kIsWeb || file.path == null) return null;
    try {
      final content = await File(file.path!).readAsString();
      if (content.trim().isEmpty) return null;
      return content.length > 1800 ? '${content.substring(0, 1800)}…' : content;
    } catch (_) {
      return null;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_file == null) {
      _showMessage('Please select a document to upload.');
      return;
    }
    const allowedExtensions = {'pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt'};
    if (!allowedExtensions.contains(_file!.extension?.toLowerCase())) {
      _showMessage('Choose a PDF, DOC, DOCX, PPT, PPTX, or TXT file.');
      return;
    }
    if (_file!.size > 20 * 1024 * 1024) {
      _showMessage('Please choose a file up to 20 MB.');
      return;
    }
    setState(() => _busy = true);
    try {
      final snippet = await _readTextPreview(_file!);
      await DocumentDemo.instance.add(
        widget.user,
        StudyDocument(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: _title.text.trim(),
          description: _description.text.trim(),
          course: _course.text.trim(),
          department: _department!,
          year: _year!,
          category: _category!,
          fileName: _file!.name,
          fileSize: _file!.size,
          ownerId: widget.user.id,
          ownerName: widget.user.name,
          uploadedAt: DateTime.now(),
          status: ReviewStatus.pending,
          localPath: kIsWeb ? null : _file!.path,
          previewSnippet: snippet,
        ),
      );
      if (mounted) widget.onSubmitted();
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _FileDropzone extends StatelessWidget {
  const _FileDropzone({required this.file, required this.onPick});

  final PlatformFile? file;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPick,
    borderRadius: BorderRadius.circular(18),
    child: CustomPaint(
      painter: _DashedBorderPainter(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surfaceTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                color: AppColors.purple,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              file == null ? 'Choose a study file' : 'Replace selected file',
              style: AppTypography.style(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'PDF, PPT, PPTX, DOC, DOCX, or TXT • Max 20 MB',
              textAlign: TextAlign.center,
              style: AppTypography.style(
                fontSize: 12.5,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.purple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Browse Files',
                style: AppTypography.style(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SelectedFileCard extends StatelessWidget {
  const _SelectedFileCard({required this.file, required this.onClear});

  final PlatformFile file;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.purple.withValues(alpha: 0.35)),
    ),
    child: Row(
      children: [
        FileTypeAvatar(fileName: file.name, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.style(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatFileSize(file.size),
                style: AppTypography.style(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onClear,
          tooltip: 'Remove file',
          icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.slate),
        ),
      ],
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppColors.purple),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.style(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
      ],
    ),
  );
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.purple.withValues(alpha: 0.45)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    );
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 6).clamp(0, metric.length)),
          paint,
        );
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
