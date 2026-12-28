import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/phone_design.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import 'account_rules.dart';
import 'auth_repository.dart';
import 'widgets/account_field.dart';
import 'widgets/account_page.dart';
import 'widgets/home_logo.dart';

enum _Field { name, email, password, confirm }

/// Layar 02 Daftar.
class DaftarScreen extends ConsumerStatefulWidget {
  const DaftarScreen({super.key});

  @override
  ConsumerState<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends ConsumerState<DaftarScreen> {
  final _controllers = {
    for (final f in _Field.values) f: TextEditingController(),
  };

  /// Kolom yang sudah ditinggalkan. Popup hanya muncul di kolom ini, supaya
  /// tidak mengganggu saat pengguna masih mengetik.
  final _checked = <_Field>{};
  bool _busy = false;
  AuthFailure? _failure;

  String _text(_Field field) => _controllers[field]!.text;

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers.values) {
      controller.addListener(() => setState(() => _failure = null));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _isValid(_Field field) => switch (field) {
    _Field.name => _text(field).trim().isNotEmpty,
    _Field.email => isValidEmail(_text(field)),
    _Field.password => isValidPassword(_text(field)),
    _Field.confirm => _text(field) == _text(_Field.password),
  };

  /// Kolom kosong yang hanya dilewati tidak perlu ditegur.
  void _leave(_Field field) {
    if (!mounted || _text(field).isEmpty) return;
    setState(() => _checked.add(field));
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _checked.addAll(_Field.values);
      _failure = null;
    });
    if (!_Field.values.every(_isValid)) return;

    setState(() => _busy = true);
    var signedIn = false;
    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(
            characterName: _text(_Field.name).trim(),
            email: _text(_Field.email).trim(),
            password: _text(_Field.password),
          );
      signedIn = true;
      TextInput.finishAutofillContext();
    } on AuthFailureException catch (error) {
      if (mounted) setState(() => _failure = error.reason);
    } finally {
      // Kalau berhasil, tombolnya tetap memuat sampai halamannya berganti.
      if (mounted && !signedIn) setState(() => _busy = false);
    }
  }

  void _toSignIn() => context.canPop() ? context.pop() : context.go('/masuk');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final name = _text(_Field.name).trim();

    String? errorOf(_Field field, String message) =>
        _checked.contains(field) && !_isValid(field) ? message : null;

    const fieldFailures = {
      AuthFailure.emailTaken,
      AuthFailure.invalidEmail,
      AuthFailure.weakPassword,
    };

    return AccountPage(
      children: [
        if (!phoneDesign) const HomeLogo(),
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back),
            onPressed: _toSignIn,
          ),
        ),
        Text(
          l10n.signUpTitle,
          style: TextStyle(
            fontFamily: titleFont,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: c.goldTitle,
          ),
        ),
        const SizedBox(height: 16),
        _CharacterCard(name: name.isEmpty ? l10n.characterPlaceholder : name),
        const SizedBox(height: 20),
        AccountField(
          label: l10n.characterNameLabel,
          icon: Icons.person_outline,
          controller: _controllers[_Field.name]!,
          autofillHints: const [AutofillHints.nickname],
          onLeave: () => _leave(_Field.name),
          error: errorOf(_Field.name, l10n.errorRequired),
        ),
        AccountField(
          label: l10n.emailLabel,
          icon: Icons.mail_outline,
          controller: _controllers[_Field.email]!,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onLeave: () => _leave(_Field.email),
          error: switch (_failure) {
            AuthFailure.emailTaken => l10n.errorEmailTaken,
            AuthFailure.invalidEmail => l10n.errorInvalidEmail,
            _ => errorOf(_Field.email, l10n.errorInvalidEmail),
          },
        ),
        AccountField(
          label: l10n.passwordLabel,
          icon: Icons.lock_outline,
          controller: _controllers[_Field.password]!,
          hint: l10n.passwordHint,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          onLeave: () => _leave(_Field.password),
          error: _failure == AuthFailure.weakPassword
              ? l10n.errorPasswordRule
              : errorOf(_Field.password, l10n.errorPasswordRule),
        ),
        AccountField(
          label: l10n.confirmPasswordLabel,
          icon: Icons.lock_outline,
          controller: _controllers[_Field.confirm]!,
          hint: l10n.confirmPasswordHint,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onLeave: () => _leave(_Field.confirm),
          onSubmitted: _submit,
          error: errorOf(_Field.confirm, l10n.errorPasswordMismatch),
        ),
        InfoBox(text: l10n.passwordWarning),
        const SizedBox(height: 16),
        if (_failure != null && !fieldFailures.contains(_failure)) ...[
          FailureBox(failure: _failure!, onRetry: _busy ? null : _submit),
          const SizedBox(height: 16),
        ],
        SubmitButton(label: l10n.signUp, busy: _busy, onPressed: _submit),
        const SizedBox(height: 16),
        SwitchPageLink(
          question: l10n.haveAccount,
          label: l10n.signIn,
          onPressed: _toSignIn,
        ),
      ],
    );
  }
}

/// Pratinjau karakter. Namanya ikut berubah saat pengguna mengetik.
class _CharacterCard extends StatelessWidget {
  const _CharacterCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.goldPale),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: c.glow,
            child: Icon(Icons.person_outline, color: c.accent, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Level 1 · Novice',
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
