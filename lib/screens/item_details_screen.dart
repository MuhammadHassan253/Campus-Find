import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/item.dart';
import '../services/report_service.dart';
import '../services/auth_service.dart';
import '../services/community_service.dart';
import '../services/match_service.dart';
import '../widgets/verification_panel.dart';
import 'claims_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';
import 'report_item_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  final Item item;
  const ItemDetailsScreen({super.key, required this.item});
  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}
class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  late final Stream<Item?> _stream;
  bool _busy = false;
  @override
  void initState() { super.initState(); _stream = ReportService.instance.watchItem(widget.item.id); }
  Future<void> _mutate(Item item, bool deleting) async {
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(deleting ? 'Delete this report?' : 'Mark as recovered?'),
      content: Text(deleting ? 'This permanently removes the report.' : 'This moves the report into recovered items.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(deleting ? 'Delete' : 'Confirm'))],
    ));
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      if (deleting) { await ReportService.instance.delete(item); }
      else { await ReportService.instance.recover(item); }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(deleting ? 'Report deleted.' : 'Item marked as recovered.')));
      if (deleting) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ReportService.message(e))));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _community(Item item, bool claim) async {
    if (_busy) return;
    if (AuthService.instance.currentUser?.emailVerified != true) {
      final verified = await showVerification(context);
      if (!mounted || !verified) return;
    }
    String value = '';
    final key = GlobalKey<FormState>();
    final result = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(claim ? 'Claim this item' : 'Flag this report'),
      content: SizedBox(width: 440, child: SingleChildScrollView(child: Form(key: key, child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(claim ? 'Describe identifying details that prove the item belongs to you. Do not include passwords, IDs or other sensitive information.' :
            'Explain why the report is inappropriate or misleading. Only you and moderators can see your complaint.'),
          const SizedBox(height: 14),
          TextFormField(maxLines: 4, maxLength: 1000, onChanged: (v) => value = v,
            decoration: InputDecoration(labelText: claim ? 'Ownership details' : 'Reason for flag'),
            validator: (v) => (v?.trim().length ?? 0) < 10 || (v?.trim().length ?? 0) > 1000 ? 'Enter 10–1000 characters' : null),
        ],
      )))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (key.currentState!.validate()) Navigator.pop(dialogContext, value.trim()); },
          child: Text(claim ? 'Submit claim' : 'Send complaint')),
      ],
    ));
    if (!mounted || result == null) return;
    setState(() => _busy = true);
    try {
      if (claim) await CommunityService.instance.claim(item, result);
      else await CommunityService.instance.flag(item, result);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(claim
        ? 'Claim submitted. Track it in Profile → Item claims.' : 'Complaint submitted for moderation.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        '${ReportService.message(e)} A claim or complaint may already exist for this report.')));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  Widget _detail(IconData icon, String title, String value) => ListTile(
    dense: true, contentPadding: EdgeInsets.zero, leading: Icon(icon, color: context.pal.accent),
    title: Text(title, style: TextStyle(color: context.pal.label, fontSize: 12)),
    subtitle: Text(value, style: TextStyle(color: context.pal.title, fontSize: 14, fontWeight: FontWeight.w600)),
  );
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(appBar: blueAppBar('Item Details'), body: ContentWidth(child: StreamBuilder<Item?>(
      stream: _stream, builder: (context, snap) {
        if (snap.hasError) return Center(child: EmptyPanel(icon: Icons.cloud_off, title: 'Could not load item', description: ReportService.message(snap.error!)));
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final item = snap.data;
        if (item == null) return const Center(child: EmptyPanel(icon: Icons.inventory_2_outlined, title: 'Report removed', description: 'This report is no longer available.'));
        final mine = item.ownerId == ReportService.instance.user.uid;
        return ListView(padding: const EdgeInsets.all(20), children: [
          Container(height: 220, clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: [p.photoStart, p.photoEnd])),
            child: _DetailPhoto(item: item)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text(item.title, style: TextStyle(fontSize: 25, color: p.title, fontWeight: FontWeight.w700))),
            const SizedBox(width: 8), TagChip.forType(item.type),
          ]),
          const SizedBox(height: 6), SmallText(item.status),
          const Divider(height: 28),
          _detail(Icons.sell_outlined, 'Category', item.category),
          _detail(Icons.place_outlined, 'Location', item.location),
          _detail(Icons.calendar_today_outlined, 'Date ${item.typeLabel.toLowerCase()}', item.date),
          const Divider(height: 26),
          const ScreenTitle('Description'),
          Text(item.description, style: TextStyle(color: p.body, height: 1.55)),
          const Divider(height: 26),
          _detail(Icons.person_outline, 'Reported by', item.postedBy),
          _detail(Icons.contact_mail_outlined, 'Contact', item.contact.isEmpty ? 'No contact details provided' : item.contact),
          if (item.contact.isNotEmpty) AppButton(label: 'Copy contact details', icon: Icons.copy, kind: ButtonKind.light,
            onPressed: () async {
              try { await Clipboard.setData(ClipboardData(text: item.contact));
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact details copied.')));
              } catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not copy. Select the details manually.'))); }
            }),
          if (!mine) ...[
            const SizedBox(height: 16),
            if (_busy) const LinearProgressIndicator(),
            if (item.type == ItemType.found && !item.recovered) ...[
              AppButton(label: 'Claim this item', icon: Icons.volunteer_activism_outlined, onPressed: _busy ? null : () => _community(item, true)),
              const SizedBox(height: 10),
            ],
            TextButton.icon(onPressed: _busy ? null : () => _community(item, false),
              icon: const Icon(Icons.flag_outlined), label: const Text('Report inappropriate post')),
          ],
          if (mine) ...[
            const SizedBox(height: 20),
            if (_busy) const LinearProgressIndicator(),
            if (!item.recovered) ...[
              AppButton(label: 'Mark as recovered', icon: Icons.check_circle_outline, onPressed: _busy ? null : () => _mutate(item, false)),
              const SizedBox(height: 10),
            ],
            if (item.type == ItemType.found) ...[
              AppButton(label: 'Review item claims', icon: Icons.inbox_outlined, kind: ButtonKind.light,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimsScreen(initialReceived: true)))),
              const SizedBox(height: 10),
            ],
            AppButton(label: 'Edit report', icon: Icons.edit_outlined, kind: ButtonKind.light,
              onPressed: _busy ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportItemScreen(isLost: item.type == ItemType.lost, existing: item)))),
            const SizedBox(height: 10),
            AppButton(label: 'Delete report', icon: Icons.delete_outline, kind: ButtonKind.danger, onPressed: _busy ? null : () => _mutate(item, true)),
          ],
          if (!item.recovered) ...[
            const SizedBox(height: 26),
            const ScreenTitle('Possible matches'),
            const SmallText('Suggestions based on category, location and shared item details. Confirm ownership yourself.'),
            const SizedBox(height: 10),
            ReportFeed(builder: (context, items) {
              final matches = MatchService.suggest(item, items);
              if (matches.isEmpty) return const SmallText('No matching opposite-type reports yet.');
              return Column(children: [
                for (final match in matches) ...[
                  ItemCard(item: match.item, onTap: () => openItem(context, match.item)),
                  Align(alignment: Alignment.centerLeft, child: SmallText(match.reasons.join(' • '))),
                  const SizedBox(height: 12),
                ],
              ]);
            }),
          ],
        ]);
      },
    )));
  }
}
void openItem(BuildContext context, Item item) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: item)));
}


