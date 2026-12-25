import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:studyshare_app/core/theme/app_theme.dart';
import 'package:studyshare_app/features/auth/application/auth_controller.dart';
import 'package:studyshare_app/features/auth/data/auth_repository.dart';
import 'package:studyshare_app/features/documents/document_demo.dart';
import 'package:studyshare_app/features/documents/study_home.dart';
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

  testWidgets('auth screens render and navigate at a compact phone size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Continue with Google'), findsNothing);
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

    expect(find.text('Join StudyShare'), findsOneWidget);
    expect(find.text('Department'), findsOneWidget);
    expect(find.text('Academic Year'), findsOneWidget);
    expect(find.text('Terms and Conditions'), findsOneWidget);
    expect(find.text('Confirm Password'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'student post-login dashboard, explore, details, preview, download, saved, and back nav work',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await DocumentDemo.instance.reset();
      final auth = AuthController(AuthRepository());
      await auth.signIn('student@studyshare.demo', 'StudentDemo123');

      await tester.pumpWidget(buildTestHost(auth: auth));
      await tester.pumpAndSettle();

      // Dashboard welcome, quick action, categories, and sections
      expect(find.textContaining('Amina'), findsWidgets);
      expect(find.text('Share Your Study Material'), findsOneWidget);
      expect(find.text('Browse Categories'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Recommended for You'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Recommended for You'), findsOneWidget);

      // All 5 bottom navigation labels present
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Upload'), findsWidgets);
      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Navigate to Explore and search
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Explore Library'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Database');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(
        find.text('Database Normalization & Indexing Slides'),
        findsOneWidget,
      );

      // Open document details, bookmark, preview, and download
      await tester.tap(find.text('Database Normalization & Indexing Slides'));
      await tester.pumpAndSettle();
      expect(find.text('Resource Details'), findsOneWidget);
      expect(find.text('289'), findsOneWidget);

      await tester.tap(find.byTooltip('Bookmark'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Preview'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();
      expect(find.text('Document Preview'), findsOneWidget);
      await tester.tap(find.byTooltip('Close preview'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(find.text('290'), findsOneWidget);
      expect(
        testFilePicker.lastSavedFileName,
        'Database_Normalization_Indexing_StudyShare_Summary.txt',
      );
      expect(testFilePicker.lastSavedBytes, isNotEmpty);

      // System back from Document Details returns to Explore
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Explore Library'), findsOneWidget);

      // System back from non-Home tab returns to Home
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Share Your Study Material'), findsOneWidget);

      // Switch to Alerts (Notifications) tab
      await tester.tap(find.text('Alerts'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);

      // Switch to Profile tab, check Saved Library and My Uploads
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Amina Student'), findsOneWidget);
      expect(find.text('Computer Science'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Saved Library'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Saved Library'));
      await tester.pumpAndSettle();
      expect(
        find.text('Database Normalization & Indexing Slides'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('My Uploads'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('My Uploads'));
      await tester.pumpAndSettle();
      expect(
        find.text('Discrete Mathematics — Logic & Graph Theory Problem Set'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'lecturer upload permissions, pending policy, and file byte persistence work',
    (tester) async {
      await DocumentDemo.instance.reset();
      final auth = AuthController(AuthRepository());
      final lecturer = await auth.signIn(
        'lecturer@studyshare.demo',
        'LecturerDemo123',
      );
      expect(lecturer, isNotNull);
      expect(canUpload(lecturer), isTrue);
      expect(canReview(lecturer), isFalse);

      final doc = StudyDocument(
        id: 'lec-doc-1',
        title: 'Distributed Systems Lecture 1',
        description: 'Clock sync and Raft consensus notes',
        course: 'ENG401 Distributed Systems',
        department: 'Engineering',
        year: '4th Year',
        category: 'Lecture Notes',
        fileName: 'Distributed_Systems_L1.txt',
        fileSize: 128,
        ownerId: lecturer!.id,
        ownerName: lecturer.name,
        uploadedAt: DateTime.now(),
        status: ReviewStatus.pending,
        fileContentBase64: base64Encode(
          utf8.encode('Lamport clocks and Raft leader election walkthrough.'),
        ),
      );

      await DocumentDemo.instance.add(lecturer, doc);
      final all = await DocumentDemo.instance.all();
      final stored = all.firstWhere((d) => d.id == 'lec-doc-1');
      expect(stored.status, ReviewStatus.pending);
      expect(
        stored.extractReadableText(),
        'Lamport clocks and Raft leader election walkthrough.',
      );

      // Lecturer cannot approve their own or any submission
      await expectLater(
        DocumentDemo.instance.review(
          lecturer,
          'lec-doc-1',
          ReviewStatus.approved,
        ),
        throwsException,
      );

      // Render lecturer Upload UI at 360x800 and verify upload form is enabled
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestHost(auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Upload').last);
      await tester.pumpAndSettle();
      expect(find.text('Upload Resource'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Submit for Review'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Submit for Review'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'admin moderation queue updates immediately at compact 320x640 size',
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

      expect(find.text('Moderation Queue'), findsOneWidget);
      expect(find.text('Pending Review'), findsOneWidget);
      expect(find.text('Review'), findsWidgets);

      // Open Review Queue via bottom navigation
      await tester.tap(find.text('Review').last);
      await tester.pumpAndSettle();
      expect(find.text('Review Queue'), findsOneWidget);
      expect(
        find.text('Discrete Mathematics — Logic & Graph Theory Problem Set'),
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
      await auth.signIn('student@studyshare.demo', 'StudentDemo123');
      final themeController = ThemeController();
      await themeController.setMode(ThemeMode.dark);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: buildTestHost(auth: auth, themeController: themeController),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Browse Categories'), findsOneWidget);
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Explore Library'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'student UI upload preserves file bytes, admin rejects with reason, and logout works at 412x915',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await DocumentDemo.instance.reset();
      final auth = AuthController(AuthRepository());
      await auth.signIn('student@studyshare.demo', 'StudentDemo123');

      final uploadedBytes = Uint8List.fromList(
        utf8.encode('Linear Algebra Eigenvectors & Diagonalization Notes'),
      );
      testFilePicker.nextPickResult = FilePickerResult([
        PlatformFile(
          name: 'Linear_Algebra_Eigenvalues.txt',
          size: uploadedBytes.length,
          bytes: uploadedBytes,
        ),
      ]);

      await tester.pumpWidget(buildTestHost(auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Upload').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Browse Files'));
      await tester.pumpAndSettle();
      expect(find.text('Linear_Algebra_Eigenvalues.txt'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g., CS201 Data Structures'),
        'MATH202 Linear Algebra',
      );
      await tester.tap(find.text('Select resource category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lecture Notes').last);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Submit for Review'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Submit for Review'));
      await tester.pumpAndSettle();

      // Redirected to My Uploads with pending submission
      expect(find.text('My Uploads'), findsOneWidget);
      expect(find.text('Linear Algebra Eigenvalues'), findsOneWidget);

      // Verify uploaded bytes persisted
      final docs = await DocumentDemo.instance.all();
      final created = docs.firstWhere(
        (d) => d.title == 'Linear Algebra Eigenvalues',
      );
      expect(created.status, ReviewStatus.pending);
      expect(
        created.extractReadableText(),
        'Linear Algebra Eigenvectors & Diagonalization Notes',
      );

      // Admin rejects with reason
      final adminAuth = AuthController(AuthRepository());
      final admin = await adminAuth.signIn(
        'admin@studyshare.demo',
        'AdminDemo123',
      );
      await DocumentDemo.instance.review(
        admin!,
        created.id,
        ReviewStatus.rejected,
        'Include semester code in title.',
      );
      final updatedDocs = await DocumentDemo.instance.all();
      final rejected = updatedDocs.firstWhere((d) => d.id == created.id);
      expect(rejected.status, ReviewStatus.rejected);
      expect(rejected.reason, 'Include semester code in title.');

      // Logout flow from Profile confirmation dialog
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Sign Out'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out of StudyShare?'), findsOneWidget);
      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();
      expect(auth.currentUser, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
