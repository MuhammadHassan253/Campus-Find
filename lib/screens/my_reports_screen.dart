import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';
import 'item_details_screen.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: blueAppBar('My Reports'),
    body: ContentWidth(maxWidth: 1100, child: ListView(
      padding: const EdgeInsets.all(20), children: [
        const ScreenTitle('Your reports'),
        const SmallText('Open a report to edit it, mark it recovered or delete it.'),
        const SizedBox(height: 16),
        ReportFeed(mine: true, builder: (context, items) => items.isEmpty
          ? EmptyPanel(icon: Icons.assignment_outlined, title: 'You have no reports', description: 'Your lost and found reports will appear here.',
            action: TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.reportLost), child: const Text('Create a report')))
          : ItemGrid(items: items, onItemTap: (i) => openItem(context, i))),
      ],
    )),
  );
}
