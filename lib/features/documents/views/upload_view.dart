import 'dart:convert';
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
  Uint8List? _pickedBytes;
  bool _busy = false;
  double _progress = 0;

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
    final palette = AppPalette.of(context);

    if (!canUpload(widget.user)) {
      return Column(
        children: [
          PageTopBar(
            title: 'Upload Material',
            subtitle: 'Contributor Permissions',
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
                  title: 'Administrator Moderation Account',
                  message: 'Administrator accounts moderate and verify student and lecturer submissions. Open the Review Queue to inspect pending resources.',
                  actionLabel: 'Open Review Queue',
                  onAction: widget.onOpenModeration,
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
          subtitle: widget.user.role == UserRole.lecturer
              ? 'Share lecture notes, slides, or past exams'
              : 'Share notes, slides, exams, or guides',
          onBack: widget.onBack,
        ),
        Expanded(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                _FileDropzone(file: _file, onPick: _busy ? null : _pickFile),
                if (_file != null) ...[
                  const SizedBox(height: 10),
                  _SelectedFileCard(
                    file: _file!,
                    onClear: _busy
                        ? null
                        : () => setState(() {
                            _file = null;
                            _pickedBytes = null;
                          }),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resource Information',
                        style: AppTypography.style(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Clear titles and course codes help students find your material quickly.',
                        style: AppTypography.style(
                          fontSize: 12,
                          color: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _FieldLabel(
                        icon: Icons.title_rounded,
                        label: 'Resource Title *',
                      ),
                      TextFormField(
                        controller: _title,
                        validator: _required,
                        enabled: !_busy,
                        textInputAction: TextInputAction.next,
                        style: AppTypography.style(
                          fontSize: 13.5,
                          color: palette.ink,
                        ),
                        decoration: const InputDecoration(
                          hintText:
                              'e.g., Data Structures Lecture Notes Ch. 1–4',
                        ),
                      ),
                      const SizedBox(height: 11),
                      const _FieldLabel(
                        icon: Icons.school_outlined,
                        label: 'Course / Subject Name *',
                      ),
                      TextFormField(
                        controller: _course,
                        validator: _required,
                        enabled: !_busy,
                        textInputAction: TextInputAction.next,
                        style: AppTypography.style(
                          fontSize: 13.5,
                          color: palette.ink,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'e.g., CS201 Data Structures',
                        ),
                      ),
                      const SizedBox(height: 11),
                      const _FieldLabel(
                        icon: Icons.category_outlined,
                        label: 'Category *',
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        validator: (v) =>
                            v == null ? 'Select a category' : null,
                        style: AppTypography.style(
                          fontSize: 13.5,
                          color: palette.ink,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Select resource category',
                        ),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: _busy
                            ? null
                            : (v) => setState(() => _category = v),
                      ),
                      const SizedBox(height: 11),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final deptField = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(
                                icon: Icons.account_balance_outlined,
                                label: 'Department *',
                              ),
                              DropdownButtonFormField<String>(
                                initialValue: _department,
                                isExpanded: true,
                                validator: (v) => v == null ? 'Required' : null,
                                style: AppTypography.style(
                                  fontSize: 13,
                                  color: palette.ink,
                                ),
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
                                onChanged: _busy
                                    ? null
                                    : (v) => setState(() => _department = v),
                              ),
                            ],
                          );
                          final yearField = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(
                                icon: Icons.calendar_today_outlined,
                                label: 'Year *',
                              ),
                              DropdownButtonFormField<String>(
                                initialValue: _year,
                                isExpanded: true,
                                validator: (v) => v == null ? 'Required' : null,
                                style: AppTypography.style(
                                  fontSize: 13,
                                  color: palette.ink,
                                ),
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
                                onChanged: _busy
                                    ? null
                                    : (v) => setState(() => _year = v),
                              ),
                            ],
                          );

                          if (constraints.maxWidth < 330) {
                            return Column(
                              children: [
                                deptField,
                                const SizedBox(height: 11),
                                yearField,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: deptField),
                              const SizedBox(width: 10),
                              Expanded(child: yearField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 11),
                      const _FieldLabel(
                        icon: Icons.notes_rounded,
                        label: 'Description (Optional)',
                      ),
                      TextFormField(
                        controller: _description,
                        enabled: !_busy,
                        maxLines: 3,
                        style: AppTypography.style(
                          fontSize: 13.5,
                          color: palette.ink,
                        ),
                        decoration: const InputDecoration(
                          hintText:
                              'Topics covered, exam semester, or study notes…',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: palette.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'All student and lecturer uploads enter moderation review before becoming public in the library.',
                          style: AppTypography.style(
                            fontSize: 12,
                            color: palette.ink,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_busy) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: _progress > 0 ? _progress : null,
                      minHeight: 6,
                      color: palette.primary,
                      backgroundColor: palette.primarySoft,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (_file != null || _title.text.isNotEmpty) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _busy ? null : _resetForm,
                          child: const Text('Clear'),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 46,
                        child: FilledButton.icon(
                          onPressed: _busy ? null : _submit,
                          icon: _busy
                              ? const SizedBox.square(
                                  dimension: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.cloud_upload_rounded,
                                  size: 19,
                                ),
                          label: Text(
                            _busy ? 'Uploading…' : 'Submit for Review',
                          ),
                        ),
                      ),
                    ),
                  ],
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

  void _resetForm() {
    _formKey.currentState?.reset();
    _title.clear();
    _course.clear();
    _description.clear();
    setState(() {
      _file = null;
      _pickedBytes = null;
      _category = null;
    });
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        withData: true,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt'],
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final file = result.files.single;
      if (file.size > 20 * 1024 * 1024) {
        _showMessage('Please choose a file up to 20 MB.');
        return;
      }
      Uint8List? bytes = file.bytes;
      if (bytes == null && !kIsWeb && file.path != null) {
        try {
          final ioFile = File(file.path!);
          if (await ioFile.exists()) {
            bytes = await ioFile.readAsBytes();
          }
        } catch (_) {
          // Ignore file read errors when path is sandboxed.
        }
      }
      if (!mounted) return;
      setState(() {
        _file = file;
        _pickedBytes = bytes;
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

    setState(() {
      _busy = true;
      _progress = 0.25;
    });

    try {
      String? base64Bytes;
      String? textSnippet;
      final bytes = _pickedBytes;
      if (bytes != null && bytes.isNotEmpty) {
        if (bytes.length <= DocumentDemo.maxPersistedBytes) {
          base64Bytes = base64Encode(bytes);
        }
        if (_file!.extension?.toLowerCase() == 'txt') {
          final decoded = utf8.decode(bytes, allowMalformed: true).trim();
          if (decoded.isNotEmpty) {
            textSnippet = decoded.length > 2000
                ? '${decoded.substring(0, 2000)}…'
                : decoded;
          }
        }
      }

      if (mounted) setState(() => _progress = 0.7);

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
          previewSnippet: textSnippet,
          fileContentBase64: base64Bytes,
        ),
      );
      if (mounted) {
        setState(() => _progress = 1.0);
        widget.onSubmitted();
      }
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = 0;
        });
      }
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
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _DashedBorderPainter(color: palette.primary),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.cloud_upload_outlined,
                  color: palette.primary,
                  size: 25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                file == null ? 'Choose a study file' : 'Replace selected file',
                style: AppTypography.style(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'PDF, PPT, PPTX, DOC, DOCX, TXT • Max 20 MB',
                textAlign: TextAlign.center,
                style: AppTypography.style(fontSize: 12, color: palette.muted),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Browse Files',
                  style: AppTypography.style(
                    fontSize: 12.5,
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
}

class _SelectedFileCard extends StatelessWidget {
  const _SelectedFileCard({required this.file, required this.onClear});

  final PlatformFile file;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: palette.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          FileTypeAvatar(fileName: file.name, size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.style(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
                Text(
                  formatFileSize(file.size),
                  style: AppTypography.style(
                    fontSize: 11.5,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClear,
            tooltip: 'Remove file',
            icon: Icon(Icons.close_rounded, size: 19, color: palette.slate),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(icon, size: 15, color: palette.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(
                fontSize: 12,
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

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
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
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
