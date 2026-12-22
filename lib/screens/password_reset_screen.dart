import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/password_policy.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/common.dart';

class PasswordResetScreen extends StatefulWidget {
  final String initialEmail;
  const PasswordResetScreen({super.key, this.initialEmail = ''});
  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}
class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _email;
  bool _busy = false, _sent = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail.trim());
  }
  @override
  void dispose() { _email.dispose(); super.dispose(); }

  Future<void> _send() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() { _busy = true; _error = null; _sent = false; });
    try {
      await AuthService.instance.resetPassword(_email.text);
      if (mounted) setState(() => _sent = true);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() {
        // Keep the response identical for registered and unregistered emails.
        if (e.code == 'user-not-found') { _sent = true; }
        else { _error = AuthService.messageFor(e); }
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not send the reset request. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'Reset your password',
    subtitle: 'Enter your account email to request a secure reset link.',
    back: true,
    child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextFormField(controller: _email, enabled: !_busy,
        keyboardType: TextInputType.emailAddress, validator: PasswordPolicy.email,
        onChanged: (_) { if (_sent || _error != null) setState(() { _sent = false; _error = null; }); },
        decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline))),
      const SizedBox(height: 16),
      if (_sent) const AuthFeedback(success: true, message:
        'If an account exists for this email, a reset link will be sent. Check your inbox and spam folder. Open the link to create a new password, then sign in again.'),
      if (_error != null) AuthFeedback(message: _error!),
      if (_busy) const LinearProgressIndicator(),
      AppButton(label: _busy ? 'Sending…' : _sent ? 'Send another reset link' : 'Send reset link',
        icon: Icons.mail_outline, onPressed: _busy ? null : _send),
      const SizedBox(height: 10),
      TextButton(onPressed: () => Navigator.maybePop(context), child: const Text('Back to previous screen')),
    ])),
  );
}
