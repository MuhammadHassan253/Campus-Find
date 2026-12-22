import 'package:flutter/material.dart';
import '../main.dart';
import '../services/auth_service.dart';
import '../services/community_service.dart';
import '../services/input_validation.dart';
import '../widgets/verification_panel.dart';
import 'claims_screen.dart';
import 'admin_screen.dart';
import '../services/report_service.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';
import 'password_change_screen.dart';
import 'password_reset_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  late Stream<Map<String, dynamic>> _profile;
  late Stream<bool> _admin;
  bool _busy = false;
  @override
  void initState() { super.initState(); _profile = AuthService.instance.watchProfile(); _admin = CommunityService.instance.watchAdmin(); }
  Future<void> _edit(String name, String id) async {
    String editedName = name, editedId = id;
    final key = GlobalKey<FormState>();
    final values = await showDialog<List<String>>(context: context, builder: (context) => AlertDialog(
      title: const Text('Edit student profile'),
      content: SizedBox(width: 340, child: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(initialValue: name, decoration: const InputDecoration(labelText: 'Full name'), onChanged: (v) => editedName = v,
          validator: InputValidation.name),
        const SizedBox(height: 14),
        TextFormField(initialValue: id, decoration: const InputDecoration(labelText: 'Student ID'), onChanged: (v) => editedId = v,
          validator: InputValidation.studentId),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (key.currentState!.validate()) Navigator.pop(context, [editedName, editedId]); }, child: const Text('Save'))],
    ));
    if (values == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await AuthService.instance.saveProfile(values[0], values[1]);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ReportService.message(e))));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) =>
      AlertDialog(title: const Text('Sign out?'),
        content: const Text('Your saved reports will remain in CampusFind.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Sign out')),
        ]));
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      await AuthService.instance.signOut();
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logout failed. Try again.')));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final user = AuthService.instance.currentUser;
    return Scaffold(appBar: blueAppBar('Profile'), body: ContentWidth(child: ListView(
      padding: const EdgeInsets.all(20), children: [
        StreamBuilder<Map<String, dynamic>>(stream: _profile, builder: (context, snap) {
          final name = snap.data?['name']?.toString() ?? user?.displayName ?? 'Student';
          final id = snap.data?['studentId']?.toString() ?? '';
          return Column(children: [
            Container(width: double.infinity, padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: Theme.of(context).brightness == Brightness.dark ? [const Color(0xFF28312E), const Color(0xFF3A443C)] : [AppColors.navy, AppColors.blue])),
              child: Column(children: [
                CircleAvatar(radius: 33, backgroundColor: const Color(0xFFE8C78C), child: Icon(Icons.person_outline, size: 34, color: AppColors.navy)),
                const SizedBox(height: 12), Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                Text(user?.email ?? '', style: const TextStyle(color: Color(0xFFDDE8D9)), textAlign: TextAlign.center),
                if (id.isNotEmpty) Text(id, style: const TextStyle(color: Color(0xFFDDE8D9))),
              ])),
            const SizedBox(height: 16),
            if (snap.connectionState == ConnectionState.waiting) const LinearProgressIndicator(),
            if (snap.hasError) ...[
              EmptyPanel(icon: Icons.cloud_off, title: 'Profile data unavailable', description: ReportService.message(snap.error!),
                action: TextButton(onPressed: () => setState(() => _profile = AuthService.instance.watchProfile()), child: const Text('Retry'))),
              const SizedBox(height: 12),
            ],
            AppButton(label: 'Edit profile', icon: Icons.edit_outlined, kind: ButtonKind.light,
              onPressed: _busy ? null : () => _edit(name, id)),
          ]);
        }),
        const SizedBox(height: 24),
        const ScreenTitle('Account security'),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: p.card,
          borderRadius: BorderRadius.circular(18), border: Border.all(color: p.border)),
          child: const VerificationPanel()),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            ListTile(leading: Icon(Icons.lock_outline, color: p.accent),
              title: const Text('Change password'),
              subtitle: const Text('Set a stronger password for your account'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : () => Navigator.push(context, MaterialPageRoute<void>(
                builder: (_) => const PasswordChangeScreen()))),
            Divider(height: 1, color: p.border),
            ListTile(leading: Icon(Icons.mail_outline, color: p.accent),
              title: const Text('Password recovery'),
              subtitle: const Text('Request a reset link by email'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : () => Navigator.push(context, MaterialPageRoute<void>(
                builder: (_) => PasswordResetScreen(initialEmail: user?.email ?? '')))),
          ]),
        ),
        const SizedBox(height: 24),
        const ScreenTitle('Community'),
        Container(decoration: BoxDecoration(color: p.card, border: Border.all(color: p.border),
          borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            ListTile(leading: Icon(Icons.inbox_outlined, color: p.accent),
              title: const Text('Item claims'), subtitle: const Text('View sent and received claims'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClaimsScreen()))),
            StreamBuilder<bool>(stream: _admin, builder: (context, admin) {
              if (admin.data != true) return const SizedBox.shrink();
              return ListTile(leading: Icon(Icons.admin_panel_settings_outlined, color: p.accent),
                title: const Text('Moderation dashboard'), subtitle: const Text('Review flagged reports'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen())));
            }),
          ]),
        ),
        const SizedBox(height: 24),
        const ScreenTitle('Appearance'),
        ListenableBuilder(listenable: ThemeController.instance, builder: (context, _) => SegmentedButton<ThemeMode>(
          segments: const [ButtonSegment(value: ThemeMode.system, label: Text('System')), ButtonSegment(value: ThemeMode.light, label: Text('Light')), ButtonSegment(value: ThemeMode.dark, label: Text('Dark'))],
          selected: {ThemeController.instance.mode}, onSelectionChanged: (v) => ThemeController.instance.setMode(v.first))),
        const SizedBox(height: 24),
        ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.help_outline, color: p.accent), title: const Text('Help & safety'),
          trailing: const Icon(Icons.chevron_right), onTap: () => showDialog<void>(context: context, builder: (context) => AlertDialog(
            title: const Text('CampusFind help'),
            content: const Text('Report a lost or found item, search reports and request a claim on a found item. Meet in a public campus location and independently verify ownership before handing over anything. Photos and optional contact details are visible to signed-in users, including people outside the university. Keep sensitive or private details out of reports and claims.'),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
          ))),
        const SizedBox(height: 18),
        if (_busy) const LinearProgressIndicator(),
        AppButton(label: 'Logout', icon: Icons.logout, kind: ButtonKind.danger, onPressed: _busy ? null : _logout),
      ],
    )));
  }
}
