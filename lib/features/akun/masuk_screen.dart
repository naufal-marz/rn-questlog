import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/page_transitions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_header.dart';
import 'account_rules.dart';
import 'auth_repository.dart';
import 'widgets/account_field.dart';
import 'widgets/account_page.dart';
import 'widgets/home_logo.dart';

/// Layar 01 Masuk.
class MasukScreen extends ConsumerStatefulWidget {
  const MasukScreen({super.key});

  @override
  ConsumerState<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends ConsumerState<MasukScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _emailInvalid = false;
  bool _passwordEmpty = false;
  AuthFailure? _failure;

  @override
  void initState() {
    super.initState();
    _email.addListener(_clearErrors);
    _password.addListener(_clearErrors);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _clearErrors() {
    if (!_emailInvalid && !_passwordEmpty && _failure == null) return;
    setState(() {
      _emailInvalid = false;
      _passwordEmpty = false;
      _failure = null;
    });
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _emailInvalid = !isValidEmail(_email.text);
      _passwordEmpty = _password.text.isEmpty;
      _failure = null;
    });
    if (_emailInvalid || _passwordEmpty) return;

    setState(() => _busy = true);
    var signedIn = false;
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: _email.text.trim(), password: _password.text);
      signedIn = true;
      TextInput.finishAutofillContext();
      // Pindah layar dikerjakan router begitu status masuk berubah.
    } on AuthFailureException catch (error) {
      if (mounted) setState(() => _failure = error.reason);
    } finally {
      // Kalau berhasil, tombolnya tetap memuat sampai halamannya berganti.
      if (mounted && !signedIn) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final wrong = _failure == AuthFailure.wrongCredentials;

    return AccountPage(
      panelHeight: 564,
      side: (width) => HomeLogo(width: width * 387 / 560, onWash: true),
      header: Column(
        children: [
          SizedBox(
            height: RelicHeader.heightOf(context),
            child: const RelicWash(),
          ),
          const MovingPart(child: HomeLogo()),
        ],
      ),
      children: [
        SizedBox(height: wide ? 43 : 16),
        Semantics(
          header: true,
          child: Text(
            l10n.signInTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: titleFont,
              fontSize: wide ? 25 : 21,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: c.goldTitle,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          l10n.signInSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: wide ? 15.5 : 15,
            height: 1.25,
          ),
        ),
        SizedBox(height: wide ? 24.5 : 17),
        AccountField(
          label: l10n.emailLabel,
          icon: Icons.mail_outline,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          error: _emailInvalid ? l10n.errorInvalidEmail : null,
        ),
        const SizedBox(height: 12),
        AccountField(
          label: l10n.passwordLabel,
          icon: Icons.lock_outline,
          controller: _password,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: _submit,
          error: wrong
              ? l10n.errorWrongCredentials
              : _passwordEmpty
              ? l10n.errorRequired
              : null,
        ),
        SizedBox(height: wide ? 27 : 23),
        if (_failure != null && !wrong) ...[
          FailureBox(failure: _failure!, onRetry: _busy ? null : _submit),
          const SizedBox(height: 16),
        ],
        SubmitButton(label: l10n.signIn, busy: _busy, onPressed: _submit),
        SizedBox(height: wide ? 21 : 19),
        NoteBox(text: l10n.signInOnlineInfo),
        SizedBox(height: wide ? 28 : 31),
        SwitchPageLink(
          question: l10n.noAccountYet,
          label: l10n.signUp,
          // Di web alamatnya ikut berganti, supaya Kembali di browser jalan.
          onPressed: () =>
              phoneDesign ? context.push('/daftar') : context.go('/daftar'),
        ),
      ],
    );
  }
}
