import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
    this.downloadCount = 0,
    this.likeCount = 0,
    this.localPath,
    this.previewSnippet,
    this.fileContentBase64,
  });

  final String id;
  final String title;
  final String description;
  final String course;
  final String department;
  final String year;
  final String category;
  final String fileName;
  final int fileSize;
  final String ownerId;
  final String ownerName;
  final DateTime uploadedAt;
  final ReviewStatus status;
  final String reason;
  final int downloadCount;
  final int likeCount;
  final String? localPath;
  final String? previewSnippet;
  final String? fileContentBase64;

  String get fileExtension {
    if (!fileName.contains('.')) return 'FILE';
    return fileName.split('.').last.toUpperCase();
  }

  bool get hasStoredFileBytes =>
      fileContentBase64 != null && fileContentBase64!.isNotEmpty;

  Uint8List? decodeFileBytes() {
    if (fileContentBase64 != null && fileContentBase64!.isNotEmpty) {
      try {
        return base64Decode(fileContentBase64!);
      } catch (_) {
        // Ignore malformed base64 and fall back to local path if present.
      }
    }
    if (!kIsWeb && localPath != null && localPath!.isNotEmpty) {
      try {
        final file = File(localPath!);
        if (file.existsSync()) {
          return file.readAsBytesSync();
        }
      } catch (_) {
        // Ignore unreadable local file paths.
      }
    }
    return null;
  }

  String? extractReadableText() {
    final ext = fileExtension.toLowerCase();
    if (ext == 'txt') {
      final bytes = decodeFileBytes();
      if (bytes != null && bytes.isNotEmpty) {
        final decoded = utf8.decode(bytes, allowMalformed: true).trim();
        if (decoded.isNotEmpty) return decoded;
      }
    }
    if (previewSnippet != null && previewSnippet!.trim().isNotEmpty) {
      return previewSnippet!.trim();
    }
    return null;
  }

  ({Uint8List bytes, String exportFileName, bool isOriginalFile})
  buildDownloadPayload() {
    final original = decodeFileBytes();
    if (original != null && original.isNotEmpty) {
      return (bytes: original, exportFileName: fileName, isOriginalFile: true);
    }
    final summary = StringBuffer()
      ..writeln('StudyShare Academic Resource Summary')
      ..writeln('====================================')
      ..writeln('Title: $title')
      ..writeln('Course: $course')
      ..writeln('Department: $department')
      ..writeln('Academic Year: $year')
      ..writeln('Category: $category')
      ..writeln('Contributor: $ownerName')
      ..writeln('Original File: $fileName (${formatFileSize(fileSize)})')
      ..writeln('Uploaded: ${formatShortDate(uploadedAt)}')
      ..writeln('')
      ..writeln('Description:')
      ..writeln(description.isEmpty ? 'No description provided.' : description);
    if (previewSnippet != null && previewSnippet!.trim().isNotEmpty) {
      summary
        ..writeln('')
        ..writeln('Outline / Content Notes:')
        ..writeln(previewSnippet!.trim());
    }
    final base = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
    return (
      bytes: Uint8List.fromList(utf8.encode(summary.toString())),
      exportFileName: '${base}_StudyShare_Summary.txt',
      isOriginalFile: false,
    );
  }

  StudyDocument copyWith({
    String? title,
    String? description,
    String? course,
    String? department,
    String? year,
    String? category,
    String? fileName,
    int? fileSize,
    ReviewStatus? status,
    String? reason,
    int? downloadCount,
    int? likeCount,
    String? localPath,
    String? previewSnippet,
    String? fileContentBase64,
  }) => StudyDocument(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    course: course ?? this.course,
    department: department ?? this.department,
    year: year ?? this.year,
    category: category ?? this.category,
    fileName: fileName ?? this.fileName,
    fileSize: fileSize ?? this.fileSize,
    ownerId: ownerId,
    ownerName: ownerName,
    uploadedAt: uploadedAt,
    status: status ?? this.status,
    reason: reason ?? this.reason,
    downloadCount: downloadCount ?? this.downloadCount,
    likeCount: likeCount ?? this.likeCount,
    localPath: localPath ?? this.localPath,
    previewSnippet: previewSnippet ?? this.previewSnippet,
    fileContentBase64: fileContentBase64 ?? this.fileContentBase64,
  );

  StudyDocument withStatus(ReviewStatus s, [String why = '']) =>
      copyWith(status: s, reason: why);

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
    'downloadCount': downloadCount,
    'likeCount': likeCount,
    if (localPath != null) 'localPath': localPath,
    if (previewSnippet != null) 'previewSnippet': previewSnippet,
    if (fileContentBase64 != null) 'fileContentBase64': fileContentBase64,
  };

  factory StudyDocument.fromJson(Map<String, dynamic> j) => StudyDocument(
    id: j['id'] as String,
    title: j['title'] as String,
    description: (j['description'] as String?) ?? '',
    course: j['course'] as String,
    department: j['department'] as String,
    year: j['year'] as String,
    category: j['category'] as String,
    fileName: j['fileName'] as String,
    fileSize: (j['fileSize'] as num).toInt(),
    ownerId: j['ownerId'] as String,
    ownerName: j['ownerName'] as String,
    uploadedAt: DateTime.parse(j['uploadedAt'] as String),
    status: ReviewStatus.values.byName(j['status'] as String),
    reason: (j['reason'] as String?) ?? '',
    downloadCount: (j['downloadCount'] as num?)?.toInt() ?? 0,
    likeCount: (j['likeCount'] as num?)?.toInt() ?? 0,
    localPath: j['localPath'] as String?,
    previewSnippet: j['previewSnippet'] as String?,
    fileContentBase64: j['fileContentBase64'] as String?,
  );
}

