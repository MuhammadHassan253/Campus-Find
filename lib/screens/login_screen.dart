import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../services/auth_service.dart';
import '../services/password_policy.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/common.dart';
import 'password_reset_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.instance.signIn(_email.text, _password.text);
      if (!mounted) return;
      TextInput.finishAutofillContext();
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = AuthService.messageFor(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'Sign-in failed. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'Welcome back',
    subtitle: 'Sign in to your CampusFind account.',
    child: AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Form(key: _formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextFormField(controller: _email, enabled: !_loading,
            keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline)),
            validator: PasswordPolicy.email),
          const SizedBox(height: 14),
          PasswordField(label: 'Password', hint: 'Your account password',
            controller: _password, enabled: !_loading,
            validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null),
          Align(alignment: Alignment.centerRight, child: TextButton(
            onPressed: _loading ? null : () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => PasswordResetScreen(initialEmail: _email.text))),
            child: const Text('Forgot password?'))),
          if (_error != null) AuthFeedback(message: _error!),
          if (_loading) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          AppButton(label: _loading ? 'Signing in…' : 'Login',
            icon: Icons.arrow_forward_rounded, onPressed: _loading ? null : _login),
          const SizedBox(height: 16),
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('New to CampusFind?'),
              TextButton(onPressed: _loading ? null : () => Navigator.pushNamed(context, AppRoutes.register),
                child: const Text('Create account')),
            ]),
        ],
      )),
    ),
  );
}
