import 'package:flutter/material.dart';
import '../main.dart';
import '../models/item.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';
import '../widgets/verification_panel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'item_details_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onViewAll;
  const HomeScreen({super.key, required this.onViewAll});
  Widget _stat(BuildContext context, IconData icon, int count, String label) {
    final p = context.pal;
    return Expanded(child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(15)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 21, color: p.accent)), const SizedBox(height: 12),
        Text('$count', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: p.title)),
        SmallText(label),
      ]),
    ));
  }
  Widget _action(BuildContext context, {required String title, required String description,
    required IconData icon, required String path, bool lost = false}) {
    final p = context.pal;
    return Material(color: p.card, borderRadius: BorderRadius.circular(16),
      child: InkWell(borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, path),
        child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16), border: Border.all(color: p.border)),
          child: Row(children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(
              color: lost ? p.lostBg : p.foundBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: lost ? p.lost : p.found)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: p.title, fontSize: 14)),
              SmallText(description),
            ])),
            Icon(Icons.arrow_forward_ios_rounded, size: 15, color: p.muted),
          ]))));
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = AuthService.instance.currentUser?.displayName?.trim() ?? '';
    final first = name.isEmpty ? 'Student' : name.split(' ').first;
    return Scaffold(
      appBar: blueAppBar('CampusFind', actions: [
        IconButton(tooltip: 'Change appearance', icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          onPressed: () => ThemeController.instance.toggle(Theme.of(context).brightness)),
        IconButton(tooltip: 'Notifications', icon: const Icon(Icons.notifications_none),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications)),
      ]),
      body: ContentWidth(maxWidth: 1100, child: ListView(
        padding: const EdgeInsets.all(20), children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: Theme.of(context).brightness == Brightness.dark ? [const Color(0xFF28312E), const Color(0xFF3A443C)] : [AppColors.navy, AppColors.blue], begin: Alignment.topLeft, end: Alignment.bottomRight)),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('UET PESHAWAR', style: TextStyle(color: Color(0xFFDDE8D9), fontSize: 11, letterSpacing: 1.6, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Text('Welcome, $first', style: const TextStyle(color: Colors.white, fontSize: 30, height: 1.2, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text('Lost something? Found something?\nReconnect with your campus.', style: TextStyle(color: Color(0xFFDDE8D9), fontSize: 13)),
              ])),
              const SizedBox(width: 8),
              Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.brass.withAlpha(130))), child: const Icon(Icons.location_searching_rounded, color: AppColors.brass, size: 42)),
            ]),
          ),
          StreamBuilder<User?>(stream: FirebaseAuth.instance.userChanges(), builder: (context, snapshot) {
            if (AuthService.instance.currentUser?.emailVerified == true) return const SizedBox.shrink();
            return Padding(padding: const EdgeInsets.only(top: 14), child: Container(
              decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(16)),
              child: ListTile(leading: Icon(Icons.mark_email_unread_outlined, color: p.accent),
                title: const Text('Verify your email to publish reports'),
                trailing: Icon(Icons.chevron_right, color: p.muted), onTap: () => showVerification(context))));
          }),
          const SizedBox(height: 18),
          AppField(hint: 'Search items by name, location or category', icon: Icons.search, readOnly: true, onTap: onViewAll),
          LayoutBuilder(builder: (context, constraints) {
            final lost = _action(context, title: 'Report lost item', description: 'Get help finding an item',
              icon: Icons.search_rounded, path: AppRoutes.reportLost, lost: true);
            final found = _action(context, title: 'Report found item', description: 'Help return an item',
              icon: Icons.volunteer_activism_outlined, path: AppRoutes.reportFound);
            if (constraints.maxWidth < 490) return Column(children: [lost, const SizedBox(height: 10), found]);
            return Row(children: [Expanded(child: lost), const SizedBox(width: 12), Expanded(child: found)]);
          }),
          const SizedBox(height: 24),
          ReportFeed(builder: (context, items) {
            final active = items.where((i) => !i.recovered).toList();
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ScreenTitle('Campus activity'),
              Row(children: [
                _stat(context, Icons.search, active.where((i) => i.type == ItemType.lost).length, 'Lost'),
                const SizedBox(width: 8),
                _stat(context, Icons.inventory_2_outlined, active.where((i) => i.type == ItemType.found).length, 'Found'),
                const SizedBox(width: 8),
                _stat(context, Icons.check_circle_outline, items.where((i) => i.recovered).length, 'Recovered'),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: Text('Recent reports', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.title))),
                TextButton(onPressed: onViewAll, child: const Text('View all')),
              ]),
              if (active.isEmpty) const EmptyPanel(icon: Icons.inventory_2_outlined, title: 'No active reports yet',
                  description: 'Create a lost or found report to get started.')
              else ItemGrid(items: active.take(6).toList(), onItemTap: (i) => openItem(context, i)),
            ]);
          }),
        ],
      )),
    );
  }
}