class DocumentDemo {
  static final DocumentDemo instance = DocumentDemo._();
  DocumentDemo._();

  final _storage = const FlutterSecureStorage();
  final Map<String, String> _memoryFallback = {};

  static const int maxPersistedBytes = 2 * 1024 * 1024;
  static const _key = 'studyshare.demo.documents';
  static const _readNotificationsKey = 'studyshare.demo.read_notifications';
  static const _savedPrefix = 'studyshare.demo.saved.';
  static const _likedPrefix = 'studyshare.demo.liked.';
  static const _downloadedPrefix = 'studyshare.demo.downloaded.';

  List<StudyDocument>? _cache;

  Future<String?> _readKey(String key) async {
    try {
      return await _storage.read(key: key);
    } on MissingPluginException {
      return _memoryFallback[key];
    } on PlatformException {
      return _memoryFallback[key];
    }
  }

  Future<void> _writeKey(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      // Fallback already persisted in _memoryFallback for headless tests.
    } on PlatformException {
      // Fallback already persisted in _memoryFallback when platform keystore is unavailable.
    }
  }

  Future<List<StudyDocument>> all() async {
    if (_cache != null) return List<StudyDocument>.unmodifiable(_cache!);
    final raw = await _readKey(_key);
    if (raw != null) {
      _cache = (jsonDecode(raw) as List)
          .map((e) => StudyDocument.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      _cache = _samples();
      await _save();
    }
    return List<StudyDocument>.unmodifiable(_cache!);
  }

  Future<void> _save() async {
    await _writeKey(
      _key,
      jsonEncode((_cache ?? []).map((d) => d.toJson()).toList()),
    );
  }

  List<StudyDocument> _samples() {
    final now = DateTime.now();
    return [
      StudyDocument(
        id: 'sample-0',
        title: 'Data Structures & Algorithms — Complete Lecture Notes',
        description: 'Comprehensive lecture notes covering arrays, linked lists, trees, graphs, sorting, and asymptotic complexity with worked examples.',
        course: 'CS201 Data Structures',
        department: 'Computer Science',
        year: '2nd Year',
        category: 'Lecture Notes',
        fileName: 'DSA_Complete_Lecture_Notes.pdf',
        fileSize: 1840000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(hours: 6)),
        status: ReviewStatus.approved,
        downloadCount: 342,
        likeCount: 94,
        previewSnippet:
            'Module 1: Asymptotic Analysis & Big-O Notation\n'
            'Module 2: Recursion & Divide-and-Conquer\n'
            'Module 3: Stacks, Queues, and Linked Lists\n'
            'Module 4: Binary Search Trees, AVL Balancing & Heaps\n'
            'Module 5: Graph Traversal (BFS, DFS, Dijkstra)',
      ),
      StudyDocument(
        id: 'sample-1',
        title: 'Database Normalization & Indexing Slides',
        description: 'Visual slide deck explaining ER modeling, 1NF to BCNF normalization steps, B+ tree indexing, and SQL query optimization.',
        course: 'CS204 Database Systems',
        department: 'Computer Science',
        year: '2nd Year',
        category: 'Slides',
        fileName: 'Database_Normalization_Indexing.pptx',
        fileSize: 2450000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 1)),
        status: ReviewStatus.approved,
        downloadCount: 289,
        likeCount: 78,
        previewSnippet:
            'Slide 1-8: Relational Algebra & Functional Dependencies\n'
            'Slide 9-18: First, Second, Third & Boyce-Codd Normal Forms\n'
            'Slide 19-26: Clustered vs Non-Clustered Indexes\n'
            'Slide 27-34: Execution Plans & Query Tuning',
      ),
      StudyDocument(
        id: 'sample-2',
        title: 'Algorithms & Complexity Final Exam Paper (2024/2025)',
        description: 'Official previous examination paper with five structured questions on dynamic programming, greedy algorithms, and NP-completeness.',
        course: 'CS201 Data Structures',
        department: 'Computer Science',
        year: '2024/2025',
        category: 'Exams',
        fileName: 'CS201_Final_Exam_2024_2025.pdf',
        fileSize: 780000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 2)),
        status: ReviewStatus.approved,
        downloadCount: 518,
        likeCount: 162,
        previewSnippet:
            'Section A: Short-Answer Analysis (20 Marks)\n'
            'Section B: Dynamic Programming & Memoization (30 Marks)\n'
            'Section C: Shortest Path & Minimum Spanning Tree Proofs (50 Marks)',
      ),
      StudyDocument(
        id: 'sample-3',
        title: 'Object-Oriented Programming Lab Practicals & Exercises',
        description: 'Weekly hands-on programming exercises covering inheritance, polymorphism, interfaces, design patterns, and unit testing.',
        course: 'CS108 OOP Lab',
        department: 'Computer Science',
        year: '1st Year',
        category: 'Assignments',
        fileName: 'OOP_Lab_Practicals_Workbook.docx',
        fileSize: 640000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 3)),
        status: ReviewStatus.approved,
        downloadCount: 196,
        likeCount: 51,
        previewSnippet:
            'Lab 1: Classes, Encapsulation & Constructors\n'
            'Lab 2: Abstract Classes vs Interfaces\n'
            'Lab 3: Exception Handling & File Streams\n'
            'Lab 4: Factory & Strategy Design Patterns',
      ),
      StudyDocument(
        id: 'sample-4',
        title: 'Computer Networks — TCP/IP, Routing & Subnetting Slides',
        description: 'Lecture slides detailing the OSI & TCP/IP models, CIDR subnetting walkthroughs, DNS, HTTP/3, and congestion control.',
        course: 'ENG302 Computer Networks',
        department: 'Engineering',
        year: '3rd Year',
        category: 'Slides',
        fileName: 'Computer_Networks_TCPIP_Routing.pptx',
        fileSize: 3120000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 4)),
        status: ReviewStatus.approved,
        downloadCount: 231,
        likeCount: 64,
        previewSnippet:
            'Unit 1: Physical & Data Link Framing\n'
            'Unit 2: IPv4/IPv6 Addressing & CIDR Subnetting\n'
            'Unit 3: Distance Vector vs Link-State Routing\n'
            'Unit 4: TCP Flow & Congestion Control',
      ),
      StudyDocument(
        id: 'sample-5',
        title: 'Engineering Mathematics II — Midterm Past Paper & Solutions',
        description: 'Solved midterm examination paper covering Laplace transforms, Fourier series, and partial differential equations.',
        course: 'ENG202 Engineering Math II',
        department: 'Engineering',
        year: '2nd Year',
        category: 'Exams',
        fileName: 'ENG202_Midterm_Solved_Paper.pdf',
        fileSize: 920000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 5)),
        status: ReviewStatus.approved,
        downloadCount: 412,
        likeCount: 119,
        previewSnippet:
            'Question 1: First-Order & Second-Order ODEs\n'
            'Question 2: Inverse Laplace Transforms with Step Functions\n'
            'Question 3: Half-Range Fourier Sine Expansions',
      ),
      StudyDocument(
        id: 'sample-6',
        title: 'Operating Systems Process Scheduling & Concurrency Guide',
        description: 'Concise exam revision guide summarizing CPU scheduling algorithms, semaphores, deadlocks, and virtual memory paging.',
        course: 'CS305 Operating Systems',
        department: 'Computer Science',
        year: '3rd Year',
        category: 'Study Guides',
        fileName: 'OS_Concurrency_Revision_Guide.pdf',
        fileSize: 1150000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 6)),
        status: ReviewStatus.approved,
        downloadCount: 274,
        likeCount: 83,
        previewSnippet:
            '1. Process States & Context Switching\n'
            '2. FCFS, SJF, Round-Robin & MLFQ Scheduling\n'
            '3. Mutexes, Semaphores & Producer-Consumer\n'
            '4. Page Replacement: FIFO, LRU & Clock',
      ),
      StudyDocument(
        id: 'sample-7',
        title: 'Research Methodology & Academic Citation Handbook',
        description: 'Reference textbook chapter covering literature reviews, hypothesis design, quantitative vs qualitative methods, and IEEE/APA formatting.',
        course: 'HUM401 Research Methods',
        department: 'Arts & Humanities',
        year: '4th Year',
        category: 'Research Papers',
        fileName: 'Research_Methodology_Handbook.pdf',
        fileSize: 1580000,
        ownerId: 'lecturer-1',
        ownerName: 'David Lecturer',
        uploadedAt: now.subtract(const Duration(days: 8)),
        status: ReviewStatus.approved,
        downloadCount: 165,
        likeCount: 47,
        previewSnippet:
            'Chapter 1: Formulating Research Questions\n'
            'Chapter 2: Systematic Literature Synthesis\n'
            'Chapter 3: Sampling & Ethical Approval\n'
            'Chapter 4: Referencing & Plagiarism Prevention',
      ),
      StudyDocument(
        id: 'sample-8',
        title: 'Software Engineering Agile & UML Lecture Notes',
        description: 'Student-friendly summary of SDLC models, Scrum ceremonies, use-case & sequence diagrams, and software testing pyramids.',
        course: 'CS210 Software Engineering',
        department: 'Computer Science',
        year: '2nd Year',
        category: 'Lecture Notes',
        fileName: 'Software_Engineering_Agile_UML.pdf',
        fileSize: 980000,
        ownerId: 'student-1',
        ownerName: 'Amina Student',
        uploadedAt: now.subtract(const Duration(days: 1, hours: 10)),
        status: ReviewStatus.approved,
        downloadCount: 147,
        likeCount: 44,
        previewSnippet:
            'Topic 1: Waterfall vs Iterative & Agile Scrum\n'
            'Topic 2: Writing Measurable User Stories\n'
            'Topic 3: UML Class, Sequence & State Diagrams',
      ),
      StudyDocument(
        id: 'sample-9',
        title: 'Discrete Mathematics — Logic & Graph Theory Problem Set',
        description: 'Practice assignment covering propositional logic proofs, mathematical induction, Eulerian paths, and planar graphs.',
        course: 'CS105 Discrete Math',
        department: 'Computer Science',
        year: '1st Year',
        category: 'Assignments',
        fileName: 'Discrete_Math_Problem_Set_3.txt',
        fileSize: 42000,
        ownerId: 'student-1',
        ownerName: 'Amina Student',
        uploadedAt: now.subtract(const Duration(hours: 3)),
        status: ReviewStatus.pending,
        downloadCount: 0,
        likeCount: 0,
        fileContentBase64: base64Encode(
          utf8.encode(
            'CS105 Discrete Mathematics - Problem Set 3\n\n'
            '1. Prove by mathematical induction that for all n >= 1:\n'
            '   1 + 2 + ... + n = n(n + 1) / 2.\n\n'
            '2. Determine whether K_{3,3} is planar and justify using Euler\'s formula.\n\n'
            '3. Construct a truth table for (P -> Q) <-> (~Q -> ~P).',
          ),
        ),
      ),
    ];
  }

  Future<void> add(DemoUser actor, StudyDocument document) async {
    if (!canUpload(actor)) {
      throw Exception(
        'Only student and lecturer accounts can submit documents',
      );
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
    if (!canReview(actor)) {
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
    final index = _cache!.indexWhere((d) => d.id == id);
    if (index < 0) {
      throw Exception('Document not found');
    }
    final doc = _cache![index];
    if (!canManage(actor, doc)) {
      throw Exception('You can only remove your own uploads');
    }
    _cache!.removeAt(index);
    await _save();
  }

  Future<StudyDocument> recordDownload(DemoUser actor, String docId) async {
    await all();
    final index = _cache!.indexWhere((d) => d.id == docId);
    if (index < 0) {
      throw Exception('Document not found');
    }
    final doc = _cache![index];
    if (doc.status != ReviewStatus.approved && !canManage(actor, doc)) {
      throw Exception('Only approved documents can be downloaded');
    }
    final updated = doc.copyWith(downloadCount: doc.downloadCount + 1);
    _cache![index] = updated;
    await _save();

    final downloaded = await downloadedDocumentIds(actor.id);
    downloaded.add(docId);
    await _writeIdSet('$_downloadedPrefix${actor.id}', downloaded);
    return updated;
  }

  Future<Set<String>> savedDocumentIds(String userId) =>
      _readIdSet('$_savedPrefix$userId');

  Future<bool> toggleSaved(String userId, String docId) async {
    final saved = await savedDocumentIds(userId);
    final isNowSaved = !saved.contains(docId);
    if (isNowSaved) {
      saved.add(docId);
    } else {
      saved.remove(docId);
    }
    await _writeIdSet('$_savedPrefix$userId', saved);
    return isNowSaved;
  }

  Future<Set<String>> likedDocumentIds(String userId) =>
      _readIdSet('$_likedPrefix$userId');

  Future<bool> toggleLike(String userId, String docId) async {
    await all();
    final index = _cache!.indexWhere((d) => d.id == docId);
    if (index < 0) {
      throw Exception('Document not found');
    }
    final liked = await likedDocumentIds(userId);
    final isNowLiked = !liked.contains(docId);
    if (isNowLiked) {
      liked.add(docId);
    } else {
      liked.remove(docId);
    }
    await _writeIdSet('$_likedPrefix$userId', liked);

    final current = _cache![index];
    final nextLikes = isNowLiked
        ? current.likeCount + 1
        : (current.likeCount > 0 ? current.likeCount - 1 : 0);
    _cache![index] = current.copyWith(likeCount: nextLikes);
    await _save();
    return isNowLiked;
  }

  Future<Set<String>> downloadedDocumentIds(String userId) =>
      _readIdSet('$_downloadedPrefix$userId');

  Future<void> reset() async {
    _cache = _samples();
    await _save();
  }

  Future<Set<String>> readNotificationIds() =>
      _readIdSet(_readNotificationsKey);

  Future<void> markNotificationsRead(Iterable<String> ids) async {
    final existing = await readNotificationIds();
    existing.addAll(ids);
    await _writeIdSet(_readNotificationsKey, existing);
  }

  Future<Set<String>> _readIdSet(String key) async {
    final values = await _readKey(key);
    if (values == null || values.isEmpty) return <String>{};
    return values.split('|').where((value) => value.isNotEmpty).toSet();
  }

  Future<void> _writeIdSet(String key, Set<String> ids) =>
      _writeKey(key, ids.join('|'));
}

bool canUpload(DemoUser? u) =>
    u != null && (u.role == UserRole.student || u.role == UserRole.lecturer);
bool canReview(DemoUser? u) => u?.role == UserRole.admin;
bool canManage(DemoUser? u, StudyDocument d) =>
    u != null && (u.role == UserRole.admin || u.id == d.ownerId);

String formatFileSize(int bytes) => bytes >= 1024 * 1024
    ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
    : '${(bytes / 1024).ceil()} KB';

String formatShortDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatRelativeTime(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatShortDate(date);
}
