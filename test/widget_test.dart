import 'package:chat_app/main.dart';
import 'package:chat_app/services/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LocalStorageService> _createStorage() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return LocalStorageService(prefs);
}

void main() {
  testWidgets('Splash screen displays app name and transitions to AuthScreen',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = await _createStorage();
    await tester.pumpWidget(SlackChatApp(storage: storage));

    expect(find.text('HubChat'), findsOneWidget);
    expect(find.text('Where your team talks'), findsOneWidget);

    // Wait for splash duration (1900ms) + AnimatedSwitcher fade (420ms)
    await tester.pumpAndSettle(const Duration(milliseconds: 2500));

    // AuthScreen shows app name over the background plus Sign in / Create account
    expect(find.text('HubChat'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('Shows validation errors on empty login submit', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = await _createStorage();
    await tester.pumpWidget(SlackChatApp(storage: storage, showSplash: false));

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Please enter your email or username.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });

  testWidgets('Demo login opens workspace, clears unread badge, and sends message',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = await _createStorage();
    await tester.pumpWidget(SlackChatApp(storage: storage, showSplash: false));

    // Auto-fill demo credentials and sign in
    await tester.tap(find.text('Auto-fill'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    // Workspace loads with #general active
    expect(find.text('#general'), findsOneWidget);
    expect(find.text('engineering'), findsOneWidget);
    expect(find.text('3'), findsWidgets); // unread badge for #engineering

    // Switch to #engineering — its unread badge (3) should clear immediately
    await tester.tap(find.text('engineering'));
    await tester.pumpAndSettle();
    expect(find.text('#engineering'), findsOneWidget);
    expect(find.text('3'), findsNothing);

    // Send a new message in #engineering
    const messageText = 'Hello from widget test!';
    await tester.enterText(
      find.widgetWithText(TextField, 'Message #engineering'),
      messageText,
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text(messageText), findsOneWidget);

    // Switch to a DM thread and verify message sending
    await tester.tap(find.text('Priya Nair'));
    await tester.pumpAndSettle();
    expect(find.text('Product Designer • Active'), findsOneWidget);

    // Open in-channel search and verify match count feedback
    await tester.tap(find.byTooltip('Search messages'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Search conversation with Priya Nair...'),
      'composer',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('1 match across 1 message'), findsOneWidget);
  });

  testWidgets('Signup creates a new account and persists session', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = await _createStorage();
    await tester.pumpWidget(SlackChatApp(storage: storage, showSplash: false));

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Jordan Rivera',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'jordan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'jordan@acme.dev',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'secret123',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Create account').last);
    await tester.pumpAndSettle();

    expect(find.text('Jordan Rivera'), findsOneWidget);
    expect(find.text('@jordan'), findsOneWidget);
    expect(storage.loadCurrentUser()?.email, 'jordan@acme.dev');
  });

  testWidgets('Create channel dialog closes cleanly without controller errors',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = await _createStorage();
    await tester.pumpWidget(SlackChatApp(storage: storage, showSplash: false));

    // Sign in with demo account
    await tester.tap(find.text('Auto-fill'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    // Open Create a channel dialog
    await tester.tap(find.byTooltip('Create channel'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Channel name'),
      'attendance',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));

    // Pump mid-transition and settle to ensure controllers stay alive until unmount
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('#attendance'), findsOneWidget);
  });
}
