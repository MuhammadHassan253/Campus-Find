import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/community_service.dart';
import '../services/auth_service.dart';
import '../widgets/verification_panel.dart';
import 'item_details_screen.dart';
import '../services/report_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}
class _AdminScreenState extends State<AdminScreen> {
  late final Stream<bool> _access;
  late final Stream<QuerySnapshot<Map<String,dynamic>>> _flags;
  final Set<String> _busy = {};
  @override
  void initState() {
    super.initState();
    _access = CommunityService.instance.watchAdmin();
    _flags = CommunityService.instance.watchFlags();
  }
  Future<void> _act(String id, String reportId, bool remove) async {
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(remove ? 'Remove reported item?' : 'Dismiss complaint?'),
      content: Text(remove ? 'The report and its Firestore photo will be deleted. Existing claim history remains private.' : 'The item will remain visible and this complaint will be closed.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context,false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context,true), child: const Text('Confirm')),
      ]));
    if (!mounted || confirmed != true || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    try {
      if (remove) await CommunityService.instance.removeFlaggedReport(id,reportId);
      else await CommunityService.instance.dismissFlag(id);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(remove ? 'Report removed.' : 'Complaint dismissed.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ReportService.message(e))));
    } finally { if (mounted) setState(() => _busy.remove(id)); }
  }
  Future<void> _open(String reportId) async {
    try {
      final item = await ReportService.instance.watchItem(reportId).first.timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (item != null) openItem(context,item);
      else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This report is no longer available.')));
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ReportService.message(e)))); }
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (AuthService.instance.currentUser?.emailVerified != true) {
      return Scaffold(appBar: blueAppBar('Moderation'), body: ContentWidth(child: Padding(
        padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SmallText('Moderation requires a verified email.'),
          const VerificationPanel(),
          TextButton(onPressed: () => setState(() {}), child: const Text('Check moderator access')),
        ]))));
    }
    return Scaffold(appBar: blueAppBar('Moderation'), body: ContentWidth(maxWidth: 860, child:
      StreamBuilder<bool>(stream: _access, builder: (context, access) {
        if (access.hasError) return const Center(child: Text('Unable to verify administrator access.'));
        if (!access.hasData) return const Center(child: CircularProgressIndicator());
        if (access.data != true) return const Center(child: Text('Administrator access required.'));
        return ListView(padding: const EdgeInsets.all(20), children: [
          const ScreenTitle('Report moderation'),
          const SmallText('Review flags, open the corresponding report, dismiss a complaint or remove a violating item.'),
          const SizedBox(height: 18),
          StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: _flags, builder: (context, snap) {
            if (snap.hasError) return EmptyPanel(icon: Icons.cloud_off, title: 'Moderation unavailable', description: ReportService.message(snap.error!));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snap.data!.docs;
            if (docs.isEmpty) return const EmptyPanel(icon: Icons.verified_user_outlined, title: 'No pending complaints', description: 'New flags will appear here.');
            return Column(children: [
              for (final doc in docs) Container(
                margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border), borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(doc.data()['reportTitle']?.toString() ?? 'Report', style: TextStyle(color: p.title, fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(doc.data()['reason']?.toString() ?? '', style: TextStyle(color: p.body)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 8, children: [
                    TextButton(onPressed: () => _open(doc.data()['reportId'] as String), child: const Text('Open report')),
                    OutlinedButton(onPressed: _busy.contains(doc.id) ? null : () => _act(doc.id, doc.data()['reportId'] as String, false), child: const Text('Dismiss')),
                    FilledButton(onPressed: _busy.contains(doc.id) ? null : () => _act(doc.id, doc.data()['reportId'] as String, true), child: const Text('Remove report')),
                  ]),
                ]),
              ),
            ]);
          }),
        ]);
      }),
    ));
  }
}
