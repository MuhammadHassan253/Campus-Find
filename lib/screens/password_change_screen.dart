import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/password_policy.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/common.dart';
import 'password_reset_screen.dart';

class PasswordChangeScreen extends StatefulWidget {
  const PasswordChangeScreen({super.key});
  @override
  State<PasswordChangeScreen> createState() => _PasswordChangeScreenState();
}
class _PasswordChangeScreenState extends State<PasswordChangeScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController(), _next = TextEditingController(), _confirm = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _current.dispose(); _next.dispose(); _confirm.dispose();
    super.dispose();
  }
  Future<void> _change() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() { _busy = true; _error = null; });
    try {
      await AuthService.instance.changePassword(_current.text, _next.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated successfully.')));
      // Return to the profile after the saving state is removed.
      setState(() => _busy = false);
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = AuthService.messageFor(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to update your password. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(canPop: !_busy, child: AuthLayout(
    title: 'Change password', subtitle: 'Confirm your current password before setting a new one.',
    back: !_busy,
    child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PasswordField(label: 'Current password', hint: 'Your existing password', controller: _current,
        enabled: !_busy, validator: (v) => v == null || v.isEmpty ? 'Enter your current password' : null),
      PasswordField(label: 'New password', hint: 'Create a strong password', controller: _next,
        newPassword: true, enabled: !_busy, onChanged: (_) => setState(() {}),
        validator: (v) => PasswordPolicy.validate(v) ?? (v == _current.text ? 'Choose a different password' : null)),
      PasswordRequirements(value: _next.text),
      PasswordField(label: 'Confirm new password', hint: 'Repeat the new password', controller: _confirm,
        newPassword: true, enabled: !_busy, validator: (v) => v == null || v.isEmpty ? 'Confirm your password' :
          v != _next.text ? 'Passwords do not match' : null),
      if (_error != null) AuthFeedback(message: _error!),
      if (_busy) const LinearProgressIndicator(),
      AppButton(label: _busy ? 'Updating…' : 'Update password',
        icon: Icons.lock_reset, onPressed: _busy ? null : _change),
      TextButton(onPressed: _busy ? null : () => Navigator.push(context, MaterialPageRoute<void>(
        builder: (_) => PasswordResetScreen(initialEmail: AuthService.instance.currentUser?.email ?? ''))),
        child: const Text('Forgot your current password?')),
    ])),
  ));
}
