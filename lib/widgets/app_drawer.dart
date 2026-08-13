import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/profile_service.dart';
import '../views/tickets/ticket_list_screen.dart';
import '../views/interventions/intervention_list_screen.dart';
import '../views/repairs/repair_list_screen.dart';
import '../views/vp_visits/vp_visit_list_screen.dart';
import '../views/documents/document_list_screen.dart';
import '../views/profile/profile_screen.dart';

class AppDrawer extends StatefulWidget {
  final String currentRoute;

  const AppDrawer({super.key, required this.currentRoute});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileService = Provider.of<ProfileService>(context, listen: false);
      if (profileService.user == null) {
        profileService.fetchProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileService = Provider.of<ProfileService>(context);
    final user = profileService.user;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.fullName ?? 'Loading...'),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 40,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  route: 'dashboard',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'dashboard') return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.assignment,
                  title: 'Tickets',
                  route: 'tickets',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'tickets') return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TicketListScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.build,
                  title: 'Interventions',
                  route: 'interventions',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'interventions') return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const InterventionListScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.handyman,
                  title: 'Repairs',
                  route: 'repairs',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'repairs') return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RepairListScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.verified,
                  title: 'Periodic Verifications (VP)',
                  route: 'vp_visits',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'vp_visits') return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const VpVisitListScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.folder,
                  title: 'Documents',
                  route: 'documents',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'documents') return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DocumentListScreen()),
                    );
                  },
                ),
                const Divider(),
                _buildDrawerItem(
                  icon: Icons.settings,
                  title: 'Settings',
                  route: 'settings',
                  onTap: () {
                    Navigator.pop(context);
                    if (widget.currentRoute == 'settings') return;
                    // Settings is pushed on top of the current stack, or should it pop to root first?
                    // If we want Settings to be accessible from anywhere and return to where we were,
                    // we should NOT pop until root.
                    // But if we use the Drawer from top-level screens, we are always at the top-level.
                    // So pushing Settings on top of Dashboard or another top-level screen is fine.
                    // Let's decide if tapping Settings from Tickets pops to root first.
                    // If we pop to root, then pressing Back on Settings goes to Dashboard.
                    // If we DON'T pop to root, then pressing Back on Settings goes back to Tickets!
                    // Which is better? Usually, Settings is a separate screen you can return from.
                    // But if we want to treat it as a top-level section?
                    // The user said "place the settings button inside" [the menu].
                    // If it's just a button inside the menu, it can behave like the old settings button.
                    // The old settings button was in Dashboard AppBar and pushed ProfileScreen.
                    // So pushing it without popping root is consistent with old behavior.
                    // But wait, if we are on Tickets, and open Drawer, tap Settings.
                    // If we DON'T pop root, stack is: Dashboard -> Tickets -> Settings.
                    // Back goes: Settings -> Tickets.
                    // This is probably fine.
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String route,
    required VoidCallback onTap,
  }) {
    final isSelected = widget.currentRoute == route;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Theme.of(context).colorScheme.primary : null),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
      onTap: onTap,
    );
  }
}
