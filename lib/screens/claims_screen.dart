import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/community_service.dart';
import '../services/report_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';

class ClaimsScreen extends StatefulWidget {
  final bool initialReceived;
  const ClaimsScreen({super.key, this.initialReceived = false});
  @override
  State<ClaimsScreen> createState() => _ClaimsScreenState();
}
class _ClaimsScreenState extends State<ClaimsScreen> {
  bool _received = false;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _stream;
  final Set<String> _busy = {};
  @override
  void initState() { super.initState(); _received = widget.initialReceived; _stream = CommunityService.instance.watchClaims(received: _received); }
  Future<void> _respond(String id, bool accept) async {
    if (_busy.contains(id)) return;
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) =>
      AlertDialog(title: Text(accept ? 'Accept this claim?' : 'Reject this claim?'),
        content: Text(accept ? 'Verify ownership in person before handing over the item. Acceptance does not automatically mark the report recovered.' : 'The claimant will see that the claim was rejected.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Confirm')),
        ]));
    if (!mounted || confirmed != true) return;
    setState(() => _busy.add(id));
    try {
      await CommunityService.instance.respond(id, accept);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(accept ? 'Claim accepted.' : 'Claim rejected.')));
    }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ReportService.message(e)))); }
    finally { if (mounted) setState(() => _busy.remove(id)); }
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(appBar: blueAppBar('Item claims'), body: ContentWidth(maxWidth: 760, child: ListView(
      padding: const EdgeInsets.all(20), children: [
        const ScreenTitle('Item claims'),
        SegmentedButton<bool>(segments: const [
          ButtonSegment(value: false, label: Text('Sent'), icon: Icon(Icons.send_outlined)),
          ButtonSegment(value: true, label: Text('Received'), icon: Icon(Icons.inbox_outlined)),
        ], selected: {_received}, onSelectionChanged: (v) => setState(() {
          _received = v.first; _stream = CommunityService.instance.watchClaims(received: _received);
        })),
        const SizedBox(height: 20),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: _stream, builder: (context, snap) {
          if (snap.hasError) return EmptyPanel(icon: Icons.cloud_off, title: 'Could not load claims', description: ReportService.message(snap.error!),
            action: TextButton(onPressed: () => setState(() => _stream = CommunityService.instance.watchClaims(received: _received)), child: const Text('Retry')));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs.toList()..sort((a,b) {
            final x = a.data()['createdAt']; final y = b.data()['createdAt'];
            return (y is Timestamp ? y.millisecondsSinceEpoch : 0)
              .compareTo(x is Timestamp ? x.millisecondsSinceEpoch : 0);
          });
          if (docs.isEmpty) return EmptyPanel(icon: Icons.inbox_outlined, title: 'No claims yet',
            description: _received ? 'Claims on your found items appear here.' : 'Open a found item and submit a claim if it belongs to you.');
          return Column(children: [
            for (final doc in docs) Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: p.card, border: Border.all(color:p.border), borderRadius: BorderRadius.circular(18)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(doc.data()['reportTitle']?.toString() ?? 'Item', style: TextStyle(fontWeight: FontWeight.w700, color: p.title))),
                  Chip(label: Text(doc.data()['status']?.toString() ?? 'Pending')),
                ]),
                if (_received) SmallText('Claimant: ${doc.data()['claimantName'] ?? 'Student'}'),
                const SizedBox(height: 8),
                Text(doc.data()['proof']?.toString() ?? '', style: TextStyle(color: p.body)),
                if (_received && doc.data()['status'] == 'Pending') ...[
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    FilledButton(onPressed: _busy.contains(doc.id) ? null : () => _respond(doc.id, true), child: const Text('Accept')),
                    OutlinedButton(onPressed: _busy.contains(doc.id) ? null : () => _respond(doc.id, false), child: const Text('Reject')),
                  ]),
                ],
              ]),
            ),
          ]);
        }),
      ],
    )));
  }
}
