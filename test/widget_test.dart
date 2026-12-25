import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:studyshare_app/core/constants/academic_catalog.dart';
import 'package:studyshare_app/core/theme/app_theme.dart';
import 'package:studyshare_app/features/auth/application/auth_controller.dart';
import 'package:studyshare_app/features/auth/data/auth_repository.dart';
import 'package:studyshare_app/features/documents/document_demo.dart';
import 'package:studyshare_app/features/documents/study_home.dart';
import 'package:studyshare_app/features/documents/views/profile_and_secondary_views.dart';
import 'package:studyshare_app/main.dart';

class _TestFilePicker extends FilePicker {
  String? lastSavedFileName;
  Uint8List? lastSavedBytes;
  FilePickerResult? nextPickResult;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => nextPickResult;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    lastSavedFileName = fileName;
    lastSavedBytes = bytes;
    return '/tmp/$fileName';
  }
}

void main() {
  late _TestFilePicker testFilePicker;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    testFilePicker = _TestFilePicker();
    FilePicker.platform = testFilePicker;
  });

  Widget buildTestHost({
    required AuthController auth,
    ThemeController? themeController,
  }) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: themeController ?? ThemeController()),
    ],
    child: Consumer<ThemeController>(
      builder: (context, theme, _) => MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        home: const StudyHome(),
      ),
    ),
  );

  testWidgets('student-only registration screen renders all required fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Send Reset Link'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'student@example.edu');
    await tester.ensureVisible(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No email has been sent.'), findsOneWidget);
    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Student Registration'), findsOneWidget);
    expect(find.text('University'), findsNothing); // default value shown
    expect(find.text(AcademicCatalog.defaultUniversity), findsOneWidget);
    expect(find.text('Department'), findsOneWidget);
    expect(find.text('Academic Year'), findsOneWidget);
    expect(find.text('Semester'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Terms and Conditions'), findsOneWidget);
    expect(find.textContaining('Lecturer'), findsNothing);
    expect(find.textContaining('Administrator'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  test('department access, upload ownership, pending privacy, persistence, and admin RBAC are enforced in data layer', () async {
    await DocumentDemo.instance.reset();
    final repo = AuthRepository();

    // Register a new CS student and verify role is strictly student
    final newCs = await repo.signUp(
      name: 'Dawit Kebede',
      email: 'dawit.cs@studyshare.demo',
      university: AcademicCatalog.defaultUniversity,
      department: 'Computer Science',
      year: '4th Year',
      semester: 'Semester 1',
      password: 'Password123',
    );
    expect(newCs.role, UserRole.student);
    expect(newCs.department, 'Computer Science');

    // Simulate app restart with fresh AuthRepository instance
    await repo.signIn(
      email: 'dawit.cs@studyshare.demo',
      password: 'Password123',
    );
    final restartedRepo = AuthRepository();
    final restored = await restartedRepo.restoreSession();
    expect(restored?.id, newCs.id);
    expect(restored?.department, 'Computer Science');
    expect(restored?.university, AcademicCatalog.defaultUniversity);
    expect(restored?.semester, 'Semester 1');

    final csDemo = await repo.signIn(
      email: 'cs.student@studyshare.demo',
      password: 'StudentDemo123',
    );
    final itDemo = await repo.signIn(
      email: 'it.student@studyshare.demo',
      password: 'StudentDemo123',
    );
    final seDemo = await repo.signIn(
      email: 'se.student@studyshare.demo',
      password: 'StudentDemo123',
    );
    final admin = await repo.signIn(
      email: 'admin@studyshare.demo',
      password: 'AdminDemo123',
    );

    // Each student only sees their own department
    final csVisible = await DocumentDemo.instance.visibleTo(csDemo);
    final itVisible = await DocumentDemo.instance.visibleTo(itDemo);
    final seVisible = await DocumentDemo.instance.visibleTo(seDemo);

    expect(csVisible.every((d) => d.department == 'Computer Science'), isTrue);
    expect(
      itVisible.every((d) => d.department == 'Information Technology'),
      isTrue,
    );
    expect(
      seVisible.every((d) => d.department == 'Software Engineering'),
      isTrue,
    );

    // Pending document by csDemo is hidden from newCs (different uploader, same dept)
    final newCsVisible = await DocumentDemo.instance.visibleTo(newCs);
    expect(newCsVisible.any((d) => d.id == 'cs-pending-1'), isFalse);
    expect(csVisible.any((d) => d.id == 'cs-pending-1'), isTrue);

    // Cross-department direct access, search, download, save, and like are denied
    await expectLater(
      DocumentDemo.instance.getById(itDemo, 'cs-doc-1'),
      throwsException,
    );
    await expectLater(
      DocumentDemo.instance.recordDownload(itDemo, 'cs-doc-1'),
      throwsException,
    );
    await expectLater(
      DocumentDemo.instance.toggleSaved(itDemo, 'cs-doc-1'),
      throwsException,
    );
    await expectLater(
      DocumentDemo.instance.toggleLike(itDemo, 'cs-doc-1'),
      throwsException,
    );
    final crossSearch = await DocumentDemo.instance.search(
      itDemo,
      query: 'Compiler',
      department: 'Computer Science',
    );
    expect(crossSearch, isEmpty);

    // Students cannot spoof ownership, department, university, or approved status
    await expectLater(
      DocumentDemo.instance.add(
        newCs,
        StudyDocument(
          id: 'spoof-dept',
          title: 'Spoofed IT Doc',
          description: '',
          course: 'IT101',
          university: newCs.university,
          department: 'Information Technology',
          year: newCs.year,
          category: 'Lecture Notes',
          fileName: 'spoof.txt',
          fileSize: 100,
          ownerId: newCs.id,
          ownerName: newCs.name,
          uploadedAt: DateTime.now(),
          status: ReviewStatus.pending,
        ),
      ),
      throwsException,
    );
    await expectLater(
      DocumentDemo.instance.add(
        newCs,
        StudyDocument(
          id: 'spoof-owner',
          title: 'Spoofed Owner',
          description: '',
          course: 'CS401',
          university: newCs.university,
          department: newCs.department,
          year: newCs.year,
          category: 'Lecture Notes',
          fileName: 'spoof.txt',
          fileSize: 100,
          ownerId: csDemo.id,
          ownerName: csDemo.name,
          uploadedAt: DateTime.now(),
          status: ReviewStatus.pending,
        ),
      ),
      throwsException,
    );
    await expectLater(
      DocumentDemo.instance.add(
        newCs,
        StudyDocument(
          id: 'spoof-approved',
          title: 'Bypass Moderation',
          description: '',
          course: 'CS401',
          university: newCs.university,
          department: newCs.department,
          year: newCs.year,
          category: 'Lecture Notes',
          fileName: 'spoof.txt',
          fileSize: 100,
          ownerId: newCs.id,
          ownerName: newCs.name,
          uploadedAt: DateTime.now(),
          status: ReviewStatus.approved,
        ),
      ),
      throwsException,
    );

    // Students cannot review or manage departments
    await expectLater(
      DocumentDemo.instance.review(
        csDemo,
        'cs-pending-1',
        ReviewStatus.approved,
      ),
      throwsException,
    );
    await expectLater(
      DocumentDemo.instance.addDepartment(csDemo, 'Data Science'),
      throwsException,
    );

    // Admin can manage departments
    await DocumentDemo.instance.addDepartment(admin, 'Data Science');
    expect(await DocumentDemo.instance.departments(), contains('Data Science'));
    await DocumentDemo.instance.removeDepartment(admin, 'Data Science');
    expect(
      await DocumentDemo.instance.departments(),
      isNot(contains('Data Science')),
    );
  });

  testWidgets(
    'full 11-step live demo flow: CS dashboard, upload, pending, admin approve, IT isolation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await DocumentDemo.instance.reset();
      final auth = AuthController(AuthRepository());

      // 1. Register new CS student & log in
      final newStudent = await auth.signUp(
        name: 'Hana Alemu',
        email: 'hana.cs@studyshare.demo',
        university: AcademicCatalog.defaultUniversity,
        department: 'Computer Science',
        year: '4th Year',
        semester: 'Semester 1',
        password: 'Password123',
      );
      expect(newStudent?.role, UserRole.student);
      await auth.signIn('hana.cs@studyshare.demo', 'Password123');

      // 2. Display CS department dashboard
      await tester.pumpWidget(buildTestHost(auth: auth));
      await tester.pumpAndSettle();

      expect(find.text('Computer Science Department'), findsOneWidget);
      expect(find.textContaining('Welcome, Hana'), findsOneWidget);
      expect(find.textContaining('Enterprise Network'), findsNothing);
      expect(find.textContaining('Software Architecture'), findsNothing);

      // 3. Search & preview CS material
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('CS Library'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Algorithms');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(
        find.text('Data Structures & Algorithms — Complete Lecture Notes'),
        findsOneWidget,
      );
      await tester.tap(
        find.text('Data Structures & Algorithms — Complete Lecture Notes'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();
      expect(find.text('Document Preview'), findsOneWidget);
      expect(
        find.textContaining('Module 1: Asymptotic Analysis'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close preview'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(testFilePicker.lastSavedFileName, 'CS201_DSA_Lecture_Notes.txt');
      expect(testFilePicker.lastSavedBytes, isNotEmpty);

      // 4. Upload a new CS document (auto-assigned department & profile)
      await tester.tap(find.text('Upload'));
      await tester.pumpAndSettle();
      expect(find.text('Uploading to Computer Science'), findsOneWidget);

      final bytes = Uint8List.fromList(
        utf8.encode('Distributed Consensus & Raft Walkthrough for CS405.'),
      );
      testFilePicker.nextPickResult = FilePickerResult([
        PlatformFile(
          name: 'CS405_Raft_Notes.txt',
          size: bytes.length,
          bytes: bytes,
        ),
      ]);
      await tester.tap(find.text('Browse Files'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g., CS401 Compiler Design'),
        'CS405 Distributed Systems',
      );
      await tester.scrollUntilVisible(
        find.text('Select resource category'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lecture Notes').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Submit for Review'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Submit for Review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit for Review'));
      await tester.pumpAndSettle();

      // 5. Show pending status in My Uploads
      expect(find.text('My Uploads'), findsOneWidget);
      expect(find.text('CS405 Raft Notes'), findsOneWidget);
      expect(find.text('Pending'), findsWidgets);

      // 6 & 7. Admin approves the document
      final admin = await auth.signIn('admin@studyshare.demo', 'AdminDemo123');
      final allDocs = await DocumentDemo.instance.all();
      final uploaded = allDocs.firstWhere((d) => d.title == 'CS405 Raft Notes');
      expect(uploaded.status, ReviewStatus.pending);
      expect(uploaded.department, 'Computer Science');
      expect(uploaded.ownerId, newStudent!.id);

      await DocumentDemo.instance.review(
        admin!,
        uploaded.id,
        ReviewStatus.approved,
      );

      // 8 & 9. CS student sees newly approved document
      final csAfter = await auth.signIn(
        'hana.cs@studyshare.demo',
        'Password123',
      );
      final csDocsAfter = await DocumentDemo.instance.visibleTo(csAfter!);
      expect(
        csDocsAfter.any(
          (d) => d.id == uploaded.id && d.status == ReviewStatus.approved,
        ),
        isTrue,
      );

      // 10 & 11. IT student cannot see or directly open the CS document
      final itStudent = await auth.signIn(
        'it.student@studyshare.demo',
        'StudentDemo123',
      );
      final itDocs = await DocumentDemo.instance.visibleTo(itStudent!);
      expect(itDocs.any((d) => d.id == uploaded.id), isFalse);

      await tester.pumpWidget(
        MultiProvider(
          key: const ValueKey('it-direct-details'),
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: ThemeController()),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: DocumentDetailsView(
                user: itStudent,
                document: uploaded,
                isSaved: false,
                isLiked: false,
                isDownloaded: false,
                onBack: () {},
                onToggleSave: () {},
                onToggleLike: () {},
                onDownload: () async {},
                onDelete: () async {},
                onAdminReview: (_) async {},
                onMessage: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Access denied: department restriction.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'admin moderation queue approves pending CS upload and reaches All Caught Up at 320x640',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await DocumentDemo.instance.reset();
      final auth = AuthController(AuthRepository());
      await auth.signIn('admin@studyshare.demo', 'AdminDemo123');

      await tester.pumpWidget(buildTestHost(auth: auth));
      await tester.pumpAndSettle();

      expect(find.text('Moderation Dashboard'), findsOneWidget);
      await tester.tap(find.text('Review').last);
      await tester.pumpAndSettle();
      expect(find.text('Review Queue'), findsOneWidget);
      expect(
        find.text('Discrete Mathematics — Graph Theory Problem Set'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Approve'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      expect(find.text('All Caught Up'), findsOneWidget);
      expect(
        find.text('There are no pending documents to review.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tablet layout, dark mode, and 1.3x text scaling render without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await DocumentDemo.instance.reset();
      final auth = AuthController(AuthRepository());
      await auth.signIn('se.student@studyshare.demo', 'StudentDemo123');
      final themeController = ThemeController();
      await themeController.setMode(ThemeMode.dark);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: buildTestHost(auth: auth, themeController: themeController),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Software Engineering Department'), findsOneWidget);
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('SE Library'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
