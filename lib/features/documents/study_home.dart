import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../auth/application/auth_controller.dart';
import '../auth/data/auth_repository.dart';
import 'document_demo.dart';
import 'views/explore_view.dart';
import 'views/home_dashboard_view.dart';
import 'views/profile_and_secondary_views.dart';
import 'views/saved_view.dart';
import 'views/upload_view.dart';
import 'widgets/common_states.dart';

enum _SecondaryView { none, notifications, myUploads, moderation }

class _WorkspaceSnapshot {
  const _WorkspaceSnapshot({
    required this.documents,
    required this.savedIds,
    required this.likedIds,
    required this.downloadedIds,
    required this.readNotificationIds,
  });

  final List<StudyDocument> documents;
  final Set<String> savedIds;
  final Set<String> likedIds;
  final Set<String> downloadedIds;
  final Set<String> readNotificationIds;
}

class StudyHome extends StatefulWidget {
  const StudyHome({super.key});

  @override
  State<StudyHome> createState() => _StudyHomeState();
}

class _StudyHomeState extends State<StudyHome> {
  static const _departments = [
    'Computer Science',
    'Engineering',
    'Business',
    'Medicine',
    'Law',
    'Arts & Humanities',
    'Natural Sciences',
    'Other',
  ];

  static const _years = [
    '2025/2026',
    '2024/2025',
    '2023/2024',
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    'Graduate',
    'Staff',
  ];

  final _searchController = TextEditingController();
  late Future<_WorkspaceSnapshot> _workspaceFuture;
  String? _loadedUserId;

  int _tab = 0;
  _SecondaryView _secondaryView = _SecondaryView.none;
  StudyDocument? _selectedDocument;

