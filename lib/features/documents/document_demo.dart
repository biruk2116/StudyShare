import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants/academic_catalog.dart';
import '../auth/data/auth_repository.dart';

enum ReviewStatus { pending, approved, rejected }

class StudyDocument {
  StudyDocument({
    required this.id,
    required this.title,
    required this.description,
    required this.course,
    required this.university,
    required this.department,
    required this.year,
    required this.category,
    required this.fileName,
    required this.fileSize,
    required this.ownerId,
    required this.ownerName,
    required this.uploadedAt,
    this.semester = 'Semester 1',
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
  final String university;
  final String department;
  final String year;
  final String semester;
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
      ..writeln('University: $university')
      ..writeln('Department: $department')
      ..writeln('Course: $course')
      ..writeln('Academic Year: $year ($semester)')
      ..writeln('Category: $category')
      ..writeln('Uploaded by: $ownerName ($ownerId)')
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
    String? university,
    String? department,
    String? year,
    String? semester,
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
    university: university ?? this.university,
    department: department ?? this.department,
    year: year ?? this.year,
    semester: semester ?? this.semester,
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
    'university': university,
    'department': department,
    'year': year,
    'semester': semester,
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
    university:
        (j['university'] as String?) ?? AcademicCatalog.defaultUniversity,
    department: j['department'] as String,
    year: j['year'] as String,
    semester: (j['semester'] as String?) ?? 'Semester 1',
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
  static const _key = 'studyshare.demo.documents.v2';
  static const _departmentsKey = 'studyshare.demo.departments.v2';
  static const _readNotificationsKey = 'studyshare.demo.read_notifications.v2';
  static const _savedPrefix = 'studyshare.demo.saved.v2.';
  static const _likedPrefix = 'studyshare.demo.liked.v2.';
  static const _downloadedPrefix = 'studyshare.demo.downloaded.v2.';

  List<StudyDocument>? _cache;
  List<String>? _departmentsCache;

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

  Future<List<String>> departments() async {
    if (_departmentsCache != null) {
      return List<String>.unmodifiable(_departmentsCache!);
    }
    final raw = await _readKey(_departmentsKey);
    if (raw != null && raw.isNotEmpty) {
      _departmentsCache = (jsonDecode(raw) as List).cast<String>();
    } else {
      _departmentsCache = List<String>.from(AcademicCatalog.defaultDepartments);
      await _saveDepartments();
    }
    return List<String>.unmodifiable(_departmentsCache!);
  }

  Future<void> _saveDepartments() async {
    await _writeKey(_departmentsKey, jsonEncode(_departmentsCache ?? []));
  }

  Future<void> addDepartment(DemoUser actor, String name) async {
    if (!canReview(actor)) {
      throw Exception('Only administrators can manage departments');
    }
    final clean = name.trim();
    if (clean.length < 2) {
      throw Exception('Enter a valid department name');
    }
    await departments();
    if (_departmentsCache!.any((d) => d.toLowerCase() == clean.toLowerCase())) {
      throw Exception('Department already exists');
    }
    _departmentsCache!.add(clean);
    await _saveDepartments();
  }

  Future<void> removeDepartment(DemoUser actor, String name) async {
    if (!canReview(actor)) {
      throw Exception('Only administrators can manage departments');
    }
    await departments();
    await all();
    final hasDocs = _cache!.any(
      (d) => d.department.toLowerCase() == name.toLowerCase(),
    );
    if (hasDocs) {
      throw Exception(
        'Cannot remove $name while resources are assigned to it.',
      );
    }
    _departmentsCache!.removeWhere(
      (d) => d.toLowerCase() == name.toLowerCase(),
    );
    await _saveDepartments();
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

  /// Strict data-layer visibility query:
  /// - Administrators see all documents across departments.
  /// - Students see ONLY documents from their own university & department,
  ///   and only approved materials or their own pending/rejected uploads.
  Future<List<StudyDocument>> visibleTo(DemoUser actor) async {
    final docs = await all();
    return docs.where((doc) => canAccess(actor, doc)).toList();
  }

  /// Direct document lookup enforcing university, department, and status access.
  Future<StudyDocument> getById(DemoUser actor, String docId) async {
    final docs = await all();
    final index = docs.indexWhere((d) => d.id == docId);
    if (index < 0) {
      throw Exception('Document not found');
    }
    final doc = docs[index];
    if (!canAccess(actor, doc)) {
      throw Exception(
        'Access denied: you can only access materials in ${actor.department}.',
      );
    }
    return doc;
  }

  /// Department-restricted search executed at the data layer.
  Future<List<StudyDocument>> search(
    DemoUser actor, {
    String query = '',
    String category = 'All',
    String fileType = 'All',
    String? department,
    String? year,
  }) async {
    final allowed = await visibleTo(actor);
    final q = query.trim().toLowerCase();
    return allowed.where((doc) {
      // Students cannot query another department even if passed explicitly.
      if (actor.role != UserRole.admin &&
          department != null &&
          department != actor.department) {
        return false;
      }
      final matchesDept = department == null || doc.department == department;
      final matchesYear = year == null || doc.year == year;
      final matchesQuery =
          q.isEmpty ||
          '${doc.title} ${doc.course} ${doc.description} ${doc.ownerName} ${doc.fileName} ${doc.category}'
              .toLowerCase()
              .contains(q);
      final matchesCategory =
          category == 'All' ||
          doc.category.toLowerCase() == category.toLowerCase() ||
          doc.category.toLowerCase().contains(category.toLowerCase()) ||
          (category.toLowerCase() == 'lecture notes' &&
              doc.category.toLowerCase().contains('note'));
      final ext = doc.fileExtension.toLowerCase();
      final matchesType = switch (fileType) {
        'PDF' => ext == 'pdf',
        'PPT' => ext == 'ppt' || ext == 'pptx',
        'DOC' => ext == 'doc' || ext == 'docx',
        'TXT' => ext == 'txt',
        _ => true,
      };
      return matchesDept &&
          matchesYear &&
          matchesQuery &&
          matchesCategory &&
          matchesType;
    }).toList();
  }

  Future<void> _save() async {
    await _writeKey(
      _key,
      jsonEncode((_cache ?? []).map((d) => d.toJson()).toList()),
    );
  }

  static String _b64Text(String content) => base64Encode(utf8.encode(content));

  List<StudyDocument> _samples() {
    final now = DateTime.now();
    const uni = AcademicCatalog.defaultUniversity;

    return [
      // ==================== COMPUTER SCIENCE ====================
      StudyDocument(
        id: 'cs-doc-1',
        title: 'Data Structures & Algorithms — Complete Lecture Notes',
        description: 'Core CS lecture notes covering arrays, linked lists, trees, graphs, sorting, and Big-O complexity with worked proofs.',
        course: 'CS201 Data Structures',
        university: uni,
        department: 'Computer Science',
        year: '2nd Year',
        semester: 'Semester 1',
        category: 'Lecture Notes',
        fileName: 'CS201_DSA_Lecture_Notes.txt',
        fileSize: 18400,
        ownerId: 'CS-2026-001',
        ownerName: 'Amina Hassan',
        uploadedAt: now.subtract(const Duration(hours: 6)),
        status: ReviewStatus.approved,
        downloadCount: 342,
        likeCount: 94,
        fileContentBase64: _b64Text(
          'CS201 Data Structures & Algorithms - Complete Lecture Notes\n'
          'University: Addis Ababa University | Department: Computer Science\n\n'
          'Module 1: Asymptotic Analysis & Big-O Notation\n'
          '- Best, average, and worst-case time complexity.\n'
          '- Recurrence relations and the Master Theorem.\n\n'
          'Module 2: Linear Data Structures\n'
          '- Dynamic arrays, singly/doubly linked lists, stacks, and queues.\n\n'
          'Module 3: Trees & Priority Queues\n'
          '- Binary Search Trees, AVL balancing rotations, and binary heaps.\n\n'
          'Module 4: Graphs\n'
          '- BFS, DFS, Topological Sort, Dijkstra, and Kruskal MST.',
        ),
      ),
      StudyDocument(
        id: 'cs-doc-2',
        title: 'Algorithms & Complexity Final Exam Paper (2025)',
        description: 'Previous Computer Science final examination paper covering dynamic programming, greedy algorithms, and NP-completeness.',
        course: 'CS301 Algorithm Analysis',
        university: uni,
        department: 'Computer Science',
        year: '3rd Year',
        semester: 'Semester 2',
        category: 'Exams',
        fileName: 'CS301_Final_Exam_2025.pdf',
        fileSize: 780000,
        ownerId: 'CS-2026-001',
        ownerName: 'Amina Hassan',
        uploadedAt: now.subtract(const Duration(days: 1)),
        status: ReviewStatus.approved,
        downloadCount: 518,
        likeCount: 162,
        previewSnippet:
            'Section A: Complexity Classes P, NP & NP-Complete (25 Marks)\n'
            'Section B: Dynamic Programming — Knapsack & LCS (35 Marks)\n'
            'Section C: Greedy Proofs & Shortest Paths (40 Marks)',
      ),
      StudyDocument(
        id: 'cs-doc-3',
        title: 'Operating Systems Process Scheduling & Deadlocks Slides',
        description: 'Presentation slides covering CPU scheduling algorithms, mutexes, semaphores, banker algorithm, and virtual memory paging.',
        course: 'CS305 Operating Systems',
        university: uni,
        department: 'Computer Science',
        year: '3rd Year',
        semester: 'Semester 1',
        category: 'Slides',
        fileName: 'CS305_OS_Scheduling_Slides.pptx',
        fileSize: 2150000,
        ownerId: 'CS-2026-001',
        ownerName: 'Amina Hassan',
        uploadedAt: now.subtract(const Duration(days: 2)),
        status: ReviewStatus.approved,
        downloadCount: 274,
        likeCount: 83,
        previewSnippet:
            'Slide 1-10: Process States, PCB & Context Switching\n'
            'Slide 11-22: FCFS, SJF, Round-Robin & MLFQ Scheduling\n'
            'Slide 23-32: Synchronization Primitives & Deadlock Avoidance',
      ),
      StudyDocument(
        id: 'cs-doc-4',
        title: 'Compiler Design — Lexical & Syntax Analysis Assignment',
        description: 'Fourth-year Computer Science assignment with regular expression tokenization, NFA-to-DFA conversion, and LL(1) parsing tables.',
        course: 'CS401 Compiler Design',
        university: uni,
        department: 'Computer Science',
        year: '4th Year',
        semester: 'Semester 1',
        category: 'Assignments',
        fileName: 'CS401_Assignment_1_Parsing.txt',
        fileSize: 9200,
        ownerId: 'CS-2026-001',
        ownerName: 'Amina Hassan',
        uploadedAt: now.subtract(const Duration(days: 3)),
        status: ReviewStatus.approved,
        downloadCount: 186,
        likeCount: 49,
        fileContentBase64: _b64Text(
          'CS401 Compiler Design - Assignment 1\n'
          'Department: Computer Science | Fourth Year\n\n'
          'Task 1: Construct an NFA and minimize its equivalent DFA for identifiers.\n'
          'Task 2: Remove left recursion from the provided expression grammar.\n'
          'Task 3: Compute FIRST and FOLLOW sets and build the LL(1) parse table.',
        ),
      ),
      StudyDocument(
        id: 'cs-doc-5',
        title: 'Artificial Intelligence & Machine Learning Study Guide',
        description: 'Concise Computer Science revision guide summarizing A* search, Bayesian networks, decision trees, and gradient descent.',
        course: 'CS404 Artificial Intelligence',
        university: uni,
        department: 'Computer Science',
        year: '4th Year',
        semester: 'Semester 1',
        category: 'Study Guides',
        fileName: 'CS404_AI_Revision_Guide.pdf',
        fileSize: 1240000,
        ownerId: 'CS-2026-001',
        ownerName: 'Amina Hassan',
        uploadedAt: now.subtract(const Duration(days: 4)),
        status: ReviewStatus.approved,
        downloadCount: 249,
        likeCount: 77,
        previewSnippet:
            '1. Uninformed vs Informed Search (BFS, DFS, A*)\n'
            '2. Adversarial Search & Alpha-Beta Pruning\n'
            '3. Supervised Learning: Regression, Trees & Neural Nets',
      ),
      StudyDocument(
        id: 'cs-pending-1',
        title: 'Discrete Mathematics — Graph Theory Problem Set',
        description: 'Practice assignment on mathematical induction, Eulerian paths, and planar graphs awaiting moderator approval.',
        course: 'CS105 Discrete Math',
        university: uni,
        department: 'Computer Science',
        year: '4th Year',
        semester: 'Semester 1',
        category: 'Assignments',
        fileName: 'CS105_Graph_Theory_Set.txt',
        fileSize: 5400,
        ownerId: 'CS-2026-001',
        ownerName: 'Amina Hassan',
        uploadedAt: now.subtract(const Duration(hours: 2)),
        status: ReviewStatus.pending,
        downloadCount: 0,
        likeCount: 0,
        fileContentBase64: _b64Text(
          'CS105 Discrete Mathematics - Graph Theory Problem Set\n\n'
          '1. Prove by induction that 1 + 2 + ... + n = n(n + 1)/2.\n'
          '2. Prove that K_{3,3} is non-planar using Euler formula.',
        ),
      ),

      // ==================== INFORMATION TECHNOLOGY ====================
      StudyDocument(
        id: 'it-doc-1',
        title: 'Enterprise Network Administration & Subnetting Notes',
        description: 'Information Technology lecture notes covering VLANs, CIDR subnetting, DHCP/DNS configuration, and firewall rules.',
        course: 'IT301 Network Administration',
        university: uni,
        department: 'Information Technology',
        year: '3rd Year',
        semester: 'Semester 1',
        category: 'Lecture Notes',
        fileName: 'IT301_Network_Admin_Notes.txt',
        fileSize: 16200,
        ownerId: 'IT-2026-002',
        ownerName: 'Bereket Tadesse',
        uploadedAt: now.subtract(const Duration(hours: 8)),
        status: ReviewStatus.approved,
        downloadCount: 289,
        likeCount: 81,
        fileContentBase64: _b64Text(
          'IT301 Enterprise Network Administration\n'
          'University: Addis Ababa University | Department: Information Technology\n\n'
          '1. VLSM & CIDR Subnet Planning\n'
          '2. VLAN Trunking (IEEE 802.1Q) & Inter-VLAN Routing\n'
          '3. DHCP Relay, Internal DNS & Active Directory Integration\n'
          '4. Perimeter Firewall ACLs & VPN Tunneling',
        ),
      ),
      StudyDocument(
        id: 'it-doc-2',
        title: 'Database Security & Backup Midterm Exam (2025)',
        description: 'Past Information Technology examination paper covering SQL injection defense, RBAC policies, and disaster recovery.',
        course: 'IT304 Database Administration',
        university: uni,
        department: 'Information Technology',
        year: '3rd Year',
        semester: 'Semester 1',
        category: 'Exams',
        fileName: 'IT304_Database_Security_Midterm.pdf',
        fileSize: 690000,
        ownerId: 'IT-2026-002',
        ownerName: 'Bereket Tadesse',
        uploadedAt: now.subtract(const Duration(days: 2)),
        status: ReviewStatus.approved,
        downloadCount: 315,
        likeCount: 93,
        previewSnippet:
            'Part I: Role-Based Access Control & Principle of Least Privilege\n'
            'Part II: Full, Differential & Incremental Backup Schedules\n'
            'Part III: Parameterized Queries & Audit Logging',
      ),
      StudyDocument(
        id: 'it-doc-3',
        title: 'Cloud Infrastructure & Virtualization Slides',
        description: 'IT presentation slides introducing IaaS/PaaS/SaaS, Docker containers, reverse proxies, and high-availability clusters.',
        course: 'IT310 Cloud Computing',
        university: uni,
        department: 'Information Technology',
        year: '3rd Year',
        semester: 'Semester 2',
        category: 'Slides',
        fileName: 'IT310_Cloud_Virtualization.pptx',
        fileSize: 2890000,
        ownerId: 'IT-2026-002',
        ownerName: 'Bereket Tadesse',
        uploadedAt: now.subtract(const Duration(days: 3)),
        status: ReviewStatus.approved,
        downloadCount: 204,
        likeCount: 58,
        previewSnippet:
            'Module 1: Hypervisors vs Containers\n'
            'Module 2: Load Balancing & Auto-Scaling Groups\n'
            'Module 3: Object Storage & IAM Security Policies',
      ),
      StudyDocument(
        id: 'it-doc-4',
        title: 'IT Project Management — Risk Register Assignment',
        description: 'Practical template and case study for building an IT project charter, WBS, and risk mitigation matrix.',
        course: 'IT208 IT Project Management',
        university: uni,
        department: 'Information Technology',
        year: '2nd Year',
        semester: 'Semester 2',
        category: 'Assignments',
        fileName: 'IT208_Risk_Register_Assignment.txt',
        fileSize: 7800,
        ownerId: 'IT-2026-002',
        ownerName: 'Bereket Tadesse',
        uploadedAt: now.subtract(const Duration(days: 5)),
        status: ReviewStatus.approved,
        downloadCount: 152,
        likeCount: 41,
        fileContentBase64: _b64Text(
          'IT208 IT Project Management - Assignment 2\n'
          'Department: Information Technology\n\n'
          'Prepare a Work Breakdown Structure (WBS) and Risk Register for a\n'
          'campus-wide wireless upgrade covering budget, schedule, and uptime.',
        ),
      ),

      // ==================== SOFTWARE ENGINEERING ====================
      StudyDocument(
        id: 'se-doc-1',
        title: 'Software Architecture & Design Patterns Notes',
        description: 'Software Engineering lecture notes detailing Clean Architecture, SOLID principles, MVVM, Repository, and Observer patterns.',
        course: 'SE204 Software Architecture',
        university: uni,
        department: 'Software Engineering',
        year: '2nd Year',
        semester: 'Semester 2',
        category: 'Lecture Notes',
        fileName: 'SE204_Architecture_Patterns.txt',
        fileSize: 19600,
        ownerId: 'SE-2026-003',
        ownerName: 'Sara Mekonnen',
        uploadedAt: now.subtract(const Duration(hours: 10)),
        status: ReviewStatus.approved,
        downloadCount: 306,
        likeCount: 88,
        fileContentBase64: _b64Text(
          'SE204 Software Architecture & Design Patterns\n'
          'University: Addis Ababa University | Department: Software Engineering\n\n'
          '- SOLID Principles & Dependency Inversion\n'
          '- Layered, Hexagonal, and Clean Architecture\n'
          '- Creational: Factory, Builder, Singleton\n'
          '- Behavioral: Strategy, Observer, Command',
        ),
      ),
      StudyDocument(
        id: 'se-doc-2',
        title: 'Software Testing & QA Final Exam Paper (2025)',
        description: 'Past Software Engineering examination paper covering unit testing, boundary-value analysis, mocking, and CI/CD pipelines.',
        course: 'SE302 Software Testing & QA',
        university: uni,
        department: 'Software Engineering',
        year: '3rd Year',
        semester: 'Semester 1',
        category: 'Exams',
        fileName: 'SE302_Testing_QA_Final_2025.pdf',
        fileSize: 840000,
        ownerId: 'SE-2026-003',
        ownerName: 'Sara Mekonnen',
        uploadedAt: now.subtract(const Duration(days: 2)),
        status: ReviewStatus.approved,
        downloadCount: 267,
        likeCount: 74,
        previewSnippet:
            'Section A: Equivalence Partitioning & Boundary Values\n'
            'Section B: White-Box Path Coverage & Cyclomatic Complexity\n'
            'Section C: Automated Regression & Integration Suites',
      ),
      StudyDocument(
        id: 'se-doc-3',
        title: 'Agile Scrum & Requirements Engineering Slides',
        description: 'Slide deck covering stakeholder interviews, user stories, acceptance criteria, sprint planning, and UML use cases.',
        course: 'SE201 Requirements Engineering',
        university: uni,
        department: 'Software Engineering',
        year: '2nd Year',
        semester: 'Semester 1',
        category: 'Slides',
        fileName: 'SE201_Agile_Requirements.pptx',
        fileSize: 1920000,
        ownerId: 'SE-2026-003',
        ownerName: 'Sara Mekonnen',
        uploadedAt: now.subtract(const Duration(days: 4)),
        status: ReviewStatus.approved,
        downloadCount: 198,
        likeCount: 55,
        previewSnippet:
            'Unit 1: Functional vs Non-Functional Requirements\n'
            'Unit 2: User Stories, Epics & INVEST Criteria\n'
            'Unit 3: Sprint Backlogs, Velocity & Retrospectives',
      ),
      StudyDocument(
        id: 'se-doc-4',
        title: 'DevOps & Git Flow Practical Lab Guide',
        description: 'Step-by-step study guide for branching strategies, pull request reviews, semantic versioning, and automated builds.',
        course: 'SE210 DevOps Foundations',
        university: uni,
        department: 'Software Engineering',
        year: '2nd Year',
        semester: 'Semester 2',
        category: 'Study Guides',
        fileName: 'SE210_DevOps_GitFlow_Guide.txt',
        fileSize: 11200,
        ownerId: 'SE-2026-003',
        ownerName: 'Sara Mekonnen',
        uploadedAt: now.subtract(const Duration(days: 6)),
        status: ReviewStatus.approved,
        downloadCount: 173,
        likeCount: 46,
        fileContentBase64: _b64Text(
          'SE210 DevOps & Git Flow Practical Guide\n'
          'Department: Software Engineering\n\n'
          '1. Feature branches & Conventional Commits\n'
          '2. Pull Request checklists & code review etiquette\n'
          '3. Automated formatting, static analysis, and widget tests in CI',
        ),
      ),
    ];
  }

  Future<void> add(DemoUser actor, StudyDocument document) async {
    if (!canUpload(actor)) {
      throw Exception('Only student accounts can upload academic materials');
    }
    if (actor.id != document.ownerId || actor.name != document.ownerName) {
      throw Exception('You cannot change upload ownership');
    }
    if (actor.university != document.university ||
        actor.department != document.department) {
      throw Exception(
        'Students can only upload materials to their own university and department (${actor.department}).',
      );
    }
    if (actor.year != document.year) {
      throw Exception(
        'Upload academic year must match your student profile (${actor.year}).',
      );
    }
    if (document.status != ReviewStatus.pending) {
      throw Exception('New uploads must remain pending until approved');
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
    final doc = await getById(actor, docId);
    if (doc.status != ReviewStatus.approved && !canManage(actor, doc)) {
      throw Exception('Only approved documents can be downloaded');
    }
    await all();
    final index = _cache!.indexWhere((d) => d.id == docId);
    final updated = _cache![index].copyWith(
      downloadCount: doc.downloadCount + 1,
    );
    _cache![index] = updated;
    await _save();

    final downloaded = await downloadedDocumentIds(actor.id);
    downloaded.add(docId);
    await _writeIdSet('$_downloadedPrefix${actor.id}', downloaded);
    return updated;
  }

  Future<Set<String>> savedDocumentIds(String userId) =>
      _readIdSet('$_savedPrefix$userId');

  Future<bool> toggleSaved(DemoUser actor, String docId) async {
    await getById(actor, docId);
    final saved = await savedDocumentIds(actor.id);
    final isNowSaved = !saved.contains(docId);
    if (isNowSaved) {
      saved.add(docId);
    } else {
      saved.remove(docId);
    }
    await _writeIdSet('$_savedPrefix${actor.id}', saved);
    return isNowSaved;
  }

  Future<Set<String>> likedDocumentIds(String userId) =>
      _readIdSet('$_likedPrefix$userId');

  Future<bool> toggleLike(DemoUser actor, String docId) async {
    await getById(actor, docId);
    await all();
    final index = _cache!.indexWhere((d) => d.id == docId);
    final liked = await likedDocumentIds(actor.id);
    final isNowLiked = !liked.contains(docId);
    if (isNowLiked) {
      liked.add(docId);
    } else {
      liked.remove(docId);
    }
    await _writeIdSet('$_likedPrefix${actor.id}', liked);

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
    _departmentsCache = List<String>.from(AcademicCatalog.defaultDepartments);
    await _save();
    await _saveDepartments();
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

bool canAccess(DemoUser? user, StudyDocument doc) {
  if (user == null) return false;
  if (user.role == UserRole.admin) return true;
  final sameScope =
      doc.university == user.university && doc.department == user.department;
  if (!sameScope) return false;
  return doc.status == ReviewStatus.approved || doc.ownerId == user.id;
}

bool canUpload(DemoUser? u) => u?.role == UserRole.student;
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
