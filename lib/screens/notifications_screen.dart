import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';
import 'item_details_screen.dart';

/// Activity derived from actual reports; this is an in-app feed, not push messaging.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(appBar: blueAppBar('Notifications'), body: ContentWidth(child: ListView(
      padding: const EdgeInsets.all(20), children: [
        const ScreenTitle('Report activity'),
        const SmallText('Updates for the reports you have submitted.'),
        const SizedBox(height: 16),
        ReportFeed(mine: true, builder: (context, items) {
          if (items.isEmpty) return const EmptyPanel(icon: Icons.notifications_none,
              title: 'No report activity', description: 'Your report activity will appear here when you submit an item.');
          return Column(children: [
            for (final item in items) Card(
              color: p.card, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.border)),
              child: ListTile(leading: CircleAvatar(backgroundColor: p.soft, child: Icon(item.recovered ? Icons.check_circle_outline : Icons.assignment_outlined, color: p.accent)),
                title: Text(item.recovered ? 'Item recovered' : 'Report published', style: TextStyle(fontWeight: FontWeight.w600, color: p.title)),
                subtitle: Text('${item.title} • ${item.typeLabel} • ${item.date}', style: TextStyle(color: p.muted)),
                trailing: const Icon(Icons.chevron_right), onTap: () => openItem(context, item)),
            ),
          ]);
        }),
      ],
    )));
  }
}
