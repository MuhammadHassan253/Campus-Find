import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/report_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class ReportFeed extends StatefulWidget {
  final bool mine;
  final Widget Function(BuildContext, List<Item>) builder;
  const ReportFeed({super.key, this.mine = false, required this.builder});
  @override
  State<ReportFeed> createState() => _ReportFeedState();
}
class _ReportFeedState extends State<ReportFeed> {
  late Stream<List<Item>> _stream;
  @override
  void initState() { super.initState(); _connect(); }
  void _connect() {
    _stream = widget.mine ? ReportService.instance.watchMine() : ReportService.instance.watchRecent();
  }
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Item>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return EmptyPanel(
          icon: Icons.cloud_off_outlined, title: 'Unable to load reports',
          description: ReportService.message(snap.error!),
          action: TextButton.icon(onPressed: () => setState(_connect),
            icon: const Icon(Icons.refresh), label: const Text('Try again')),
        );
        if (!snap.hasData) return const Padding(
          padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
        return widget.builder(context, snap.data!);
      },
    );
  }
}

class EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String title, description;
  final Widget? action;
  const EmptyPanel({super.key, required this.icon, required this.title, required this.description, this.action});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(18)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(radius: 27, backgroundColor: p.soft, child: Icon(icon, color: p.accent, size: 26)),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: TextStyle(color: p.title, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        SmallText(description, align: TextAlign.center),
        if (action != null) ...[const SizedBox(height: 10), action!],
      ]),
    );
  }
}
