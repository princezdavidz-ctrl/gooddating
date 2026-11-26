import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../discovery/presentation/discovery_screen.dart';
import '../../matching/presentation/matches_screen.dart';
import '../../messaging/presentation/conversations_screen.dart';
import '../../calls/presentation/calls_screen.dart';
import '../../safety/presentation/safety_centre_screen.dart';\nimport '../../notifications/presentation/notifications_screen.dart';\nimport '../../devotionals/presentation/devotionals_screen.dart';\nimport '../../subscriptions/presentation/subscriptions_screen.dart';
import '../../settings/presentation/settings_screen.dart';

class CovenantDashboard extends StatefulWidget {
  const CovenantDashboard({super.key});

  @override
  State<CovenantDashboard> createState() => _CovenantDashboardState();
}

class _CovenantDashboardState extends State<CovenantDashboard> {
  int _tab = 0;

  static const _titles = ['Home', 'Discover', 'Matches', 'Messages', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomePage(onDiscover: () => setState(() => _tab = 1)),
      const DiscoveryScreen(),
      const MatchesScreen(),
      const ConversationsScreen(),
      const _ProfilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab], style: const TextStyle(fontWeight: FontWeight.bold)),
        leading: Builder(builder: (context) => IconButton(
          tooltip: 'Open menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(context).openDrawer(),
        )),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      drawer: const _CovenantDrawer(),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: CovenantColors.surface,
        indicatorColor: CovenantColors.blush,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.onDiscover});
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
    children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Good morning,', style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial')),
          Text('Welcome to Covenant', style: Theme.of(context).textTheme.headlineMedium),
        ])),
        const CircleAvatar(
          radius: 26,
          backgroundColor: CovenantColors.blush,
          child: Icon(Icons.person, color: CovenantColors.burgundy, size: 28),
        ),
      ]),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [CovenantColors.burgundy, CovenantColors.burgundyDark]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.auto_awesome, color: CovenantColors.gold, size: 18),
            SizedBox(width: 8),
            Text('YOUR JOURNEY', style: TextStyle(color: Colors.white70, fontFamily: 'Arial', letterSpacing: 1.2, fontSize: 11)),
          ]),
          const SizedBox(height: 12),
          const Text('A meaningful connection starts with being intentional.',
            style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold, height: 1.3)),
          const SizedBox(height: 8),
          const Text('Discover people who share your faith and relationship goals.',
            style: TextStyle(color: Colors.white70, fontFamily: 'Arial', height: 1.4)),
          const SizedBox(height: 18),
          Align(alignment: Alignment.centerLeft, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: CovenantColors.gold, foregroundColor: CovenantColors.burgundyDark),
            onPressed: onDiscover,
            child: const Text('Explore profiles'),
          )),
        ]),
      ),
      const SizedBox(height: 22),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Your activity', style: Theme.of(context).textTheme.titleLarge),
        const Text('Just getting started', style: TextStyle(color: CovenantColors.muted, fontSize: 11, fontFamily: 'Arial')),
      ]),
      const SizedBox(height: 12),
      Row(children: const [
        Expanded(child: _ActivityCard(icon: Icons.favorite_border, label: 'Matches', value: '0')),
        SizedBox(width: 10),
        Expanded(child: _ActivityCard(icon: Icons.visibility_outlined, label: 'Profile views', value: '0')),
        SizedBox(width: 10),
        Expanded(child: _ActivityCard(icon: Icons.chat_bubble_outline, label: 'Messages', value: '0')),
      ]),
      const SizedBox(height: 22),
      Text('A moment of reflection', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: CovenantColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: CovenantColors.border)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.menu_book_rounded, color: CovenantColors.gold, size: 25),
          SizedBox(height: 10),
          Text('“Let all that you do be done in love.”',
            style: TextStyle(color: CovenantColors.burgundyDark, fontSize: 18, fontWeight: FontWeight.bold, height: 1.4)),
          SizedBox(height: 6),
          Text('1 Corinthians 16:14', style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', fontSize: 12)),
          SizedBox(height: 8),
          Text('Build every connection on patience, kindness and respect.',
            style: TextStyle(color: CovenantColors.ink, fontFamily: 'Arial', fontSize: 13)),
        ]),
      ),
      const SizedBox(height: 22),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('People to discover', style: Theme.of(context).textTheme.titleLarge),
        TextButton(onPressed: onDiscover, child: const Text('See all')),
      ]),
      const _EmptyState(icon: Icons.people_outline, title: 'Your community is waiting',
        message: 'New profiles will appear here as people join and complete their profiles.'),
    ],
  );
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
    decoration: BoxDecoration(color: CovenantColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: CovenantColors.border)),
    child: Column(children: [
      Icon(icon, color: CovenantColors.burgundy, size: 20),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19, color: CovenantColors.burgundyDark)),
      const SizedBox(height: 3),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Arial', color: CovenantColors.muted, fontSize: 10)),
    ]),
  );
}