/// Requests the full image only on the detail screen, not in the report feeds.
class _DetailPhoto extends StatefulWidget {
  final Item item;
  const _DetailPhoto({required this.item});

  @override
  State<_DetailPhoto> createState() => _DetailPhotoState();
}

class _DetailPhotoState extends State<_DetailPhoto> {
  Future<Uint8List?>? _photo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _DetailPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.id != oldWidget.item.id ||
        widget.item.hasFullPhoto != oldWidget.item.hasFullPhoto) {
      _load();
    }
  }

  void _load() {
    _photo = widget.item.hasFullPhoto
        ? ReportService.instance.fetchPhoto(widget.item.id)
        : null;
  }

  void _openPhoto(Widget photo) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => Scaffold(
      backgroundColor: const Color(0xFF111315),
      appBar: AppBar(backgroundColor: const Color(0xFF111315), foregroundColor: Colors.white,
        title: const Text('Item photo')),
      body: LayoutBuilder(builder: (context, size) => InteractiveViewer(
        minScale: 1, maxScale: 5,
        child: SizedBox(width: size.maxWidth, height: size.maxHeight, child: photo),
      )),
    )));
  }
  Widget _zoomable(Widget photo) => Stack(fit: StackFit.expand, children: [
    photo,
    Positioned(right: 10, bottom: 10, child: Material(
      color: Colors.black54, borderRadius: BorderRadius.circular(12),
      child: IconButton(color: Colors.white, tooltip: 'View full-screen photo',
        icon: const Icon(Icons.zoom_in), onPressed: () => _openPhoto(photo)),
    )),
  ]);
  @override
  Widget build(BuildContext context) {
    final preview = ItemPhoto(item: widget.item, fit: BoxFit.contain, iconSize: 88);
    if (_photo == null) return widget.item.photoUrl.isNotEmpty || widget.item.photoBytes != null || widget.item.thumbnailBytes != null ? _zoomable(preview) : preview;
    return FutureBuilder<Uint8List?>(
      future: _photo,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes != null && bytes.isNotEmpty) {
          return _zoomable(Image.memory(bytes, fit: BoxFit.contain,
              errorBuilder: (_, _, _) => preview));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Stack(fit: StackFit.expand, children: [
            preview,
            const Positioned(bottom: 0, left: 0, right: 0, child: LinearProgressIndicator()),
          ]);
        }
        if (snapshot.hasError || bytes == null) {
          return Stack(fit: StackFit.expand, children: [
            preview,
            Align(alignment: Alignment.bottomRight, child: IconButton(
              tooltip: 'Retry loading full photo',
              onPressed: () => setState(_load),
              icon: const Icon(Icons.refresh),
            )),
          ]);
        }
        return preview;
      },
    );
  }
}
