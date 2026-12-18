import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth/application/auth_controller.dart';
import '../auth/data/auth_repository.dart';
import 'document_demo.dart';

const _purple = Color(0xFF6425E8);
const _deepPurple = Color(0xFF4920C9);
const _navy = Color(0xFF17134F);
const _lavender = Color(0xFFF6F3FF);
const _border = Color(0xFFE5DDF8);

class StudyHome extends StatefulWidget {
  const StudyHome({super.key});

  @override
  State<StudyHome> createState() => _StudyHomeState();
}

class _StudyHomeState extends State<StudyHome> {
  static const _categories = ['Notes', 'Assignments', 'Exams', 'Books'];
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

  final _search = TextEditingController();
  late Future<List<StudyDocument>> _documents;
  int _tab = 0;
  String _category = 'All';
  String _statusFilter = 'All';
  String? _department;
  String? _year;
  String _sort = 'Newest';
  StudyDocument? _selectedDocument;
  bool _showNotifications = false;

  @override
  void initState() {
    super.initState();
    _documents = DocumentDemo.instance.all();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _documents = DocumentDemo.instance.all());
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

    return FutureBuilder<List<StudyDocument>>(
      future: _documents,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Could not load materials: ${snapshot.error}'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: _purple)),
          );
        }
        final docs = snapshot.data!;
        final page = _selectedDocument != null
            ? _detailsPage(user, _selectedDocument!)
            : _showNotifications
            ? _notificationsPage(user, docs)
            : _pageFor(user, docs);
        return Scaffold(
          backgroundColor: _lavender,
          body: SafeArea(child: page),
          bottomNavigationBar: _bottomNavigation(),
        );
      },
    );
  }

  Widget _pageFor(DemoUser user, List<StudyDocument> docs) => switch (_tab) {
    0 => _homePage(user, docs),
    1 => _explorePage(user, docs),
    2 => _uploadPage(user),
    3 => _uploadsPage(user, docs),
    _ => _profilePage(user),
  };

  Widget _bottomNavigation() => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: _border)),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            _navItem(0, Icons.home_rounded, 'Home'),
            _navItem(1, Icons.search_rounded, 'Explore'),
            Expanded(
              child: InkWell(
                onTap: () => setState(() {
                  if (context.read<AuthController>().currentUser?.role !=
                      UserRole.student) {
                    _message('Only student accounts can submit documents.');
                    return;
                  }
                  _showNotifications = false;
                  _selectedDocument = null;
                  _tab = 2;
                }),
                child: Center(
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: _purple,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x332F10A6),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
            _navItem(3, Icons.folder_rounded, 'My Uploads'),
            _navItem(4, Icons.person_rounded, 'Profile'),
          ],
        ),
      ),
    ),
  );

  Widget _navItem(int index, IconData icon, String label) => Expanded(
    child: InkWell(
      onTap: () => setState(() {
        _tab = index;
        _selectedDocument = null;
        _showNotifications = false;
      }),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 21,
            color: _tab == index ? _purple : const Color(0xFF77738C),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              height: 1.1,
              fontWeight: _tab == index ? FontWeight.w700 : FontWeight.w500,
              color: _tab == index ? _purple : const Color(0xFF77738C),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _homePage(DemoUser user, List<StudyDocument> docs) {
    final myDocs = docs.where((d) => d.ownerId == user.id).toList();
    final available = docs
        .where((d) => d.status == ReviewStatus.approved || d.ownerId == user.id)
        .toList();
    final latest = [...available]
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    final statDocs = user.role == UserRole.admin ? docs : myDocs;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 7, 16, 18),
      children: [
        Row(
          children: [
            SvgPicture.asset('assets/images/logo.svg', width: 29, height: 29),
            const SizedBox(width: 5),
            const Text(
              'StudyShare',
              style: TextStyle(
                color: _navy,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => setState(() {
                _showNotifications = true;
                _selectedDocument = null;
              }),
              tooltip: 'Notifications',
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: _navy,
                size: 23,
              ),
            ),
            InkWell(
              onTap: () => setState(() => _tab = 4),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFE6DEFF),
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: _deepPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          '${user.role.name.toUpperCase()} DASHBOARD',
          style: const TextStyle(
            fontSize: 9,
            color: _purple,
            fontWeight: FontWeight.w800,
            letterSpacing: .7,
          ),
        ),
        Text(
          'Welcome back,\n${user.name}!',
          style: const TextStyle(
            fontSize: 20,
            height: 1.08,
            color: _navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Continue learning and sharing knowledge.',
          style: TextStyle(fontSize: 12, color: _navy.withValues(alpha: .76)),
        ),
        SizedBox(
          height: MediaQuery.sizeOf(context).width < 380 ? 92 : 104,
          child: SvgPicture.asset(
            'assets/images/login_illustration.svg',
            fit: BoxFit.contain,
          ),
        ),
        _searchField(
          'Search notes, courses...',
          onTap: () => setState(() => _tab = 1),
        ),
        const SizedBox(height: 9),
        if (user.role == UserRole.student)
          InkWell(
            onTap: () => setState(() => _tab = 2),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_purple, _deepPurple]),
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x242B1278),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_upload_rounded,
                    color: Colors.white,
                    size: 31,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Share Your Knowledge',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Upload academic materials and help others.',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_circle_right_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            _statTile(
              Icons.cloud_upload,
              '${statDocs.length}',
              'Uploads',
              const Color(0xFF6425E8),
            ),
            _statTile(
              Icons.check_circle,
              '${statDocs.where((d) => d.status == ReviewStatus.approved).length}',
              'Approved',
              const Color(0xFF0C9C43),
            ),
            _statTile(
              Icons.schedule,
              '${statDocs.where((d) => d.status == ReviewStatus.pending).length}',
              'Pending',
              const Color(0xFFFF8A00),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _sectionTitle(
          'Categories',
          trailing: 'See all',
          onTap: () => setState(() => _tab = 1),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < _categories.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == _categories.length - 1 ? 0 : 7,
                  ),
                  child: _categoryTile(
                    _categories[i],
                    [
                      Icons.sticky_note_2,
                      Icons.assignment,
                      Icons.edit_document,
                      Icons.menu_book,
                    ][i],
                  ),
                ),
              ),
          ],
        ),
        if (user.role == UserRole.admin) ...[
          const SizedBox(height: 10),
          _sectionTitle('Pending approvals'),
          const SizedBox(height: 4),
          ...docs
              .where((doc) => doc.status == ReviewStatus.pending)
              .take(4)
              .map((doc) => _documentTile(doc, user)),
        ],
        const SizedBox(height: 11),
        _sectionTitle(
          'Recent Documents',
          trailing: 'See all',
          onTap: () => setState(() => _tab = 1),
        ),
        const SizedBox(height: 5),
        if (latest.isEmpty)
          _emptyState('No approved materials yet. Be the first to share one.')
        else
          ...latest.take(3).map((doc) => _documentTile(doc, user)),
      ],
    );
  }

  Widget _searchField(String hint, {VoidCallback? onTap}) => TextField(
    controller: onTap == null ? _search : null,
    readOnly: onTap != null,
    onTap: onTap,
    onChanged: (_) => setState(() {}),
    style: const TextStyle(fontSize: 13, color: _navy),
    decoration: InputDecoration(
      isDense: true,
      hintText: hint,
      prefixIcon: const Icon(Icons.search, color: _purple, size: 20),
      suffixIcon: IconButton(
        onPressed: () => setState(() => _search.clear()),
        icon: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: _deepPurple,
          size: 14,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: _border),
      ),
    ),
  );

  Widget _statTile(IconData icon, String value, String label, Color color) =>
      Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 17, color: color),
              Text(
                value,
                style: const TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              Text(label, style: const TextStyle(color: _navy, fontSize: 10)),
            ],
          ),
        ),
      );

  Widget _sectionTitle(String title, {String? trailing, VoidCallback? onTap}) =>
      Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _navy,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (trailing != null)
            InkWell(
              onTap: onTap,
              child: Text(
                '$trailing →',
                style: const TextStyle(
                  fontSize: 10,
                  color: _deepPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      );

  Widget _categoryTile(String name, IconData icon) => InkWell(
    onTap: () => setState(() {
      _tab = 1;
      _category = name;
    }),
    borderRadius: BorderRadius.circular(10),
    child: Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: _purple, size: 18),
          const SizedBox(height: 3),
          Text(
            name,
            style: const TextStyle(
              fontSize: 10,
              color: _navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _explorePage(DemoUser user, List<StudyDocument> docs) {
    final filtered = _filteredDocuments(user, docs, ownOnly: false);
    return Column(
      children: [
        _pageHeader(
          'Explore',
          onBack: () => setState(() => _tab = 0),
          showBell: true,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
            children: [
              _searchField('Search documents...'),
              const SizedBox(height: 9),
              _choiceChips(
                ['All', ..._categories],
                _category,
                (value) => setState(() => _category = value),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _dropdown<String>(
                      'All Depts',
                      _department,
                      _departments,
                      (value) => setState(() => _department = value),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _dropdown<String>(
                      'All Years',
                      _year,
                      _years,
                      (value) => setState(() => _year = value),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _dropdown<String>(
                      _sort,
                      _sort,
                      const ['Newest', 'Oldest', 'Title A–Z'],
                      (value) {
                        if (value != null) setState(() => _sort = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (filtered.isEmpty)
                _emptyState('No documents match these filters.')
              else
                ...filtered.map((doc) => _documentTile(doc, user)),
            ],
          ),
        ),
      ],
    );
  }

  List<StudyDocument> _filteredDocuments(
    DemoUser user,
    List<StudyDocument> docs, {
    required bool ownOnly,
  }) {
    final query = _search.text.trim().toLowerCase();
    final result = docs.where((doc) {
      if (ownOnly && doc.ownerId != user.id) return false;
      if (!ownOnly &&
          user.role != UserRole.admin &&
          doc.ownerId != user.id &&
          doc.status != ReviewStatus.approved) {
        return false;
      }
      final matchesSearch =
          query.isEmpty ||
          '${doc.title} ${doc.course} ${doc.description}'
              .toLowerCase()
              .contains(query);
      final matchesCategory =
          _category == 'All' ||
          doc.category.toLowerCase().contains(_category.toLowerCase());
      return matchesSearch &&
          matchesCategory &&
          (_department == null || doc.department == _department) &&
          (_year == null || doc.year == _year);
    }).toList();
    result.sort(
      (a, b) => switch (_sort) {
        'Oldest' => a.uploadedAt.compareTo(b.uploadedAt),
        'Title A–Z' => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        _ => b.uploadedAt.compareTo(a.uploadedAt),
      },
    );
    return result;
  }

  Widget _dropdown<T extends Object>(
    String label,
    T? value,
    List<T> values,
    ValueChanged<T?> onChanged,
  ) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    iconSize: 17,
    style: const TextStyle(
      color: _navy,
      fontSize: 11,
      fontWeight: FontWeight.w600,
    ),
    decoration: InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
    ),
    hint: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    items: values
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Text(
              item.toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );

  Widget _choiceChips(
    List<String> labels,
    String selected,
    ValueChanged<String> onSelect,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: labels
          .map(
            (label) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: selected == label ? Colors.white : _navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                selected: selected == label,
                onSelected: (_) => onSelect(label),
                selectedColor: _purple,
                backgroundColor: const Color(0xFFEDE8FA),
                side: BorderSide.none,
                visualDensity: VisualDensity.compact,
                labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          )
          .toList(),
    ),
  );

  Widget _uploadsPage(DemoUser user, List<StudyDocument> docs) {
    final mine = docs.where((doc) => doc.ownerId == user.id).toList()
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    final filtered = mine
        .where(
          (doc) =>
              _statusFilter == 'All' ||
              doc.status.name.toLowerCase() == _statusFilter.toLowerCase(),
        )
        .toList();
    return Column(
      children: [
        _pageHeader(
          'My Uploads',
          onBack: () => setState(() => _tab = 0),
          showBell: true,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
            children: [
              Row(
                children: [
                  _statTile(
                    Icons.cloud_upload,
                    '${mine.length}',
                    'Total',
                    _purple,
                  ),
                  _statTile(
                    Icons.check_circle,
                    '${mine.where((d) => d.status == ReviewStatus.approved).length}',
                    'Approved',
                    const Color(0xFF0B9B3E),
                  ),
                  _statTile(
                    Icons.schedule,
                    '${mine.where((d) => d.status == ReviewStatus.pending).length}',
                    'Pending',
                    const Color(0xFFFF8A00),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              _choiceChips(
                ['All', 'Pending', 'Approved', 'Rejected'],
                _statusFilter,
                (value) => setState(() => _statusFilter = value),
              ),
              const SizedBox(height: 7),
              if (filtered.isEmpty)
                _emptyState(
                  'You do not have any ${_statusFilter == 'All' ? '' : '${_statusFilter.toLowerCase()} '}uploads yet.',
                )
              else
                ...filtered.map(
                  (doc) => _documentTile(doc, user, showReason: true),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _uploadPage(DemoUser user) => user.role == UserRole.student
      ? _UploadMaterialPage(
          user: user,
          departments: _departments,
          years: _years,
          onSubmitted: () {
            _reload();
            setState(() => _tab = 3);
            _message(
              'Submitted for review. You can track its status in My Uploads.',
            );
          },
          onBack: () => setState(() => _tab = 0),
          onNotifications: () => setState(() => _showNotifications = true),
        )
      : Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              user.role == UserRole.admin
                  ? 'Administrators review student submissions.'
                  : 'Lecturer document submissions are not enabled in this local demo.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _navy, fontSize: 13),
            ),
          ),
        );

  Widget _profilePage(DemoUser user) => ListView(
    padding: const EdgeInsets.fromLTRB(15, 6, 15, 18),
    children: [
      _pageHeader(
        'Profile',
        onBack: () => setState(() => _tab = 0),
        showBell: true,
      ),
      const SizedBox(height: 7),
      Center(
        child: Column(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: const Color(0xFFE6DEFF),
              child: Text(
                user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                style: const TextStyle(
                  color: _deepPurple,
                  fontWeight: FontWeight.w800,
                  fontSize: 25,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            Text(
              user.email,
              style: const TextStyle(color: Color(0xFF6C6682), fontSize: 11),
            ),
          ],
        ),
      ),
      const SizedBox(height: 13),
      _profileInfo(Icons.account_balance, 'Department', user.department),
      _profileInfo(Icons.school, 'Academic Year', user.year),
      _profileInfo(Icons.badge, 'Role', user.role.name.toUpperCase()),
      const SizedBox(height: 12),
      _profileAction(
        Icons.folder_outlined,
        'My Uploads',
        () => setState(() => _tab = 3),
      ),
      _profileAction(
        Icons.settings_outlined,
        'Settings',
        () => _showInfo(
          'Settings',
          'Profile preferences are stored locally on this demo.',
        ),
      ),
      _profileAction(
        Icons.help_outline,
        'Help & Support',
        () => _showInfo(
          'Help & Support',
          'Contact your StudyShare administrator for account or document assistance.',
        ),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout, color: Colors.red),
        label: const Text('Logout', style: TextStyle(color: Colors.red)),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFFFF3F3),
          side: const BorderSide(color: Color(0xFFFFCACA)),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    ],
  );

  Widget _profileInfo(IconData icon, String title, String value) => Container(
    margin: const EdgeInsets.only(bottom: 5),
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: _border),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: _purple),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 10, color: Color(0xFF77718E)),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _profileAction(IconData icon, String label, VoidCallback onTap) =>
      Card(
        margin: const EdgeInsets.only(bottom: 4),
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: _border),
        ),
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          leading: Icon(icon, color: _purple, size: 19),
          title: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: _navy,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            size: 19,
            color: _deepPurple,
          ),
          onTap: onTap,
        ),
      );

  Widget _notificationsPage(DemoUser user, List<StudyDocument> docs) =>
      _NotificationsPage(
        documents: docs.where((doc) => doc.ownerId == user.id).toList(),
        onBack: () => setState(() => _showNotifications = false),
      );

  Widget _detailsPage(DemoUser user, StudyDocument doc) {
    if (!canManage(user, doc) && doc.status != ReviewStatus.approved) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => setState(() => _selectedDocument = null),
      );
      return const Center(child: Text('Access denied'));
    }
    final extension = doc.fileName.contains('.')
        ? doc.fileName.split('.').last.toUpperCase()
        : 'FILE';
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
      children: [
        _pageHeader(
          'Document Details',
          onBack: () => setState(() => _selectedDocument = null),
          trailing: IconButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: '${doc.title} • ${doc.course} • StudyShare',
                ),
              );
              _message('Document details copied.');
            },
            icon: const Icon(Icons.share_outlined, color: _navy, size: 20),
          ),
        ),
        const SizedBox(height: 15),
        Center(child: _fileIcon(doc.fileName, size: 48)),
        const SizedBox(height: 8),
        Text(
          doc.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _navy,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        Center(
          child: _pill(
            '$extension • ${_formatSize(doc.fileSize)}',
            _purple,
            const Color(0xFFEDE7FF),
          ),
        ),
        const SizedBox(height: 12),
        _detailRow(Icons.school_outlined, 'Course', doc.course),
        _detailRow(
          Icons.account_balance_outlined,
          'Department',
          doc.department,
        ),
        _detailRow(Icons.folder_outlined, 'Category', doc.category),
        _detailRow(Icons.person_outline, 'Uploaded by', doc.ownerName),
        _detailRow(
          Icons.calendar_today_outlined,
          'Upload Date',
          _date(doc.uploadedAt),
        ),
        const SizedBox(height: 4),
        _statusBanner(doc.status),
        if (doc.reason.isNotEmpty) ...[
          const SizedBox(height: 7),
          Text(
            'Rejection reason: ${doc.reason}',
            style: const TextStyle(color: Color(0xFFB51F35), fontSize: 11),
          ),
        ],
        const SizedBox(height: 9),
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          doc.description.isEmpty
              ? 'No description provided.'
              : doc.description,
          style: const TextStyle(color: _navy, fontSize: 12, height: 1.3),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: doc.status == ReviewStatus.approved
              ? () => _message(
                  'This demo keeps document metadata only; the original file is not stored or downloadable.',
                )
              : null,
          icon: const Icon(Icons.download_rounded),
          label: const Text('Download'),
          style: FilledButton.styleFrom(
            backgroundColor: _purple,
            disabledBackgroundColor: const Color(0xFFB5A7DB),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) => Container(
    margin: const EdgeInsets.only(bottom: 4),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xFFF0EBFC)),
    ),
    child: Row(
      children: [
        Icon(icon, color: _purple, size: 16),
        const SizedBox(width: 8),
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: _navy),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pageHeader(
    String title, {
    required VoidCallback onBack,
    Widget? trailing,
    bool showBell = false,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 3, 8, 2),
    child: Row(
      children: [
        IconButton(
          onPressed: onBack,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_left, size: 24, color: _navy),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
        ),
        if (trailing != null)
          trailing
        else if (showBell)
          IconButton(
            onPressed: () => setState(() => _showNotifications = true),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.notifications_none, size: 20, color: _navy),
          )
        else
          const SizedBox(width: 40),
      ],
    ),
  );

  Widget _documentTile(
    StudyDocument doc,
    DemoUser user, {
    bool showReason = false,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 6),
    color: Colors.white,
    elevation: 1,
    shadowColor: const Color(0x120E0756),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
    child: ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -1),
      leading: _fileIcon(doc.fileName, size: 27),
      title: Text(
        doc.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _navy,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${doc.course} • ${doc.category}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: _navy),
          ),
          Text(
            '${_formatSize(doc.fileSize)} • ${_date(doc.uploadedAt)}',
            style: const TextStyle(fontSize: 10, color: Color(0xFF6D6784)),
          ),
          if (showReason &&
              doc.status == ReviewStatus.rejected &&
              doc.reason.isNotEmpty)
            Text(
              'Reason: ${doc.reason}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: Color(0xFFB51F35)),
            ),
        ],
      ),
      isThreeLine: true,
      trailing:
          user.role == UserRole.admin && doc.status == ReviewStatus.pending
          ? PopupMenuButton<String>(
              onSelected: (action) => _review(doc, user, action),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'approve', child: Text('Approve')),
                PopupMenuItem(value: 'reject', child: Text('Reject')),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _statusPill(doc.status),
                if (doc.status == ReviewStatus.approved)
                  const Icon(
                    Icons.download_outlined,
                    size: 16,
                    color: _deepPurple,
                  ),
              ],
            ),
      onTap: () => setState(() {
        _selectedDocument = doc;
        _showNotifications = false;
      }),
    ),
  );

  Widget _fileIcon(String name, {double size = 30}) {
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final isPdf = ext == 'pdf';
    final isSlide = ext == 'ppt' || ext == 'pptx';
    final color = isPdf
        ? const Color(0xFFEF1742)
        : isSlide
        ? const Color(0xFFFA5D37)
        : const Color(0xFF1778F2);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * .22),
      ),
      child: Icon(
        isPdf
            ? Icons.picture_as_pdf
            : isSlide
            ? Icons.slideshow
            : Icons.description,
        color: Colors.white,
        size: size * .62,
      ),
    );
  }

  Widget _statusPill(ReviewStatus status) {
    final color = switch (status) {
      ReviewStatus.approved => const Color(0xFF148238),
      ReviewStatus.pending => const Color(0xFFB56A00),
      ReviewStatus.rejected => const Color(0xFFD52539),
    };
    final bg = switch (status) {
      ReviewStatus.approved => const Color(0xFFD8F8DF),
      ReviewStatus.pending => const Color(0xFFFFE9C2),
      ReviewStatus.rejected => const Color(0xFFFFDCE0),
    };
    return _pill(
      status.name[0].toUpperCase() + status.name.substring(1),
      color,
      bg,
    );
  }

  Widget _pill(String text, Color foreground, Color background) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10,
        color: foreground,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _statusBanner(ReviewStatus status) {
    final color = status == ReviewStatus.approved
        ? const Color(0xFF16843A)
        : status == ReviewStatus.pending
        ? const Color(0xFFB46A00)
        : const Color(0xFFC9273B);
    final background = status == ReviewStatus.approved
        ? const Color(0xFFDCF8E3)
        : status == ReviewStatus.pending
        ? const Color(0xFFFFF0D4)
        : const Color(0xFFFFE1E4);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            status == ReviewStatus.approved
                ? Icons.check_circle
                : status == ReviewStatus.pending
                ? Icons.schedule
                : Icons.cancel,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 5),
          Text(
            status.name[0].toUpperCase() + status.name.substring(1),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: _border),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Color(0xFF706B83), fontSize: 11),
    ),
  );

  Future<void> _review(StudyDocument doc, DemoUser actor, String action) async {
    String reason = '';
    if (action == 'reject') {
      final input = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reject document'),
          content: TextField(
            controller: input,
            autofocus: true,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason for rejection',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, input.text.trim()),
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
      _reload();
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
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _UploadMaterialPage extends StatefulWidget {
  const _UploadMaterialPage({
    required this.user,
    required this.departments,
    required this.years,
    required this.onSubmitted,
    required this.onBack,
    required this.onNotifications,
  });
  final DemoUser user;
  final List<String> departments;
  final List<String> years;
  final VoidCallback onSubmitted;
  final VoidCallback onBack;
  final VoidCallback onNotifications;

  @override
  State<_UploadMaterialPage> createState() => _UploadMaterialPageState();
}

class _UploadMaterialPageState extends State<_UploadMaterialPage> {
  static const _categories = ['Lecture Notes', 'Assignments', 'Exams', 'Books'];
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _course = TextEditingController();
  final _description = TextEditingController();
  String? _department;
  String? _year;
  String? _category;
  PlatformFile? _file;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              onPressed: widget.onBack,
              icon: const Icon(Icons.chevron_left, color: _navy),
            ),
            const Expanded(
              child: Text(
                'Upload Material',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            IconButton(
              onPressed: widget.onNotifications,
              icon: const Icon(Icons.notifications_none, color: _navy),
            ),
          ],
        ),
      ),
      Expanded(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            children: [
              const Text(
                'Share useful academic resources.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: _navy),
              ),
              const SizedBox(height: 9),
              _filePicker(),
              if (_file != null) ...[
                const SizedBox(height: 6),
                _selectedFile(),
              ],
              const SizedBox(height: 7),
              _fieldLabel(Icons.article_outlined, 'Document Title *'),
              _textField(_title, 'Document title', validator: _required),
              _fieldLabel(Icons.school_outlined, 'Department'),
              _formDropdown(
                _department,
                'Select department',
                widget.departments,
                (value) => setState(() => _department = value),
              ),
              _fieldLabel(Icons.account_balance_outlined, 'Course Name *'),
              _textField(_course, 'Course name', validator: _required),
              _fieldLabel(Icons.calendar_month_outlined, 'Academic Year'),
              _formDropdown(
                _year,
                'Select academic year',
                widget.years,
                (value) => setState(() => _year = value),
              ),
              _fieldLabel(Icons.folder_open_outlined, 'Category'),
              _formDropdown(
                _category,
                'Select category',
                _categories,
                (value) => setState(() => _category = value),
              ),
              _fieldLabel(Icons.edit_note, 'Description (Optional)'),
              _textField(_description, 'Brief description...', maxLines: 2),
              const SizedBox(height: 8),
              SizedBox(
                height: 43,
                child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Submit for Review',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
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

  Widget _filePicker() => InkWell(
    onTap: _pickFile,
    borderRadius: BorderRadius.circular(13),
    child: CustomPaint(
      painter: _DashedBorderPainter(),
      child: Container(
        height: 94,
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_upload_outlined, color: _purple, size: 27),
            const SizedBox(height: 2),
            const Text(
              'Select your document',
              style: TextStyle(
                color: _deepPurple,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text(
              'PDF, DOC, DOCX, PPT, PPTX, TXT • Up to 20 MB',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF70698A), fontSize: 9.5),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: _purple,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Text(
                'Browse Files',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _selectedFile() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: _border),
    ),
    child: Row(
      children: [
        Icon(
          _file!.extension?.toLowerCase() == 'pdf'
              ? Icons.picture_as_pdf
              : Icons.description,
          color: _file!.extension?.toLowerCase() == 'pdf'
              ? const Color(0xFFEF1742)
              : const Color(0xFF1778F2),
          size: 19,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _file!.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _formatSize(_file!.size),
                style: const TextStyle(color: Color(0xFF756E8F), fontSize: 10),
              ),
            ],
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() => _file = null),
          icon: const Icon(Icons.close, size: 17, color: _navy),
        ),
      ],
    ),
  );

  Widget _fieldLabel(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 3),
    child: Row(
      children: [
        Icon(icon, size: 15, color: _purple),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: Color(0xFF766F8D)),
        ),
      ],
    ),
  );

  Widget _textField(
    TextEditingController controller,
    String hint, {
    String? Function(String?)? validator,
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    maxLines: maxLines,
    style: const TextStyle(color: _navy, fontSize: 11),
    decoration: InputDecoration(
      isDense: true,
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
    ),
  );

  Widget _formDropdown(
    String? value,
    String hint,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    validator: (input) => input == null ? 'Required' : null,
    style: const TextStyle(color: _navy, fontSize: 11),
    decoration: InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
    ),
    hint: Text(hint, style: const TextStyle(fontSize: 11)),
    items: options
        .map(
          (item) => DropdownMenuItem(
            value: item,
            child: Text(item, style: const TextStyle(fontSize: 11)),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt'],
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final file = result.files.single;
      if (file.size > 20 * 1024 * 1024) {
        _showMessage('Choose a file up to 20 MB.');
        return;
      }
      setState(() => _file = file);
    } catch (error) {
      _showMessage('Could not select file: $error');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_file == null) {
      _showMessage('Select a document first.');
      return;
    }
    const allowedExtensions = {'pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt'};
    if (!allowedExtensions.contains(_file!.extension?.toLowerCase())) {
      _showMessage('Choose a PDF, DOC, DOCX, PPT, PPTX, or TXT file.');
      return;
    }
    if (_file!.size > 20 * 1024 * 1024) {
      _showMessage('Choose a file up to 20 MB.');
      return;
    }
    setState(() => _busy = true);
    try {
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
        ),
      );
      if (mounted) widget.onSubmitted();
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage({required this.documents, required this.onBack});
  final List<StudyDocument> documents;
  final VoidCallback onBack;
  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  String _filter = 'All';
  late Future<Set<String>> _readIds;

  @override
  void initState() {
    super.initState();
    _readIds = DocumentDemo.instance.readNotificationIds();
  }

  List<_DocumentNotice> _notices() =>
      widget.documents
          .map(
            (doc) => _DocumentNotice(
              id: '${doc.id}:${doc.status.name}',
              document: doc,
            ),
          )
          .toList()
        ..sort(
          (a, b) => b.document.uploadedAt.compareTo(a.document.uploadedAt),
        );

  Widget _emptyState(String message) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: _border),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Color(0xFF706B83), fontSize: 11),
    ),
  );

  Widget _choiceChips(
    List<String> labels,
    String selected,
    ValueChanged<String> onSelect,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: labels
          .map(
            (label) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected == label ? Colors.white : _navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                selected: selected == label,
                onSelected: (_) => onSelect(label),
                selectedColor: _purple,
                backgroundColor: const Color(0xFFEDE8FA),
                side: BorderSide.none,
                visualDensity: VisualDensity.compact,
                labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          )
          .toList(),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              onPressed: widget.onBack,
              icon: const Icon(Icons.chevron_left, color: _navy),
            ),
            const Expanded(
              child: Text(
                'Notifications',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              onPressed: () => setState(
                () => _readIds = DocumentDemo.instance.readNotificationIds(),
              ),
              icon: const Icon(Icons.notifications_none, color: _purple),
            ),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<Set<String>>(
          future: _readIds,
          builder: (context, snapshot) {
            final read = snapshot.data ?? <String>{};
            final notices = _notices()
                .where(
                  (notice) =>
                      _filter == 'All' ||
                      (_filter == 'Read'
                          ? read.contains(notice.id)
                          : !read.contains(notice.id)),
                )
                .toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(13, 2, 13, 14),
              children: [
                _choiceChips(
                  ['All', 'Unread', 'Read'],
                  _filter,
                  (value) => setState(() => _filter = value),
                ),
                const SizedBox(height: 8),
                if (notices.isEmpty)
                  _emptyState(
                    '${_filter.toLowerCase()} notifications from your documents will appear here.',
                  )
                else
                  ...notices.map(
                    (notice) => _noticeTile(notice, read.contains(notice.id)),
                  ),
                if (_notices().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      await DocumentDemo.instance.markNotificationsRead(
                        _notices().map((notice) => notice.id),
                      );
                      if (mounted) {
                        setState(
                          () => _readIds = DocumentDemo.instance
                              .readNotificationIds(),
                        );
                      }
                    },
                    icon: const Icon(Icons.done_all, size: 17),
                    label: const Text('Mark all as read'),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _noticeTile(_DocumentNotice notice, bool read) {
    final doc = notice.document;
    final isApproved = doc.status == ReviewStatus.approved;
    final isPending = doc.status == ReviewStatus.pending;
    final color = isPending
        ? const Color(0xFFFF9300)
        : isApproved
        ? const Color(0xFF17A34A)
        : const Color(0xFFE9233F);
    final message = isPending
        ? 'Your document “${doc.title}” is pending review.'
        : isApproved
        ? 'Your document “${doc.title}” has been approved.'
        : 'Your document “${doc.title}” was rejected. ${doc.reason}';
    return InkWell(
      onTap: () async {
        await DocumentDemo.instance.markNotificationsRead([notice.id]);
        if (mounted) {
          setState(
            () => _readIds = DocumentDemo.instance.readNotificationIds(),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 6),
        color: Colors.white,
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(
                isPending
                    ? Icons.schedule
                    : isApproved
                    ? Icons.check_circle
                    : Icons.cancel,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 11,
                    color: _navy,
                    fontWeight: read ? FontWeight.w400 : FontWeight.w700,
                  ),
                ),
              ),
              if (!read)
                const Padding(
                  padding: EdgeInsets.only(left: 5),
                  child: CircleAvatar(radius: 3, backgroundColor: _purple),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentNotice {
  const _DocumentNotice({required this.id, required this.document});
  final String id;
  final StudyDocument document;
}

String _formatSize(int bytes) => bytes >= 1024 * 1024
    ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
    : '${(bytes / 1024).ceil()} KB';

String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9C7BFF)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(13),
    );
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, (distance + 5).clamp(0, metric.length)),
          paint,
        );
        distance += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
