import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/workspace_screen.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);

  runApp(SlackChatApp(storage: storage));
}

/// Root widget configuring global [Provider] state management and theming.
class SlackChatApp extends StatelessWidget {
  const SlackChatApp({
    super.key,
    required this.storage,
    this.showSplash = true,
  });

  final LocalStorageService storage;
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(storage: storage),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (_) => ChatProvider(storage: storage),
          update: (_, auth, chat) {
            final provider = chat ?? ChatProvider(storage: storage);
            provider.syncCurrentUser(auth.currentUser);
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'HubChat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: _AppEntry(showSplash: showSplash),
      ),
    );
  }
}

/// Displays [SplashScreen] on launch and fades smoothly into [_AuthGate].
class _AppEntry extends StatefulWidget {
  const _AppEntry({required this.showSplash});

  final bool showSplash;

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  late bool _showingSplash = widget.showSplash;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: _showingSplash
          ? SplashScreen(
              key: const ValueKey('splash'),
              onFinished: () {
                if (mounted) {
                  setState(() => _showingSplash = false);
                }
              },
            )
          : const _AuthGate(key: ValueKey('auth_gate')),
    );
  }
}

/// Routes between [AuthScreen] and [WorkspaceScreen] based on session state.
class _AuthGate extends StatelessWidget {
  const _AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.select<AuthProvider, bool>(
      (auth) => auth.isAuthenticated,
    );
    return isAuthenticated ? const WorkspaceScreen() : const AuthScreen();
  }
}
