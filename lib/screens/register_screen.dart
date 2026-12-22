import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../services/auth_service.dart';
import '../services/password_policy.dart';
import '../services/input_validation.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _studentId = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;
  @override
  void dispose() {
    for (final controller in [_name, _email, _studentId, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final name = _name.text, email = _email.text, studentId = _studentId.text;
    final password = _password.text;
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.instance.register(name: name, email: email, password: password);
      String message = 'Account created. Check your email to verify your account.';
      try {
        await AuthService.instance.saveProfile(name, studentId);
      } catch (_) {
        message = 'Account created. Complete your student profile from Profile when Firestore is available.';
      }
      try {
        await AuthService.instance.sendVerification();
      } catch (_) {
        message += ' If the verification email did not arrive, use Profile to resend it.';
      }
      if (!mounted) return;
      TextInput.finishAutofillContext();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = AuthService.messageFor(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_loading,
    child: AuthLayout(title: 'Create your account',
      subtitle: 'Join your campus community.', back: !_loading,
      child: AutofillGroup(onDisposeAction: AutofillContextAction.cancel,
        child: Form(key: _formKey, child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(controller: _name, enabled: !_loading,
              autofillHints: const [AutofillHints.name], textInputAction: TextInputAction.next,
              validator: InputValidation.name,
              decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 14),
            TextFormField(controller: _email, enabled: !_loading,
              autofillHints: const [AutofillHints.email], keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next, validator: PasswordPolicy.email,
              decoration: const InputDecoration(labelText: 'University email', prefixIcon: Icon(Icons.mail_outline))),
            const SizedBox(height: 14),
            TextFormField(controller: _studentId, enabled: !_loading,
              textInputAction: TextInputAction.next, validator: InputValidation.studentId,
              decoration: const InputDecoration(labelText: 'Student ID', prefixIcon: Icon(Icons.badge_outlined))),
            const SizedBox(height: 14),
            PasswordField(label: 'Password', hint: 'Create a strong password', controller: _password,
              enabled: !_loading, newPassword: true, validator: PasswordPolicy.validate,
              onChanged: (_) => setState(() {})),
            PasswordRequirements(value: _password.text),
            PasswordField(label: 'Confirm password', hint: 'Enter your password again', controller: _confirm,
              enabled: !_loading, newPassword: true,
              validator: (v) => v == null || v.isEmpty ? 'Confirm your password' :
                v != _password.text ? 'Passwords do not match' : null),
            if (_error != null) AuthFeedback(message: _error!),
            if (_loading) const LinearProgressIndicator(),
            const SizedBox(height: 8),
            AppButton(label: _loading ? 'Creating account…' : 'Register',
              icon: Icons.person_add_alt_1_outlined, onPressed: _loading ? null : _register),
            const SizedBox(height: 12),
            TextButton(onPressed: _loading ? null : () => Navigator.maybePop(context),
              child: const Text('Already have an account? Login')),
          ],
        )),
      ),
    ),
  );
}
