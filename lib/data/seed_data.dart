import '../models/channel_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

/// Deterministic seed data used on first launch before local modifications exist.
class SeedData {
  SeedData._();

  static const String workspaceName = 'HubWorkspace';

  /// Default demo account credentials shown on the login screen for quick testing.
  static const AppUser demoUser = AppUser(
    id: 'user_alex',
    displayName: 'Alex Morgan',
    username: 'alex',
    email: 'alex@acme.dev',
    title: 'Flutter Engineer',
    avatarColorHex: 0xFF101C2C,
    presence: UserPresence.online,
    password: 'password123',
  );

  /// Available workspace teammates for direct messaging.
  static const List<AppUser> peers = [
    AppUser(
      id: 'user_priya',
      displayName: 'Priya Nair',
      username: 'priya',
      email: 'priya@acme.dev',
      title: 'Product Designer',
      avatarColorHex: 0xFF1C9C91,
      presence: UserPresence.online,
    ),
    AppUser(
      id: 'user_marcus',
      displayName: 'Marcus Chen',
      username: 'marcus',
      email: 'marcus@acme.dev',
      title: 'Tech Lead',
      avatarColorHex: 0xFF1264A3,
      presence: UserPresence.online,
    ),
    AppUser(
      id: 'user_sofia',
      displayName: 'Sofia Patel',
      username: 'sofia',
      email: 'sofia@acme.dev',
      title: 'QA Engineer',
      avatarColorHex: 0xFFD14B72,
      presence: UserPresence.away,
    ),
    AppUser(
      id: 'user_daniel',
      displayName: 'Daniel Okafor',
      username: 'daniel',
      email: 'daniel@acme.dev',
      title: 'Backend Developer',
      avatarColorHex: 0xFFC27803,
      presence: UserPresence.offline,
    ),
  ];

  /// Default workspace channels.
  static const List<Channel> channels = [
    Channel(
      id: 'general',
      name: 'general',
      description: 'Company-wide announcements and team updates.',
      memberCount: 24,
    ),
    Channel(
      id: 'engineering',
      name: 'engineering',
      description: 'Architecture, pull requests, and release coordination.',
      memberCount: 14,
    ),
    Channel(
      id: 'design',
      name: 'design',
      description: 'UI reviews, design system tokens, and prototypes.',
      memberCount: 9,
    ),
    Channel(
      id: 'random',
      name: 'random',
      description: 'Coffee chats, memes, and weekend plans.',
      memberCount: 24,
    ),
    Channel(
      id: 'announcements',
      name: 'announcements',
      description: 'Important updates from leadership and ops.',
      memberCount: 24,
      isPrivate: true,
    ),
  ];

  /// Initial unread counts so the badge indicator is immediately demonstrable.
  static Map<String, int> initialUnreadCounts() => {
        'channel:general': 0,
        'channel:engineering': 3,
        'channel:design': 2,
        'channel:random': 1,
        'channel:announcements': 2,
        'dm:user_priya': 2,
        'dm:user_marcus': 1,
        'dm:user_sofia': 0,
        'dm:user_daniel': 0,
      };

  /// Pool of avatar colors assigned to newly registered accounts.
  static const List<int> avatarPalette = [
    0xFF101C2C,
    0xFF1C9C91,
    0xFF1B2A3C,
    0xFF2F6F8F,
    0xFF3A8D84,
    0xFF4F6D8A,
    0xFF263547,
  ];