  String _category = 'All';
  String _fileType = 'All';
  String? _department;
  String? _year;
  String _sort = 'Newest';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthController>().currentUser;
    if (user != null && user.id != _loadedUserId) {
      _loadedUserId = user.id;
      _workspaceFuture = _loadWorkspace(user.id);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<_WorkspaceSnapshot> _loadWorkspace(String userId) async {
    final results = await Future.wait([
      DocumentDemo.instance.all(),
      DocumentDemo.instance.savedDocumentIds(userId),
      DocumentDemo.instance.likedDocumentIds(userId),
      DocumentDemo.instance.downloadedDocumentIds(userId),
      DocumentDemo.instance.readNotificationIds(),
    ]);
    return _WorkspaceSnapshot(
      documents: results[0] as List<StudyDocument>,
      savedIds: results[1] as Set<String>,
      likedIds: results[2] as Set<String>,
      downloadedIds: results[3] as Set<String>,
      readNotificationIds: results[4] as Set<String>,
    );
  }

  Future<void> _refresh(DemoUser user) async {
    final future = _loadWorkspace(user.id);
    setState(() => _workspaceFuture = future);
    await future;
  }

  void _reload(DemoUser user) {
    setState(() => _workspaceFuture = _loadWorkspace(user.id));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/login');
      });
      return const Scaffold();
    }

    return FutureBuilder<_WorkspaceSnapshot>(
      future: _workspaceFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.lavender,
            body: SafeArea(
              child: ErrorStateView(
                message: 'Could not load study materials: ${snapshot.error}',
                onRetry: () => _reload(user),
              ),
            ),
            bottomNavigationBar: _bottomNavigation(user),
          );
        }

        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: AppColors.lavender,
            body: const SafeArea(child: LoadingStateView()),
            bottomNavigationBar: _bottomNavigation(user),
          );
        }

        final data = snapshot.data!;
        final activeDoc = _resolveSelectedDocument(data.documents);
        final unreadCount = _unreadNotificationCount(
          user,
          data.documents,
          data.readNotificationIds,
        );

        final body = activeDoc != null
            ? DocumentDetailsView(
                user: user,
                document: activeDoc,
                isSaved: data.savedIds.contains(activeDoc.id),
                isLiked: data.likedIds.contains(activeDoc.id),
                isDownloaded: data.downloadedIds.contains(activeDoc.id),
                onBack: () => setState(() => _selectedDocument = null),
                onToggleSave: () => _toggleSave(user, activeDoc),
                onToggleLike: () => _toggleLike(user, activeDoc),
                onDownload: () => _downloadDocument(user, activeDoc),
                onDelete: () => _deleteDocument(user, activeDoc),
                onAdminReview: (action) => _review(activeDoc, user, action),
                onMessage: _message,
              )
            : switch (_secondaryView) {
                _SecondaryView.notifications => NotificationsView(
                  user: user,
                  documents: data.documents,
                  onBack: () =>
                      setState(() => _secondaryView = _SecondaryView.none),
                  onMarkedRead: () => _reload(user),
                  onOpenDocument: _openDocument,
                ),
                _SecondaryView.myUploads => MyUploadsView(
                  user: user,
                  documents: data.documents,
                  savedIds: data.savedIds,
                  likedIds: data.likedIds,
                  downloadedIds: data.downloadedIds,
                  onBack: () =>
                      setState(() => _secondaryView = _SecondaryView.none),
                  onOpenUpload: () => _selectTab(2, user),
                  onOpenDocument: _openDocument,
                  onToggleSave: (doc) => _toggleSave(user, doc),
                  onToggleLike: (doc) => _toggleLike(user, doc),
                ),
                _SecondaryView.moderation => ModerationQueueView(
                  user: user,
                  documents: data.documents,
                  onBack: () =>
                      setState(() => _secondaryView = _SecondaryView.none),
                  onOpenDocument: _openDocument,
                  onAdminReview: (doc, action) => _review(doc, user, action),
                ),
                _SecondaryView.none => _tabPage(user, data, unreadCount),
              };

        return Scaffold(
          backgroundColor: AppColors.lavender,
          body: SafeArea(child: body),
          bottomNavigationBar: _bottomNavigation(user),
        );
      },
    );
  }

  StudyDocument? _resolveSelectedDocument(List<StudyDocument> docs) {
    final selected = _selectedDocument;
    if (selected == null) return null;
    for (final doc in docs) {
      if (doc.id == selected.id) return doc;
    }
    return null;
  }

  int _unreadNotificationCount(
    DemoUser user,
    List<StudyDocument> docs,
    Set<String> readIds,
  ) {
    final relevant = user.role == UserRole.admin
        ? docs.where((d) => d.status == ReviewStatus.pending)
        : docs.where((d) => d.ownerId == user.id);
    return relevant
        .where((doc) => !readIds.contains('${doc.id}:${doc.status.name}'))
        .length;
  }

  Widget _tabPage(
    DemoUser user,
    _WorkspaceSnapshot data,
    int unreadNotificationsCount,
  ) => switch (_tab) {
    0 => HomeDashboardView(
      user: user,
      documents: data.documents,
      savedIds: data.savedIds,
      likedIds: data.likedIds,
      downloadedIds: data.downloadedIds,
      unreadNotificationsCount: unreadNotificationsCount,
      onRefresh: () => _refresh(user),
      onOpenSearch: () => setState(() {
        _tab = 1;
        _secondaryView = _SecondaryView.none;
        _selectedDocument = null;
      }),
      onSelectCategory: (cat) => setState(() {
        _category = cat;
        _tab = 1;
        _secondaryView = _SecondaryView.none;
        _selectedDocument = null;
      }),
      onOpenUpload: () => _selectTab(2, user),
      onOpenSaved: () => _selectTab(3, user),
      onOpenMyUploads: () => setState(() {
        _secondaryView = _SecondaryView.myUploads;
        _selectedDocument = null;
      }),
      onOpenModeration: () => setState(() {
        _secondaryView = _SecondaryView.moderation;
        _selectedDocument = null;
      }),
      onOpenProfile: () => _selectTab(4, user),
      onOpenNotifications: () => setState(() {
        _secondaryView = _SecondaryView.notifications;
        _selectedDocument = null;
      }),
      onOpenExploreSorted: (sort) => setState(() {
        _sort = sort;
        _tab = 1;
        _secondaryView = _SecondaryView.none;
        _selectedDocument = null;
      }),
      onOpenDocument: _openDocument,
      onToggleSave: (doc) => _toggleSave(user, doc),
      onToggleLike: (doc) => _toggleLike(user, doc),
      onAdminReview: (doc, action) => _review(doc, user, action),
    ),
    1 => ExploreView(
      user: user,
      documents: data.documents,
      savedIds: data.savedIds,
      likedIds: data.likedIds,
      downloadedIds: data.downloadedIds,
      searchController: _searchController,
      selectedCategory: _category,
      selectedFileType: _fileType,
      selectedDepartment: _department,
      selectedYear: _year,
      selectedSort: _sort,
      departments: _departments,
      years: _years,
      onSearchChanged: (_) => setState(() {}),
      onCategoryChanged: (val) => setState(() => _category = val),
      onFileTypeChanged: (val) => setState(() => _fileType = val),
      onDepartmentChanged: (val) => setState(() => _department = val),
      onYearChanged: (val) => setState(() => _year = val),
      onSortChanged: (val) => setState(() => _sort = val),
      onResetFilters: () => setState(() {
        _searchController.clear();
        _category = 'All';
        _fileType = 'All';
        _department = null;
        _year = null;
        _sort = 'Newest';
      }),
      onRefresh: () => _refresh(user),
      onOpenDocument: _openDocument,
      onToggleSave: (doc) => _toggleSave(user, doc),
      onToggleLike: (doc) => _toggleLike(user, doc),
      onAdminReview: (doc, action) => _review(doc, user, action),
      onBack: () => _selectTab(0, user),
    ),
    2 => UploadMaterialView(
      user: user,
      departments: _departments,
      years: _years,
      onSubmitted: () {
        _reload(user);
        setState(() {
          _secondaryView = _SecondaryView.myUploads;
          _selectedDocument = null;
        });
        _message(
          'Submitted for review! Track approval status in My Uploads.',
        );
      },
      onBack: () => _selectTab(0, user),
      onExplore: () => _selectTab(1, user),
      onOpenModeration: () => setState(() {
        _secondaryView = _SecondaryView.moderation;
        _selectedDocument = null;
      }),
    ),
    3 => SavedResourcesView(
      user: user,
      documents: data.documents,
      savedIds: data.savedIds,
      likedIds: data.likedIds,
      downloadedIds: data.downloadedIds,
      onRefresh: () => _refresh(user),
      onOpenDocument: _openDocument,
      onToggleSave: (doc) => _toggleSave(user, doc),
      onToggleLike: (doc) => _toggleLike(user, doc),
      onExplore: () => _selectTab(1, user),
      onBack: () => _selectTab(0, user),
    ),
    _ => ProfileView(
      user: user,
      documents: data.documents,
      savedCount: data.savedIds.length,
      unreadNotificationsCount: unreadNotificationsCount,
      onOpenMyUploads: () => setState(() {
        _secondaryView = _SecondaryView.myUploads;
        _selectedDocument = null;
      }),
      onOpenModeration: () => setState(() {
        _secondaryView = _SecondaryView.moderation;
        _selectedDocument = null;
      }),
      onOpenSaved: () => _selectTab(3, user),
      onOpenNotifications: () => setState(() {
        _secondaryView = _SecondaryView.notifications;
        _selectedDocument = null;
      }),
      onShowInfo: _showInfo,
      onLogout: _logout,
      onBack: () => _selectTab(0, user),
    ),
  };

  Widget _bottomNavigation(DemoUser user) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 66,
        child: Row(
          children: [
            _navItem(
              0,
              Icons.home_outlined,
              Icons.home_rounded,
              'Home',
              user,
            ),
            _navItem(
              1,
              Icons.explore_outlined,
              Icons.explore_rounded,
              'Explore',
              user,
            ),
            _uploadNavItem(user),
            _navItem(
              3,
              Icons.bookmark_border_rounded,
              Icons.bookmark_rounded,
              'Saved',
              user,
            ),
            _navItem(
              4,
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Profile',
              user,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _navItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
    DemoUser user,
  ) {
    final selected =
        _tab == index &&
        _secondaryView == _SecondaryView.none &&
        _selectedDocument == null;
    final color = selected ? AppColors.purple : AppColors.muted;

    return Expanded(
      child: InkWell(
        onTap: () => _selectTab(index, user),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? AppColors.surfaceTint : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(selected ? activeIcon : icon, size: 22, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(
                fontSize: 11.5,
                height: 1.15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadNavItem(DemoUser user) {
    final selected =
        _tab == 2 &&
        _secondaryView == _SecondaryView.none &&
        _selectedDocument == null;
    return Expanded(
      child: InkWell(
        onTap: () => _selectTab(2, user),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppColors.deepPurple : AppColors.purple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.cloud_upload_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Upload',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(
                fontSize: 11.5,
                height: 1.15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? AppColors.purple : AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectTab(int index, DemoUser user) {
    if (index == 2 && user.role != UserRole.student) {
      setState(() {
        _tab = 2;
        _secondaryView = _SecondaryView.none;
        _selectedDocument = null;
      });
      return;
    }
    setState(() {
      _tab = index;
      _secondaryView = _SecondaryView.none;
      _selectedDocument = null;
    });
  }

  void _openDocument(StudyDocument doc) {
    setState(() => _selectedDocument = doc);
  }

  Future<void> _toggleSave(DemoUser user, StudyDocument doc) async {
    try {
      final saved = await DocumentDemo.instance.toggleSaved(user.id, doc.id);
      _reload(user);
      _message(
        saved
            ? 'Saved “${doc.title}” to your library.'
            : 'Removed from Saved library.',
      );
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _toggleLike(DemoUser user, StudyDocument doc) async {
    try {
      await DocumentDemo.instance.toggleLike(user.id, doc.id);
      _reload(user);
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _downloadDocument(DemoUser user, StudyDocument doc) async {
    try {
      final updated = await DocumentDemo.instance.recordDownload(user, doc.id);
      _reload(user);
      _message(
        'Downloaded “${updated.fileName}” (${updated.downloadCount} total downloads).',
      );
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _deleteDocument(DemoUser user, StudyDocument doc) async {
    try {
      await DocumentDemo.instance.remove(user, doc.id);
      if (mounted) {
        setState(() => _selectedDocument = null);
        _reload(user);
        _message('Removed “${doc.title}”.');
      }
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _review(StudyDocument doc, DemoUser actor, String action) async {
    var reason = '';
    if (action == 'reject') {
      final input = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reject submission'),
          content: TextField(
            controller: input,
            autofocus: true,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason for rejection',
              hintText: 'Explain what needs to be updated…',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, input.text.trim()),
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Reject'),
            ),
          ],
        ),
      );
      input.dispose();
      if (result == null) return;
      if (result.isEmpty) {
        _message('Please provide a rejection reason.');
        return;
      }
      reason = result;
    }

    try {
      await DocumentDemo.instance.review(
        actor,
        doc.id,
        action == 'approve' ? ReviewStatus.approved : ReviewStatus.rejected,
        reason,
      );
      _reload(actor);
      _message(
        action == 'approve'
            ? 'Approved “${doc.title}”.'
            : 'Rejected “${doc.title}”.',
      );
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _logout() async {
    await context.read<AuthController>().signOut();
    if (mounted) context.go('/login');
  }

  void _showInfo(String title, String message) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }
}
