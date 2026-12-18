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

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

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

  testWidgets('student post-login dashboard, navigation, bookmark, and details work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await DocumentDemo.instance.reset();
    final auth = AuthController(AuthRepository());
    await auth.signIn('student@studyshare.demo', 'StudentDemo123');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const StudyHome(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Dashboard welcome, quick action, categories, and sections
    expect(find.textContaining('Amina'), findsWidgets);
    expect(find.text('Share Your Study Material'), findsOneWidget);
    expect(find.text('Browse Categories'), findsOneWidget);
    expect(find.text('Recommended for You'), findsOneWidget);

    // All 5 bottom navigation labels present
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Upload'), findsWidgets);
    expect(find.text('Saved'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Navigate to Explore and search
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Library'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Database');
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

    await tester.ensureVisible(find.text('Preview'));
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Document Preview'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Download'));
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    expect(find.text('290'), findsOneWidget);

    // Switch to Saved tab and verify bookmarked item appears
    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    expect(find.text('Saved Library'), findsOneWidget);
    expect(
      find.text('Database Normalization & Indexing Slides'),
      findsOneWidget,
    );

    // Switch to Upload tab (student allowed)
    await tester.tap(find.text('Upload').last);
    await tester.pumpAndSettle();
    expect(find.text('Upload Resource'), findsOneWidget);

    // Switch to Profile tab and open My Uploads
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Amina Student'), findsOneWidget);
    expect(find.text('Computer Science'), findsOneWidget);

    await tester.ensureVisible(find.text('My Uploads'));
    await tester.tap(find.text('My Uploads'));
    await tester.pumpAndSettle();
    expect(find.text('Discrete Mathematics — Logic & Graph Theory Problem Set'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin moderation queue and upload role guard work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await DocumentDemo.instance.reset();
    final auth = AuthController(AuthRepository());
    await auth.signIn('admin@studyshare.demo', 'AdminDemo123');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const StudyHome(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Moderation Queue'), findsOneWidget);
    expect(find.text('Pending Review'), findsOneWidget);

    // Upload tab shows role restriction notice for admin
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(
      find.text('Administrator Accounts Review Submissions'),
      findsOneWidget,
    );

    // Open Review Queue and approve pending document
    await tester.tap(find.text('Open Review Queue'));
    await tester.pumpAndSettle();
    expect(find.text('Review Queue'), findsOneWidget);
    expect(
      find.text('Discrete Mathematics — Logic & Graph Theory Problem Set'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Approve'));
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('All Caught Up'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
