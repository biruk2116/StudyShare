import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/academic_catalog.dart';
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

enum _SecondaryView { none, saved, myUploads, moderation, manageDepartments }

class _WorkspaceSnapshot {
  const _WorkspaceSnapshot({
    required this.documents,
    required this.departments,
    required this.savedIds,
    required this.likedIds,
    required this.downloadedIds,
    required this.readNotificationIds,
  });

  final List<StudyDocument> documents;
  final List<String> departments;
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
  final _searchController = TextEditingController();
  final Set<String> _reviewingIds = {};

  _WorkspaceSnapshot? _snapshot;
  Object? _loadError;
  bool _loading = true;
  String? _loadedUserId;

  int _tab = 0;
  _SecondaryView _secondaryView = _SecondaryView.none;
  StudyDocument? _selectedDocument;

  String _category = 'All';
  String _fileType = 'All';
  String? _department;
  String? _year;
  String _sort = 'Newest';

  bool get _canPopRoot =>
      _selectedDocument == null &&
      _secondaryView == _SecondaryView.none &&
      _tab == 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthController>().currentUser;
    if (user != null && user.id != _loadedUserId) {
      _loadedUserId = user.id;
      _department = null;
      _year = null;
      _category = 'All';
      _fileType = 'All';
      _searchController.clear();
      _fetchWorkspace(user);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchWorkspace(DemoUser user) async {
    try {
      // Strictly query department-scoped documents from the data layer.
      final results = await Future.wait([
        DocumentDemo.instance.visibleTo(user),
        DocumentDemo.instance.departments(),
        DocumentDemo.instance.savedDocumentIds(user.id),
        DocumentDemo.instance.likedDocumentIds(user.id),
        DocumentDemo.instance.downloadedDocumentIds(user.id),
        DocumentDemo.instance.readNotificationIds(),
      ]);
      if (!mounted) return;
      final departments = results[1] as List<String>;
      setState(() {
        _snapshot = _WorkspaceSnapshot(
          documents: results[0] as List<StudyDocument>,
          departments: departments,
          savedIds: results[2] as Set<String>,
          likedIds: results[3] as Set<String>,
          downloadedIds: results[4] as Set<String>,
          readNotificationIds: results[5] as Set<String>,
        );
        if (_department != null && !departments.contains(_department)) {
          _department = null;
        }
        _loadError = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  void _handleSystemBack() {
    if (_selectedDocument != null) {
      setState(() => _selectedDocument = null);
      return;
    }
    if (_secondaryView != _SecondaryView.none) {
      setState(() => _secondaryView = _SecondaryView.none);
      return;
    }
    if (_tab != 0) {
      setState(() => _tab = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/login');
      });
      return const Scaffold();
    }

    Widget content;
    int unreadCount = 0;
    int pendingCount = 0;

    if (_loadError != null && _snapshot == null) {
      content = ErrorStateView(
        message: 'Could not load study materials: $_loadError',
        onRetry: () {
          setState(() {
            _loading = true;
            _loadError = null;
          });
          _fetchWorkspace(user);
        },
      );
    } else if (_loading && _snapshot == null) {
      content = const LoadingStateView();
    } else {
      final data = _snapshot!;
      final activeDoc = _resolveSelectedDocument(user, data.documents);
      unreadCount = _unreadNotificationCount(
        user,
        data.documents,
        data.readNotificationIds,
      );
      pendingCount = data.documents
          .where((d) => d.status == ReviewStatus.pending)
          .length;

      content = activeDoc != null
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
              _SecondaryView.saved => SavedResourcesView(
                user: user,
                documents: data.documents,
                savedIds: data.savedIds,
                likedIds: data.likedIds,
                downloadedIds: data.downloadedIds,
                onRefresh: () => _fetchWorkspace(user),
                onOpenDocument: (doc) => _openDocument(user, doc),
                onToggleSave: (doc) => _toggleSave(user, doc),
                onToggleLike: (doc) => _toggleLike(user, doc),
                onExplore: () => _selectTab(1, user),
                onBack: () =>
                    setState(() => _secondaryView = _SecondaryView.none),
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
                onOpenDocument: (doc) => _openDocument(user, doc),
                onToggleSave: (doc) => _toggleSave(user, doc),
                onToggleLike: (doc) => _toggleLike(user, doc),
              ),
              _SecondaryView.moderation => ModerationQueueView(
                user: user,
                documents: data.documents,
                reviewingIds: _reviewingIds,
                onBack: () =>
                    setState(() => _secondaryView = _SecondaryView.none),
                onOpenDocument: (doc) => _openDocument(user, doc),
                onAdminReview: (doc, action) => _review(doc, user, action),
              ),
              _SecondaryView.manageDepartments => ManageDepartmentsView(
                user: user,
                departments: data.departments,
                documents: data.documents,
                onBack: () =>
                    setState(() => _secondaryView = _SecondaryView.none),
                onChanged: () => _fetchWorkspace(user),
                onMessage: _message,
              ),
              _SecondaryView.none => _tabPage(user, data, unreadCount),
            };
    }

    return PopScope(
      canPop: _canPopRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSystemBack();
        }
      },
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: KeyedSubtree(
              key: ValueKey(
                '${_tab}_${_secondaryView.name}_${_selectedDocument?.id}',
              ),
              child: content,
            ),
          ),
        ),
        bottomNavigationBar: _bottomNavigation(
          user: user,
          unreadCount: unreadCount,
          pendingCount: pendingCount,
        ),
      ),
    );
  }

  StudyDocument? _resolveSelectedDocument(
    DemoUser user,
    List<StudyDocument> docs,
  ) {
    final selected = _selectedDocument;
    if (selected == null) return null;
    for (final doc in docs) {
      if (doc.id == selected.id && canAccess(user, doc)) return doc;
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
      departmentCount: data.departments.length,
      savedIds: data.savedIds,
      likedIds: data.likedIds,
      downloadedIds: data.downloadedIds,
      unreadNotificationsCount: unreadNotificationsCount,
      onRefresh: () => _fetchWorkspace(user),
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
      onOpenSaved: () => setState(() {
        _secondaryView = _SecondaryView.saved;
        _selectedDocument = null;
      }),
      onOpenMyUploads: () => setState(() {
        _secondaryView = _SecondaryView.myUploads;
        _selectedDocument = null;
      }),
      onOpenModeration: () => setState(() {
        _secondaryView = _SecondaryView.moderation;
        _selectedDocument = null;
      }),
      onOpenManageDepartments: () => setState(() {
        _secondaryView = _SecondaryView.manageDepartments;
        _selectedDocument = null;
      }),
      onOpenProfile: () => _selectTab(4, user),
      onOpenNotifications: () => _selectTab(3, user),
      onOpenExploreSorted: (sort) => setState(() {
        _sort = sort;
        _tab = 1;
        _secondaryView = _SecondaryView.none;
        _selectedDocument = null;
      }),
      onOpenDocument: (doc) => _openDocument(user, doc),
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
      departments: data.departments,
      years: AcademicCatalog.academicYears,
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
      onRefresh: () => _fetchWorkspace(user),
      onOpenDocument: (doc) => _openDocument(user, doc),
      onToggleSave: (doc) => _toggleSave(user, doc),
      onToggleLike: (doc) => _toggleLike(user, doc),
      onAdminReview: (doc, action) => _review(doc, user, action),
      onBack: () => _selectTab(0, user),
    ),
    2 =>
      user.role == UserRole.admin
          ? ModerationQueueView(
              user: user,
              documents: data.documents,
              reviewingIds: _reviewingIds,
              onBack: () => _selectTab(0, user),
              onOpenDocument: (doc) => _openDocument(user, doc),
              onAdminReview: (doc, action) => _review(doc, user, action),
            )
          : UploadMaterialView(
              user: user,
              onSubmitted: () async {
                await _fetchWorkspace(user);
                if (!mounted) return;
                setState(() {
                  _secondaryView = _SecondaryView.myUploads;
                  _selectedDocument = null;
                });
                _message(
                  'Submitted for review! Track approval status in My Uploads.',
                );
              },
              onBack: () => _selectTab(0, user),
              onOpenModeration: () => setState(() {
                _secondaryView = _SecondaryView.moderation;
                _selectedDocument = null;
              }),
            ),
    3 => NotificationsView(
      user: user,
      documents: data.documents,
      onBack: () => _selectTab(0, user),
      onMarkedRead: () => _fetchWorkspace(user),
      onOpenDocument: (doc) => _openDocument(user, doc),
    ),
    _ => ProfileView(
      user: user,
      documents: data.documents,
      departmentCount: data.departments.length,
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
      onOpenManageDepartments: () => setState(() {
        _secondaryView = _SecondaryView.manageDepartments;
        _selectedDocument = null;
      }),
      onOpenSaved: () => setState(() {
        _secondaryView = _SecondaryView.saved;
        _selectedDocument = null;
      }),
      onOpenNotifications: () => _selectTab(3, user),
      onShowInfo: _showInfo,
      onLogout: _logout,
      onBack: () => _selectTab(0, user),
    ),
  };

  Widget _bottomNavigation({
    required DemoUser user,
    required int unreadCount,
    required int pendingCount,
  }) {
    final palette = AppPalette.of(context);
    final isAdmin = user.role == UserRole.admin;

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              _navItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                user: user,
              ),
              _navItem(
                index: 1,
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore_rounded,
                label: 'Explore',
                user: user,
              ),
              _navItem(
                index: 2,
                icon: isAdmin
                    ? Icons.fact_check_outlined
                    : Icons.cloud_upload_outlined,
                activeIcon: isAdmin
                    ? Icons.fact_check_rounded
                    : Icons.cloud_upload_rounded,
                label: isAdmin ? 'Review' : 'Upload',
                user: user,
                badgeCount: isAdmin ? pendingCount : 0,
              ),
              _navItem(
                index: 3,
                icon: Icons.notifications_outlined,
                activeIcon: Icons.notifications_rounded,
                label: 'Alerts',
                user: user,
                badgeCount: unreadCount,
              ),
              _navItem(
                index: 4,
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
                user: user,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required DemoUser user,
    int badgeCount = 0,
  }) {
    final palette = AppPalette.of(context);
    final selected =
        _tab == index &&
        _secondaryView == _SecondaryView.none &&
        _selectedDocument == null;
    final color = selected ? palette.primary : palette.muted;

    return Expanded(
      child: InkWell(
        onTap: () => _selectTab(index, user),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? palette.primarySoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    selected ? activeIcon : icon,
                    size: 21,
                    color: color,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: 2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pdfFg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: AppTypography.style(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.style(
                fontSize: 11,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectTab(int index, DemoUser user) {
    setState(() {
      _tab = index;
      _secondaryView = _SecondaryView.none;
      _selectedDocument = null;
    });
  }

  Future<void> _openDocument(DemoUser user, StudyDocument doc) async {
    try {
      final verified = await DocumentDemo.instance.getById(user, doc.id);
      if (mounted) {
        setState(() => _selectedDocument = verified);
      }
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _toggleSave(DemoUser user, StudyDocument doc) async {
    try {
      final saved = await DocumentDemo.instance.toggleSaved(user, doc.id);
      await _fetchWorkspace(user);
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
      await DocumentDemo.instance.toggleLike(user, doc.id);
      await _fetchWorkspace(user);
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _downloadDocument(DemoUser user, StudyDocument doc) async {
    try {
      final updated = await DocumentDemo.instance.recordDownload(user, doc.id);
      await _fetchWorkspace(user);
      final payload = updated.buildDownloadPayload();
      String? savedLocation;
      try {
        savedLocation = await FilePicker.platform.saveFile(
          dialogTitle: 'Save StudyShare Resource',
          fileName: payload.exportFileName,
          bytes: payload.bytes,
        );
      } catch (_) {
        savedLocation = await _saveFallbackTempCopy(
          payload.exportFileName,
          payload.bytes,
        );
      }

      final label = payload.isOriginalFile
          ? 'Downloaded “${payload.exportFileName}”'
          : 'Exported summary “${payload.exportFileName}”';
      final destination = savedLocation != null && savedLocation.isNotEmpty
          ? ' to $savedLocation'
          : '';
      _message('$label$destination (${updated.downloadCount} downloads).');
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<String?> _saveFallbackTempCopy(
    String fileName,
    Uint8List bytes,
  ) async {
    if (kIsWeb) return null;
    try {
      final sanitized = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
      final file = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}$sanitized',
      );
      file.writeAsBytesSync(bytes, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _deleteDocument(DemoUser user, StudyDocument doc) async {
    try {
      await DocumentDemo.instance.remove(user, doc.id);
      if (mounted) {
        setState(() => _selectedDocument = null);
        await _fetchWorkspace(user);
        _message('Removed “${doc.title}”.');
      }
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _review(StudyDocument doc, DemoUser actor, String action) async {
    if (_reviewingIds.contains(doc.id)) return;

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

    setState(() => _reviewingIds.add(doc.id));
    try {
      await DocumentDemo.instance.review(
        actor,
        doc.id,
        action == 'approve' ? ReviewStatus.approved : ReviewStatus.rejected,
        reason,
      );
      await _fetchWorkspace(actor);
      _message(
        action == 'approve'
            ? 'Approved “${doc.title}”.'
            : 'Rejected “${doc.title}”.',
      );
    } catch (error) {
      _message(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _reviewingIds.remove(doc.id));
      }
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
        SnackBar(duration: const Duration(seconds: 2), content: Text(message)),
      );
  }
}
