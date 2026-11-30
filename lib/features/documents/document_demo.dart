import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../auth/data/auth_repository.dart';

enum ReviewStatus { pending, approved, rejected }

class StudyDocument {
  StudyDocument({
    required this.id,
    required this.title,
    required this.description,
    required this.course,
    required this.department,
    required this.year,
    required this.category,
    required this.fileName,
    required this.fileSize,
    required this.ownerId,
    required this.ownerName,
    required this.uploadedAt,
    this.status = ReviewStatus.approved,
    this.reason = '',
  });
  final String id,
      title,
      description,
      course,
      department,
      year,
      category,
      fileName,
      ownerId,
      ownerName,
      reason;
  final int fileSize;
  final DateTime uploadedAt;
  final ReviewStatus status;
  StudyDocument withStatus(ReviewStatus s, [String why = '']) => StudyDocument(
    id: id,
    title: title,
    description: description,
    course: course,
    department: department,
    year: year,
    category: category,
    fileName: fileName,
    fileSize: fileSize,
    ownerId: ownerId,
    ownerName: ownerName,
    uploadedAt: uploadedAt,
    status: s,
    reason: why,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'course': course,
    'department': department,
    'year': year,
    'category': category,
    'fileName': fileName,
    'fileSize': fileSize,
    'ownerId': ownerId,
    'ownerName': ownerName,
    'uploadedAt': uploadedAt.toIso8601String(),
    'status': status.name,
    'reason': reason,
  };
  factory StudyDocument.fromJson(Map<String, dynamic> j) => StudyDocument(
    id: j['id'],
    title: j['title'],
    description: j['description'],
    course: j['course'],
    department: j['department'],
    year: j['year'],
    category: j['category'],
    fileName: j['fileName'],
    fileSize: j['fileSize'],
    ownerId: j['ownerId'],
    ownerName: j['ownerName'],
    uploadedAt: DateTime.parse(j['uploadedAt']),
    status: ReviewStatus.values.byName(j['status']),
    reason: j['reason'] ?? '',
  );
}

class DocumentDemo {
  static final DocumentDemo instance = DocumentDemo._();
  DocumentDemo._();
  final _storage = const FlutterSecureStorage();
  static const _key = 'studyshare.demo.documents';
  static const _readNotificationsKey = 'studyshare.demo.read_notifications';
  List<StudyDocument>? _cache;
  Future<List<StudyDocument>> all() async {
    if (_cache != null) return _cache!;
    final raw = await _storage.read(key: _key);
    if (raw != null) {
      _cache = (jsonDecode(raw) as List)
          .map((e) => StudyDocument.fromJson(e))
          .toList();
    } else {
      _cache = _samples();
      await _save();
    }
    return _cache!;
  }

  Future<void> _save() async => _storage.write(
    key: _key,
    value: jsonEncode((_cache ?? []).map((d) => d.toJson()).toList()),
  );
  List<StudyDocument> _samples() {
    final now = DateTime.now();
    return [
          'Computer Programming Notes.pdf',
          'Database Management System.pdf',
          'Data Structures and Algorithms.pdf',
          'Software Engineering Lecture Notes.pdf',
          'Computer Networks.pdf',
          'Research Methodology.pdf',
          'Operating Systems.pdf',
        ]
        .asMap()
        .entries
        .map(
          (e) => StudyDocument(
            id: 'sample-${e.key}',
            title: e.value,
            description: 'Core learning material for university students.',
            course: e.key == 1 ? 'Database Systems' : 'Computer Science',
            department: e.key == 5 ? 'Arts & Humanities' : 'Computer Science',
            year: '${e.key % 4 + 1}st Year',
            category: e.key == 5 ? 'Research Papers' : 'Lecture Notes',
            fileName: e.value,
            fileSize: 450000 + e.key * 125000,
            ownerId: 'lecturer-1',
            ownerName: 'David Lecturer',
            uploadedAt: now.subtract(Duration(days: e.key)),
            status: ReviewStatus.approved,
          ),
        )
        .toList();
  }

  Future<void> add(DemoUser actor, StudyDocument document) async {
    if (actor.role == UserRole.admin) {
      throw Exception('Administrators cannot submit documents for approval');
    }
    if (actor.id != document.ownerId) {
      throw Exception('You can only submit documents under your own account');
    }
    if (document.status != ReviewStatus.pending) {
      throw Exception('New documents must be submitted as pending');
    }
    await all();
    _cache!.insert(0, document);
    await _save();
  }

  Future<void> review(
    DemoUser actor,
    String id,
    ReviewStatus status, [
    String reason = '',
  ]) async {
    if (actor.role != UserRole.admin) {
      throw Exception('Only administrators can review documents');
    }
    if (status == ReviewStatus.pending) {
      throw Exception('A review must approve or reject the document');
    }
    if (status == ReviewStatus.rejected && reason.trim().isEmpty) {
      throw Exception('A rejection reason is required');
    }
    await all();
    final index = _cache!.indexWhere((document) => document.id == id);
    if (index < 0) {
      throw Exception('Document not found');
    }
    if (_cache![index].status != ReviewStatus.pending) {
      throw Exception('Only pending documents can be reviewed');
    }
    _cache![index] = _cache![index].withStatus(status, reason.trim());
    await _save();
  }

  Future<void> remove(DemoUser actor, String id) async {
    await all();
    final doc = _cache!.firstWhere((d) => d.id == id);
    if (actor.role != UserRole.admin && actor.id != doc.ownerId) {
      throw Exception('You can only remove your own uploads');
    }
    _cache!.removeWhere((d) => d.id == id);
    await _save();
  }

  Future<void> reset() async {
    _cache = _samples();
    await _save();
  }

  Future<Set<String>> readNotificationIds() async {
    final values = await _storage.read(key: _readNotificationsKey);
    if (values == null || values.isEmpty) return <String>{};
    return values.split('|').where((value) => value.isNotEmpty).toSet();
  }

  Future<void> markNotificationsRead(Iterable<String> ids) async {
    final existing = await readNotificationIds();
    existing.addAll(ids);
    await _storage.write(
      key: _readNotificationsKey,
      value: existing.join('|'),
    );
  }
}

bool canReview(DemoUser? u) => u?.role == UserRole.admin;
bool canManage(DemoUser? u, StudyDocument d) =>
    u != null && (u.role == UserRole.admin || u.id == d.ownerId);
