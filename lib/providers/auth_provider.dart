import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/user_model.dart';
import '../services/local_storage_service.dart';

/// Manages simulated authentication, user session persistence, and validation errors.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required LocalStorageService storage}) : _storage = storage {
    _hydrate();
  }

  final LocalStorageService _storage;

  List<AppUser> _registeredUsers = [];
  AppUser? _currentUser;
  String? _errorMessage;
  bool _isBusy = false;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _isBusy;

  void _hydrate() {
    final storedUsers = _storage.loadRegisteredUsers();
    if (storedUsers != null && storedUsers.isNotEmpty) {
      _registeredUsers = storedUsers;
    } else {
      _registeredUsers = [SeedData.demoUser];
      _storage.saveRegisteredUsers(_registeredUsers);
    }

    _currentUser = _storage.loadCurrentUser();
  }

  /// Clears any displayed authentication error banner.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Authenticates a user using either their email address or username.
  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    final normalized = identifier.trim().toLowerCase();

    final matchingUser = _registeredUsers.where((user) {
      return user.email.toLowerCase() == normalized ||
          user.username.toLowerCase() == normalized;
    }).firstOrNull;

    if (matchingUser == null) {
      _errorMessage =
          'No account found for "$identifier". Try alex@acme.dev or create an account.';
      _isBusy = false;
      notifyListeners();
      return false;
    }

    if (matchingUser.password != password) {
      _errorMessage = 'Incorrect password. Please try again.';
      _isBusy = false;
      notifyListeners();
      return false;
    }

    _currentUser = matchingUser;
    await _storage.saveCurrentUser(matchingUser);
    _isBusy = false;
    notifyListeners();
    return true;
  }

  /// Registers a new local user account and starts their session immediately.
  Future<bool> signup({
    required String displayName,
    required String username,
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = username.trim().toLowerCase();

    final emailTaken = _registeredUsers.any(
      (user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (emailTaken) {
      _errorMessage = 'An account with that email already exists.';
      _isBusy = false;
      notifyListeners();
      return false;
    }

    final usernameTaken = _registeredUsers.any(
      (user) => user.username.toLowerCase() == normalizedUsername,
    );
    if (usernameTaken) {
      _errorMessage = 'That username is already taken. Please pick another.';
      _isBusy = false;
      notifyListeners();
      return false;
    }

    final colorHex = SeedData
        .avatarPalette[_registeredUsers.length % SeedData.avatarPalette.length];

    final newUser = AppUser(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      displayName: displayName.trim(),
      username: normalizedUsername,
      email: normalizedEmail,
      title: 'Workspace Member',
      avatarColorHex: colorHex,
      presence: UserPresence.online,
      password: password,
    );

    _registeredUsers = [..._registeredUsers, newUser];
    _currentUser = newUser;

    await _storage.saveRegisteredUsers(_registeredUsers);
    await _storage.saveCurrentUser(newUser);

    _isBusy = false;
    notifyListeners();
    return true;
  }

  /// Ends the active session while keeping local accounts and chat history intact.
  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await _storage.saveCurrentUser(null);
    notifyListeners();
  }
}
