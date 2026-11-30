import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);
  final AuthRepository _repository;
  bool _loading = false;
  bool get isLoading => _loading;
  DemoUser? get currentUser => _repository.currentUser;
  Future<DemoUser?> restoreSession() => _repository.restoreSession();
  Future<void> signOut() => _repository.signOut();

  Future<void> _run(Future<void> Function() action) async {
    if (_loading) return;
    _loading = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<DemoUser?> signIn(String email, String password) async {
    DemoUser? user;
    await _run(() async {
      user = await _repository.signIn(email: email, password: password);
    });
    return user;
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String department,
    required String year,
    required String password,
  }) => _run(() async {
    await _repository.signUp(
      name: name,
      email: email,
      department: department,
      year: year,
      password: password,
    );
  });
}