class _DiscoverPage extends StatelessWidget {
  const _DiscoverPage();

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('Discover with intention', style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 8),
    const Text('Explore Christian singles who are also seeking meaningful relationships.',
      style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.4)),
    const SizedBox(height: 20),
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: CovenantColors.blush, borderRadius: BorderRadius.circular(18)),
      child: const Row(children: [
        Icon(Icons.tune_rounded, color: CovenantColors.burgundy),
        SizedBox(width: 12),
        Expanded(child: Text('Your age, location, denomination and faith preferences will guide discovery.',
          style: TextStyle(color: CovenantColors.ink, fontFamily: 'Arial', fontSize: 13))),
      ]),
    ),
    const SizedBox(height: 24),
    const _EmptyState(icon: Icons.search_rounded, title: 'No profiles to show yet',
      message: 'Profiles will appear when the discovery service is connected and verified members are available.'),
  ]);
}

class _MatchesPage extends StatelessWidget {
  const _MatchesPage();
  @override
  Widget build(BuildContext context) => const _PageScaffold(
    icon: Icons.favorite_border, title: 'Your matches',
    message: 'When you and another member like each other, your mutual match will appear here.',
  );
}

class _MessagesPage extends StatelessWidget {
  const _MessagesPage();
  @override
  Widget build(BuildContext context) => const _PageScaffold(
    icon: Icons.chat_bubble_outline, title: 'Conversations',
    message: 'Your conversations will appear here after you make a mutual match.',
  );
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Center(child: Column(children: const [
      CircleAvatar(radius: 43, backgroundColor: CovenantColors.blush, child: Icon(Icons.person_outline, size: 44, color: CovenantColors.burgundy)),
      SizedBox(height: 12),
      Text('Your profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: CovenantColors.burgundyDark)),
      SizedBox(height: 4),
      Text('Complete your profile to introduce yourself.', style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial')),
    ])),
    const SizedBox(height: 24),
    const _ProfileMenuTile(icon: Icons.edit_outlined, title: 'Edit personal details'),
    const _ProfileMenuTile(icon: Icons.church_outlined, title: 'Faith and church details'),
    const _ProfileMenuTile(icon: Icons.tune_rounded, title: 'Partner preferences'),
    const _ProfileMenuTile(icon: Icons.photo_camera_outlined, title: 'Manage photos'),
  ]);
}

class _CovenantDrawer extends StatelessWidget {
  const _CovenantDrawer();

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: CovenantColors.ivory,
    child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
        color: CovenantColors.burgundy,
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.favorite, color: CovenantColors.gold, size: 34),
          SizedBox(height: 10),
          Text('Covenant', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
          Text('Faith first. Genuine connection.', style: TextStyle(color: Colors.white70, fontFamily: 'Arial', fontSize: 12)),
        ]),
      ),
      _DrawerItem(icon: Icons.menu_book_outlined, title: 'Devotionals', onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const DevotionalsScreen())); }),
      _DrawerItem(icon: Icons.shield_outlined, title: 'Safety centre', onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyCentreScreen())); }),
      _DrawerItem(icon: Icons.call_outlined, title: 'Call history', onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const CallsScreen())); }),
      _DrawerItem(icon: Icons.workspace_premium_outlined, title: 'Subscription', onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const SubscriptionsScreen())); }),
      _DrawerItem(icon: Icons.settings_outlined, title: 'Settings', onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())); }),
      const Spacer(),
      const Divider(color: CovenantColors.border),
      const Padding(padding: EdgeInsets.all(16), child: Text('Faith • Love • Forever', style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', fontSize: 12))),
    ])),
  );
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: CovenantColors.burgundy),
    title: Text(title, style: const TextStyle(fontFamily: 'Arial')),
    onTap: onTap,
  );
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({required this.icon, required this.title});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Card(
    color: CovenantColors.surface,
    elevation: 0,
    child: ListTile(leading: Icon(icon, color: CovenantColors.burgundy), title: Text(title), trailing: const Icon(Icons.chevron_right)),
  );
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 58, color: CovenantColors.gold),
      const SizedBox(height: 18),
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
    ]),
  ));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: CovenantColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: CovenantColors.border)),
    child: Column(children: [
      Icon(icon, size: 42, color: CovenantColors.gold),
      const SizedBox(height: 12),
      Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: CovenantColors.burgundyDark, fontSize: 17)),
      const SizedBox(height: 6),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.4, fontSize: 13)),
    ]),
  );
}

void _openInfo(BuildContext context, String title, String message, {bool closeDrawer = false}) {
  if (closeDrawer) Navigator.pop(context);
  Navigator.push(context, MaterialPageRoute(builder: (_) => _InfoScreen(title: title, message: message)));
}

class _InfoScreen extends StatelessWidget {
  const _InfoScreen({required this.title, required this.message});
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(message,
      textAlign: TextAlign.center, style: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)))),
  );
}
