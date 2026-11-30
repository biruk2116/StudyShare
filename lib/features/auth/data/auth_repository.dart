import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum UserRole { admin, student, lecturer }

class DemoUser {
  DemoUser({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.year,
    required this.role,
    required this.passwordHash,
  });
  final String id, name, email, department, year, passwordHash;
  final UserRole role;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'department': department,
    'year': year,
    'role': role.name,
    'passwordHash': passwordHash,
  };
  factory DemoUser.fromJson(Map<String, dynamic> j) => DemoUser(
    id: j['id'],
    name: j['name'],
    email: j['email'],
    department: j['department'],
    year: j['year'],
    role: UserRole.values.byName(j['role']),
    passwordHash: j['passwordHash'],
  );
}

class AuthRepository {
  AuthRepository({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _usersKey = 'studyshare.demo.users';
  static const _sessionKey = 'studyshare.demo.session';
  Future<List<DemoUser>> _users() async {
    final raw = await _storage.read(key: _usersKey);
    if (raw != null) {
      return (jsonDecode(raw) as List)
          .map((e) => DemoUser.fromJson(e))
          .toList();
    }
    final seed = [
      _demo(
        'admin-1',
        'StudyShare Admin',
        'admin@studyshare.demo',
        'Administration',
        'Staff',
        UserRole.admin,
        'AdminDemo123',
      ),
      _demo(
        'student-1',
        'Amina Student',
        'student@studyshare.demo',
        'Computer Science',
        '2nd Year',
        UserRole.student,
        'StudentDemo123',
      ),
      _demo(
        'lecturer-1',
        'David Lecturer',
        'lecturer@studyshare.demo',
        'Engineering',
        'Staff',
        UserRole.lecturer,
        'LecturerDemo123',
      ),
    ];
    await _saveUsers(seed);
    return seed;
  }

  static DemoUser _demo(
    String id,
    String name,
    String email,
    String department,
    String year,
    UserRole role,
    String password,
  ) => DemoUser(
    id: id,
    name: name,
    email: email,
    department: department,
    year: year,
    role: role,
    passwordHash: _hash(password),
  );
  Future<void> _saveUsers(List<DemoUser> users) => _storage.write(
    key: _usersKey,
    value: jsonEncode(users.map((u) => u.toJson()).toList()),
  );
  static String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();
  DemoUser? _current;
  DemoUser? get currentUser => _current;
  Future<DemoUser?> restoreSession() async {
    final id = await _storage.read(key: _sessionKey);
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
    await _storage.write(key: _sessionKey, value: _current!.id);
    return _current!;
  }

  Future<DemoUser> signUp({
    required String name,
    required String email,
    required String department,
    required String year,
    required String password,
  }) async {
    final users = await _users();
    if (users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase())) {
      throw Exception('An account with this email already exists');
    }
    final user = DemoUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      email: email.trim(),
      department: department,
      year: year,
      role: UserRole.student,
      passwordHash: _hash(password),
    );
    users.add(user);
    await _saveUsers(users);
    return user;
  }

  Future<void> signOut() async {
    _current = null;
    await _storage.delete(key: _sessionKey);
  }

  Future<void> saveRememberedEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _storage.delete(key: 'studyshare.remembered_email');
    } else {
      await _storage.write(key: 'studyshare.remembered_email', value: email);
    }
  }

  Future<String?> readRememberedEmail() =>
      _storage.read(key: 'studyshare.remembered_email');
}