  /// Generates realistic initial conversations anchored relative to [now].
  static Map<String, List<ChatMessage>> initialMessages({DateTime? now}) {
    final base = now ?? DateTime.now();
    final yesterday = DateTime(base.year, base.month, base.day - 1);
    final today = DateTime(base.year, base.month, base.day);

    DateTime at(DateTime day, int hour, int minute) =>
        DateTime(day.year, day.month, day.day, hour, minute);

    ChatMessage msg({
      required String id,
      required String conversationId,
      required AppUser sender,
      required String text,
      required DateTime timestamp,
    }) {
      return ChatMessage(
        id: id,
        conversationId: conversationId,
        senderId: sender.id,
        senderName: sender.displayName,
        senderColorHex: sender.avatarColorHex,
        text: text,
        timestamp: timestamp,
      );
    }

    final priya = peers[0];
    final marcus = peers[1];
    final sofia = peers[2];
    final daniel = peers[3];

    return {
      'channel:general': [
        msg(
          id: 'g1',
          conversationId: 'channel:general',
          sender: marcus,
          text:
              'Good morning team! Sprint 14 kicks off today. Please check the board for updated priorities.',
          timestamp: at(yesterday, 9, 15),
        ),
        msg(
          id: 'g2',
          conversationId: 'channel:general',
          sender: priya,
          text:
              'I uploaded the revised mobile navigation mockups in Figma. Feedback welcome before standup!',
          timestamp: at(yesterday, 9, 42),
        ),
        msg(
          id: 'g3',
          conversationId: 'channel:general',
          sender: demoUser,
          text:
              'Looks super clean, Priya! I will start wiring the responsive sidebar with Provider today.',
          timestamp: at(yesterday, 10, 5),
        ),
        msg(
          id: 'g4',
          conversationId: 'channel:general',
          sender: sofia,
          text:
              'Heads up: QA regression suite is scheduled for 3:00 PM today. Please keep PR titles descriptive.',
          timestamp: at(today, 9, 10),
        ),
        msg(
          id: 'g5',
          conversationId: 'channel:general',
          sender: daniel,
          text:
              'Staging environment is back online and healthy. Let me know if anyone hits rate limits.',
          timestamp: at(today, 9, 28),
        ),
      ],
      'channel:engineering': [
        msg(
          id: 'e1',
          conversationId: 'channel:engineering',
          sender: marcus,
          text:
              'Quick reminder: keep all channel and DM state centralized inside ChatProvider.',
          timestamp: at(yesterday, 15, 20),
        ),
        msg(
          id: 'e2',
          conversationId: 'channel:engineering',
          sender: daniel,
          text:
              'Local persistence via shared_preferences is working smoothly across cold restarts.',
          timestamp: at(today, 8, 55),
        ),
        msg(
          id: 'e3',
          conversationId: 'channel:engineering',
          sender: marcus,
          text:
              'Did anyone benchmark the message search highlighting on large threads yet?',
          timestamp: at(today, 9, 40),
        ),
        msg(
          id: 'e4',
          conversationId: 'channel:engineering',
          sender: sofia,
          text:
              'Tested with 200+ messages — scrolling and keyword highlighting stay at 60fps on Android!',
          timestamp: at(today, 10, 2),
        ),
      ],
      'channel:design': [
        msg(
          id: 'd1',
          conversationId: 'channel:design',
          sender: priya,
          text:
              'Let us stick with deep navy (#101C2C) and slate navy (#1B2A3C) for the sidebar and ice white (#F4F7FA) for the message pane.',
          timestamp: at(yesterday, 14, 12),
        ),
        msg(
          id: 'd2',
          conversationId: 'channel:design',
          sender: priya,
          text:
              'Updated the unread badge color to mint (#65D6C6) with navy text for crisp contrast on dark navigation rows.',
          timestamp: at(today, 9, 18),
        ),
        msg(
          id: 'd3',
          conversationId: 'channel:design',
          sender: marcus,
          text: 'Love the readability! The active blue highlight pops nicely.',
          timestamp: at(today, 9, 34),
        ),
      ],
      'channel:random': [
        msg(
          id: 'r1',
          conversationId: 'channel:random',
          sender: daniel,
          text: 'Who is up for pour-over coffee after standup? ☕',
          timestamp: at(yesterday, 11, 5),
        ),
        msg(
          id: 'r2',
          conversationId: 'channel:random',
          sender: sofia,
          text: 'Count me in! Also bringing homemade cookies for the team.',
          timestamp: at(today, 9, 50),
        ),
      ],
      'channel:announcements': [
        msg(
          id: 'a1',
          conversationId: 'channel:announcements',
          sender: marcus,
          text:
              'Welcome to the new Flutter Chat workspace! Try searching messages or switching between channels and DMs.',
          timestamp: at(yesterday, 8, 30),
        ),
        msg(
          id: 'a2',
          conversationId: 'channel:announcements',
          sender: marcus,
          text:
              'Release APK builds will be verified every Friday before the weekly demo.',
          timestamp: at(today, 8, 45),
        ),
      ],
      'dm:user_priya': [
        msg(
          id: 'dp1',
          conversationId: 'dm:user_priya',
          sender: priya,
          text: 'Hey Alex! Do you have a minute to check the composer spacing?',
          timestamp: at(today, 9, 12),
        ),
        msg(
          id: 'dp2',
          conversationId: 'dm:user_priya',
          sender: priya,
          text:
              'I think 12px border radius with a subtle send button feels much closer to Slack.',
          timestamp: at(today, 9, 14),
        ),
      ],
      'dm:user_marcus': [
        msg(
          id: 'dm1',
          conversationId: 'dm:user_marcus',
          sender: demoUser,
          text: 'Just pushed the Provider refactor for review!',
          timestamp: at(yesterday, 17, 10),
        ),
        msg(
          id: 'dm2',
          conversationId: 'dm:user_marcus',
          sender: marcus,
          text:
              'Awesome — reviewing it now. The separation between AuthProvider and ChatProvider is super clean.',
          timestamp: at(today, 9, 32),
        ),
      ],
      'dm:user_sofia': [
        msg(
          id: 'ds1',
          conversationId: 'dm:user_sofia',
          sender: sofia,
          text:
              'Let me know once the unread badge update is ready and I will verify it on mobile.',
          timestamp: at(yesterday, 16, 4),
        ),
      ],
      'dm:user_daniel': [
        msg(
          id: 'dd1',
          conversationId: 'dm:user_daniel',
          sender: daniel,
          text: 'Shout if you need any extra mock payloads for the search tests!',
          timestamp: at(yesterday, 13, 22),
        ),
      ],
    };
  }
}
