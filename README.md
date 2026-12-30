# HubChat — Slack-like Flutter Chat UI

A clean, modern, responsive Slack-inspired messaging frontend built with **Flutter** and **Provider**, complete with simulated local authentication, channels, direct messages, persistent local storage, real-time unread badges, and in-conversation keyword search with highlighting.

---

## Features

### Core Requirements
- **Login & Signup UI**
  - Toggle smoothly between **Sign in** and **Create account**.
  - Simulated authentication stored locally with `shared_preferences` (no backend required).
  - Full input validation (full name, username, email/username, password length, password confirmation) with inline error messages and an error banner for invalid credentials or duplicates.
  - One-tap **Auto-fill** helper for the demo account (`alex@acme.dev` / `password123`).
  - Persistent session restore on app relaunch and sign-out confirmation dialog.
- **Channel List**
  - Deep aubergine Slack-inspired sidebar displaying workspace channels (`#general`, `#engineering`, `#design`, `#random`, `#announcements`).
  - Clear active-channel highlight (`#1164A3`) and bold unread styling.
  - Ability to create new public or private channels via the **`+`** button.
- **Messages Screen**
  - Displays sender avatar, sender name, `you` badge for your own messages, timestamp, and message content.
  - Consecutive messages from the same sender are cleanly grouped within a 5-minute window, with day separators (`Yesterday`, `Today`).
  - Scrollable message timeline keeping the latest messages at the bottom (auto-scrolls on channel open and send).
  - Bordered message composer with **Enter-to-send** on desktop/web (`Shift+Enter` for newline) and send button on mobile, persisted locally.
- **Direct Messages (DMs)**
  - Teammate list with initials avatars and availability dots (`Active`, `Away`, `Offline`).
  - Clicking any teammate opens their 1-on-1 DM thread where messages can be sent and persisted locally.
- **Responsive UI/UX**
  - Persistent split sidebar + chat pane on wide screens (`>= 800px`).
  - Slide-out navigation `Drawer` on mobile screens with a live unread badge on the menu icon showing remaining unread messages in other chats.

### Bonus Features Implemented
- **Message Search with Keyword Highlighting**
  - Toggleable search bar in the chat header for both channels and DMs.
  - Highlights every case-insensitive match directly inside messages using `HighlightedText`.
  - Displays live match statistics (e.g. *`2 matches across 2 messages — highlighted below.`*).
  - Optional **Matches only** filter chip to focus strictly on matching messages.
- **Real-time Unread Badge Indicator**
  - Displays unread counts per channel, per DM, and as a total summary in the workspace header.
  - Resets immediately when a conversation is opened and persists via `shared_preferences`.
  - Includes a **Simulate incoming message** button (bell icon in the sidebar header) so reviewers can test real-time unread badge increments on other channels/DMs instantly.

---

## State Management

This project uses **`provider`** (`^6.1.6`) with `MultiProvider` configured at the root ([lib/main.dart](lib/main.dart)):

| Provider | Responsibility |
| --- | --- |
| `AuthProvider` | Manages simulated login, signup, logout, registered local accounts, active user session persistence, and auth error state. |
| `ChatProvider` | Synced via `ChangeNotifierProxyProvider<AuthProvider, ChatProvider>`. Manages channels, DM users, messages per conversation, active channel/DM selection, real-time unread counts, channel creation, simulated incoming messages, and search/highlight state. |

All mutations persist locally through [LocalStorageService](lib/services/local_storage_service.dart) (`shared_preferences`), so sessions, custom channels, messages, and unread counts survive app restarts.

---

## Project Structure

```text
lib/
├── main.dart                     # Entry point, SharedPreferences init, MultiProvider & AuthGate
├── theme/
│   └── app_theme.dart            # Slack-inspired color palette & Material 3 theme
├── models/
│   ├── user_model.dart           # AppUser & UserPresence
│   ├── channel_model.dart        # Channel model
│   ├── message_model.dart        # ChatMessage model
│   └── conversation_target.dart  # Active channel vs DM identifier
├── data/
│   └── seed_data.dart            # Demo account, channels, teammates, and initial messages
├── services/
│   └── local_storage_service.dart# SharedPreferences persistence wrapper
├── providers/
│   ├── auth_provider.dart        # Global auth & session state
│   └── chat_provider.dart        # Global channels, DMs, messages, unread & search state
├── utils/
│   ├── validators.dart           # Form validation helpers
│   └── date_formatter.dart       # Timestamp & day divider formatting
├── screens/
│   ├── auth_screen.dart          # Responsive Login / Signup screen
│   └── workspace_screen.dart     # Responsive Sidebar + ChatPane shell
└── widgets/
    ├── workspace_sidebar.dart    # Aubergine navigation sidebar & create-channel dialog
    ├── channel_tile.dart         # Channel row with active state & unread badge
    ├── dm_user_tile.dart         # DM row with presence avatar & unread badge
    ├── chat_pane.dart            # Messages screen, header, search bar & timeline
    ├── message_bubble.dart       # Grouped message item & DayDivider
    ├── message_composer.dart     # Bordered composer with Enter-to-send
    ├── highlighted_text.dart     # Case-insensitive keyword highlighter
    ├── unread_badge.dart         # Unread count pill widget
    └── user_avatar.dart          # Initials avatar with optional presence dot
```

---

## Getting Started

### Prerequisites
- Flutter SDK `>= 3.24.0` (tested on Flutter `3.27.0` / Dart `3.6.0`)
- Android Studio / Xcode / Chrome (depending on target platform)

### Setup Instructions
```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run widget tests
flutter test

# 4. Run the app
flutter run
```

### Demo Credentials
- **Email:** `alex@acme.dev` (or username `alex`)
- **Password:** `password123`

You can also register any new local account from the **Create account** tab.

---

## Building a Release Android APK

```bash
flutter build apk --release
```

The release APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`
