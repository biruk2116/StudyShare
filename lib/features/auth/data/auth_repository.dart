import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/academic_catalog.dart';

enum UserRole { admin, student }

class DemoUser {
  DemoUser({
    required this.id,
    required this.name,
    required this.email,
    required this.university,
    required this.department,
    required this.year,
    required this.semester,
    required this.role,
    required this.passwordHash,
  });

  final String id;
  final String name;
  final String email;
  final String university;
  final String department;
  final String year;
  final String semester;
  final UserRole role;
  final String passwordHash;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'university': university,
    'department': department,
    'year': year,
    'semester': semester,
    'role': role.name,
    'passwordHash': passwordHash,
  };

  factory DemoUser.fromJson(Map<String, dynamic> j) => DemoUser(
    id: j['id'] as String,
    name: j['name'] as String,
    email: j['email'] as String,
    university:
        (j['university'] as String?) ?? AcademicCatalog.defaultUniversity,
    department: j['department'] as String,
    year: j['year'] as String,
    semester: (j['semester'] as String?) ?? 'Semester 1',
    role: UserRole.values.firstWhere(
      (r) => r.name == j['role'],
      orElse: () => UserRole.student,
    ),
    passwordHash: j['passwordHash'] as String,
  );
}

class AuthRepository {
  AuthRepository({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static final Map<String, String> _memoryFallback = {};

  static const _usersKey = 'studyshare.demo.users.v2';
  static const _sessionKey = 'studyshare.demo.session.v2';
  static const _rememberedEmailKey = 'studyshare.remembered_email';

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
      // Fallback kept in memory for headless tests.
    } on PlatformException {
      // Fallback kept in memory when platform keystore is unavailable.
    }
  }

  Future<void> _deleteKey(String key) async {
    _memoryFallback.remove(key);
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      // Fallback already cleared.
    } on PlatformException {
      // Fallback already cleared.
    }
  }

  Future<List<DemoUser>> _users() async {
    final raw = await _readKey(_usersKey);
    if (raw != null) {
      final decoded = (jsonDecode(raw) as List)
          .where(
            (e) =>
                e is Map &&
                (e['role'] == UserRole.admin.name ||
                    e['role'] == UserRole.student.name),
          )
          .map((e) => DemoUser.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (decoded.isNotEmpty) return decoded;
    }
    final seed = [
      _demo(
        id: 'admin-1',
        name: 'StudyShare Admin',
        email: 'admin@studyshare.demo',
        university: AcademicCatalog.defaultUniversity,
        department: 'Administration',
        year: 'Staff',
        semester: 'All',
        role: UserRole.admin,
        password: 'AdminDemo123',
      ),
      _demo(
        id: 'CS-2026-001',
        name: 'Amina Hassan',
        email: 'cs.student@studyshare.demo',
        university: AcademicCatalog.defaultUniversity,
        department: 'Computer Science',
        year: '4th Year',
        semester: 'Semester 1',
        role: UserRole.student,
        password: 'StudentDemo123',
      ),
      _demo(
        id: 'IT-2026-002',
        name: 'Bereket Tadesse',
        email: 'it.student@studyshare.demo',
        university: AcademicCatalog.defaultUniversity,
        department: 'Information Technology',
        year: '3rd Year',
        semester: 'Semester 1',
        role: UserRole.student,
        password: 'StudentDemo123',
      ),
      _demo(
        id: 'SE-2026-003',
        name: 'Sara Mekonnen',
        email: 'se.student@studyshare.demo',
        university: AcademicCatalog.defaultUniversity,
        department: 'Software Engineering',
        year: '2nd Year',
        semester: 'Semester 2',
        role: UserRole.student,
        password: 'StudentDemo123',
      ),
    ];
    await _saveUsers(seed);
    return seed;
  }

  static DemoUser _demo({
    required String id,
    required String name,
    required String email,
    required String university,
    required String department,
    required String year,
    required String semester,
    required UserRole role,
    required String password,
  }) => DemoUser(
    id: id,
    name: name,
    email: email,
    university: university,
    department: department,
    year: year,
    semester: semester,
    role: role,
    passwordHash: _hash(password),
  );

  Future<void> _saveUsers(List<DemoUser> users) =>
      _writeKey(_usersKey, jsonEncode(users.map((u) => u.toJson()).toList()));

  static String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  DemoUser? _current;
  DemoUser? get currentUser => _current;

  Future<DemoUser?> restoreSession() async {
    final id = await _readKey(_sessionKey);
    if (id == null) return null;
    for (final u in await _users()) {
      if (u.id == id) {
        _current = u;
        return u;
      }
    }
    return null;
  }

  Future<DemoUser> signIn({
    required String email,
    required String password,
  }) async {
    final users = await _users();
    final matches = users.where(
      (u) =>
          u.email.toLowerCase() == email.trim().toLowerCase() &&
          u.passwordHash == _hash(password),
    );
    if (matches.isEmpty) throw Exception('Incorrect email or password');
    _current = matches.first;
    await _writeKey(_sessionKey, _current!.id);
    return _current!;
  }

  Future<DemoUser> signUp({
    required String name,
    required String email,
    required String university,
    required String department,
    required String year,
    required String semester,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanUni = university.trim();
    final cleanDept = department.trim();
    final cleanYear = year.trim();
    final cleanSem = semester.trim();

    if (cleanName.length < 2) throw Exception('Enter your full name');
    if (cleanUni.isEmpty) throw Exception('Select your university');
    if (cleanDept.isEmpty) throw Exception('Select your department');
    if (cleanYear.isEmpty) throw Exception('Select your academic year');
    if (cleanSem.isEmpty) throw Exception('Select your semester');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(cleanEmail)) {
      throw Exception('Enter a valid email address');
    }

    final users = await _users();
    if (users.any((u) => u.email.toLowerCase() == cleanEmail.toLowerCase())) {
      throw Exception('An account with this email already exists');
    }

    final deptCode = AcademicCatalog.shortDepartmentName(cleanDept);
    final studentNumber =
        (users.where((u) => u.role == UserRole.student).length + 1)
            .toString()
            .padLeft(3, '0');
    final user = DemoUser(
      id: '$deptCode-${DateTime.now().year}-$studentNumber',
      name: cleanName,
      email: cleanEmail,
      university: cleanUni,
      department: cleanDept,
      year: cleanYear,
      semester: cleanSem,
      // Public registration is strictly for students; admins cannot self-register.
      role: UserRole.student,
      passwordHash: _hash(password),
    );
    users.add(user);
    await _saveUsers(users);
    return user;
  }

  Future<void> signOut() async {
    _current = null;
    await _deleteKey(_sessionKey);
  }

  Future<void> saveRememberedEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _deleteKey(_rememberedEmailKey);
    } else {
      await _writeKey(_rememberedEmailKey, email);
    }
  }

  Future<String?> readRememberedEmail() => _readKey(_rememberedEmailKey);
}
