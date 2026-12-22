import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// No automatic membership claim: verification only proves email access.
Future<bool> showVerification(BuildContext context) async =>
    await showDialog<bool>(context: context, builder: (_) => const AlertDialog(
      title: Text('Verify your email'),
      content: SizedBox(width: 400, child: VerificationPanel(inDialog: true)),
    )) ?? false;

class VerificationPanel extends StatefulWidget {
  final bool inDialog;
  const VerificationPanel({super.key, this.inDialog = false});
  @override
  State<VerificationPanel> createState() => _VerificationPanelState();
}
class _VerificationPanelState extends State<VerificationPanel> {
  bool _busy = false;
  DateTime? _lastSent;
  String? _message;
  bool _error = false;

  Future<void> _run(bool send) async {
    if (_busy) return;
    if (send && _lastSent != null && DateTime.now().difference(_lastSent!).inSeconds < 60) {
      setState(() { _error = true; _message = 'Wait one minute before requesting another link.'; });
      return;
    }
    setState(() { _busy = true; _error = false; _message = null; });
    try {
      if (send) {
        await AuthService.instance.sendVerification();
        _lastSent = DateTime.now();
        if (mounted) setState(() => _message = 'Check your inbox and spam folder for the verification link.');
      } else {
        final verified = await AuthService.instance.refreshVerification();
        if (!mounted) return;
        setState(() { _error = !verified; _message = verified ? 'Email verified.' : 'Not verified yet. Open the link in your email, then check again.'; });
        if (verified && widget.inDialog) Navigator.pop(context, true);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() { _error = true; _message = AuthService.messageFor(e); });
    } catch (_) {
      if (mounted) setState(() { _error = true; _message = 'Unable to check verification. Try again.'; });
    } finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return StreamBuilder<User?>(stream: FirebaseAuth.instance.userChanges(), builder: (context, snapshot) {
      final user = AuthService.instance.currentUser;
      final verified = user?.emailVerified == true;
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(verified ? Icons.verified_user_outlined : Icons.mark_email_unread_outlined,
            color: verified ? p.found : p.accent),
          const SizedBox(width: 10),
          Expanded(child: Text(verified ? 'Email verified' : 'Email not verified',
            style: TextStyle(color: p.title, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 8),
        Text(verified ? 'You can publish reports and submit claims.' :
          'Confirm access to ${user?.email ?? 'your email'} before publishing new reports or submitting claims.',
          style: TextStyle(color: p.body, fontSize: 13)),
        if (_message != null) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text(_message!, style: TextStyle(color: _error ? p.danger : p.found, fontSize: 12))),
        if (_busy) const LinearProgressIndicator(),
        if (!verified) Wrap(spacing: 8, children: [
          TextButton(onPressed: _busy ? null : () => _run(true), child: const Text('Send verification email')),
          FilledButton(onPressed: _busy ? null : () => _run(false), child: const Text('Check verification')),
        ]),
        if (widget.inDialog) TextButton(onPressed: () => Navigator.pop(context, verified),
          child: Text(verified ? 'Continue' : 'Close')),
      ]);
    });
  }
}
