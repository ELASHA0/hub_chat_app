import 'package:flutter/material.dart';

import '../widgets/chat_pane.dart';
import '../widgets/workspace_sidebar.dart';

/// Responsive Slack-like workspace shell:
/// - Displays a persistent side-by-side sidebar and chat pane on wide screens.
/// - Collapses the sidebar into a slide-out [Drawer] on narrow/mobile screens.
class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  static const double desktopBreakpoint = 800;

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide =
            constraints.maxWidth >= WorkspaceScreen.desktopBreakpoint;

        if (isWide) {
          return const Scaffold(
            body: Row(
              children: [
                WorkspaceSidebar(),
                Expanded(
                  child: ChatPane(showMenuButton: false),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          key: _scaffoldKey,
          drawer: Drawer(
            width: 292,
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: WorkspaceSidebar(
              onConversationSelected: () {
                if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          body: ChatPane(
            showMenuButton: true,
            onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        );
      },
    );
  }
}
