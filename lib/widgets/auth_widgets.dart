import 'package:flutter/material.dart';
import '../services/password_policy.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// A responsive, shared authentication surface. Forms remain scrollable on
/// small displays and with the on-screen keyboard visible.
class AuthLayout extends StatelessWidget {
  final String title, subtitle;
  final Widget child;
  final bool back;
  const AuthLayout({super.key, required this.title, required this.subtitle,
    required this.child, this.back = false});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      body: SafeArea(child: LayoutBuilder(builder: (context, limits) {
        final wide = limits.maxWidth >= 900;
        final form = SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 16, vertical: 24),
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: p.card,
                border: Border.all(color: p.border),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(12),
                  blurRadius: 24, offset: const Offset(0, 8))]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (back) TextButton.icon(onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back')),
                if (!wide) ...[
                  Row(children: [
                    const BrandMark(), const SizedBox(width: 16),
                    Expanded(child: Text('CampusFind', style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700, color: p.brand))),
                  ]),
                  const SizedBox(height: 24),
                ],
                Text(title, style: TextStyle(fontSize: 29, height: 1.2,
                  fontWeight: FontWeight.w700, color: p.title)),
                const SizedBox(height: 8),
                Text(subtitle, style: TextStyle(fontSize: 14, color: p.muted)),
                const SizedBox(height: 24),
                child,
              ]),
            ),
          )),
        );
        if (!wide) return form;
        return Row(children: [
          Expanded(flex: 4, child: Container(
            margin: const EdgeInsets.all(18),
            padding: const EdgeInsets.all(34),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [AppColors.navy, AppColors.blue])),
            child: Center(child: SingleChildScrollView(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const BrandMark(),
                const SizedBox(height: 28),
                const Text('CampusFind', style: TextStyle(color: Color(0xFFF9F2E1),
                  fontSize: 22, fontWeight: FontWeight.w600)),
                const SizedBox(height: 36),
                const Text('Lost things.\nFound together.', style: TextStyle(
                  fontFamily: 'Georgia', fontSize: 43, height: 1.1, color: Colors.white,
                  fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                const Text('Your campus lost & found community at UET Peshawar.',
                  style: TextStyle(color: Color(0xFFDDE8D9), fontSize: 15, height: 1.6)),
                const SizedBox(height: 36),
                Container(height: 3, width: 52, color: AppColors.brass),
                const SizedBox(height: 18),
                const Row(children: [
                  Icon(Icons.verified_user_outlined, color: AppColors.brass, size: 19),
                  SizedBox(width: 10),
                  Expanded(child: Text('Account access powered by Firebase',
                    style: TextStyle(color: Color(0xFFDDE8D9), fontSize: 12))),
                ]),
              ]),
            ))),
          )),
          Expanded(flex: 5, child: form),
        ]);
      })),
    );
  }
}

class PasswordField extends StatefulWidget {
  final String label, hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool enabled, newPassword;
  final ValueChanged<String>? onChanged;
  const PasswordField({super.key, required this.label, required this.hint,
    required this.controller, this.validator, this.enabled = true,
    this.newPassword = false, this.onChanged});
  @override
  State<PasswordField> createState() => _PasswordFieldState();
}
class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: widget.controller, enabled: widget.enabled,
      obscureText: _hidden, autocorrect: false, enableSuggestions: false,
      autofillHints: [widget.newPassword ? AutofillHints.newPassword : AutofillHints.password],
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      onChanged: widget.onChanged, validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label, hintText: widget.hint,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(tooltip: _hidden ? 'Show password' : 'Hide password',
          onPressed: widget.enabled ? () => setState(() => _hidden = !_hidden) : null,
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
      ),
    ),
  );
}

class PasswordRequirements extends StatelessWidget {
  final String value;
  const PasswordRequirements({super.key, required this.value});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final requirements = PasswordPolicy.requirements(value);
    final met = requirements.values.where((v) => v).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: p.soft, border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Password requirements', style: TextStyle(
            color: p.title, fontWeight: FontWeight.w600, fontSize: 13))),
          Text('$met/5 met', style: TextStyle(color: p.muted, fontSize: 12)),
        ]),
        const SizedBox(height: 10),
        Row(children: List.generate(5, (i) => Expanded(child: Container(
          margin: EdgeInsets.only(right: i == 4 ? 0 : 4), height: 5,
          decoration: BoxDecoration(color: i < met ? p.found : p.line,
            borderRadius: BorderRadius.circular(3)))))),
        const SizedBox(height: 10),
        for (final r in requirements.entries)
          Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [
            Icon(r.value ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              size: 16, color: r.value ? p.found : p.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(r.key, style: TextStyle(fontSize: 12,
              color: r.value ? p.found : p.body))),
          ])),
      ]),
    );
  }
}

class AuthFeedback extends StatelessWidget {
  final String message;
  final bool success;
  const AuthFeedback({super.key, required this.message, this.success = false});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: success ? p.foundBg : p.dangerBg,
        borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(success ? Icons.check_circle_outline : Icons.error_outline,
          size: 21, color: success ? p.found : p.danger),
        const SizedBox(width: 9),
        Expanded(child: Text(message, style: TextStyle(fontSize: 13,
          color: success ? p.found : p.danger))),
      ]));
  }
}
