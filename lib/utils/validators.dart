/// Reusable form validation helpers for authentication and channel dialogs.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _usernameRegex = RegExp(r'^[a-zA-Z0-9._-]{3,24}$');

  static final RegExp _channelNameRegex = RegExp(r'^[a-z0-9][a-z0-9-_]{1,30}$');

  /// Validates either an email address or a username for the login field.
  static String? emailOrUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email or username.';
    }
    if (trimmed.contains('@')) {
      if (!_emailRegex.hasMatch(trimmed)) {
        return 'Please enter a valid email address.';
      }
      return null;
    }
    if (!_usernameRegex.hasMatch(trimmed)) {
      return 'Username must be 3–24 characters (letters, numbers, ., _, -).';
    }
    return null;
  }

  /// Validates a strict email address for signup.
  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validates a username handle for signup.
  static String? username(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please choose a username.';
    }
    if (!_usernameRegex.hasMatch(trimmed)) {
      return 'Use 3–24 characters: letters, numbers, dot, underscore, or dash.';
    }
    return null;
  }

  /// Validates a user's display name for signup.
  static String? displayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters long.';
    }
    return null;
  }

  /// Validates a password with minimum length rules.
  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password.';
    }
    if (raw.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    return null;
  }

  /// Validates that confirmation matches [originalPassword].
  static String? confirmPassword(String? value, String originalPassword) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password.';
    }
    if (raw != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Validates a Slack-style channel name (lowercase, dashes/underscores).
  static String? channelName(String? value) {
    final normalized = (value ?? '').trim().toLowerCase().replaceAll(' ', '-');
    if (normalized.isEmpty) {
      return 'Please enter a channel name.';
    }
    if (!_channelNameRegex.hasMatch(normalized)) {
      return 'Use 2–31 lowercase letters, numbers, dashes, or underscores.';
    }
    return null;
  }
}
