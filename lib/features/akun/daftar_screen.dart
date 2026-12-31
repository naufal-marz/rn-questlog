import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../karakter/level_emblem.dart';
import 'account_rules.dart';
import '../awal/first_open.dart';
import 'auth_repository.dart';
import 'widgets/account_field.dart';
import 'widgets/account_page.dart';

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
    // Dicatat sebelum mendaftar, karena routernya berpindah begitu akunnya
    // masuk.
    final welcome = ref.read(welcomePendingProvider.notifier)..set(true);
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
      if (!signedIn) welcome.set(false);
      // Kalau berhasil, tombolnya tetap memuat sampai halamannya berganti.
      if (mounted && !signedIn) setState(() => _busy = false);
    }
  }

  void _toSignIn() => context.canPop() ? context.pop() : context.go('/masuk');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final typed = _text(_Field.name).trim();
    final name = typed.isEmpty ? l10n.characterPlaceholder : typed;

    String? errorOf(_Field field, String message) =>
        _checked.contains(field) && !_isValid(field) ? message : null;

    const fieldFailures = {
      AuthFailure.emailTaken,
      AuthFailure.invalidEmail,
      AuthFailure.weakPassword,
    };

    final gap = SizedBox(height: wide ? 10 : 12);

    return AccountPage(
      panelHeight: 672,
      side: (width) => _SideCharacter(name: name, width: width),
      header: RelicHeader(
        title: l10n.signUpTitle,
        titleSize: 22,
        leading: RelicRoundButton(
          icon: Icons.chevron_left,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: _toSignIn,
        ),
      ),
      card: _CharacterCard(name: name),
      children: [
        if (wide) ...[
          const SizedBox(height: 35.5),
          Semantics(
            header: true,
            child: Text(
              l10n.signUpTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: titleFont,
                fontSize: 25,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: c.goldTitle,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            l10n.signUpSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 15.5,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 18.5),
        ] else
          const SizedBox(height: 14),
        AccountField(
          label: l10n.characterNameLabel,
          icon: Icons.person_outline,
          controller: _controllers[_Field.name]!,
          autofillHints: const [AutofillHints.nickname],
          onLeave: () => _leave(_Field.name),
          error: errorOf(_Field.name, l10n.errorRequired),
        ),
        gap,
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
        gap,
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
        gap,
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
        SizedBox(height: wide ? 20 : 24),
        NoteBox(kind: NoteKind.warning, text: l10n.passwordWarning),
        SizedBox(height: wide ? 17.5 : 22.5),
        if (_failure != null && !fieldFailures.contains(_failure)) ...[
          FailureBox(failure: _failure!, onRetry: _busy ? null : _submit),
          const SizedBox(height: 16),
        ],
        SubmitButton(label: l10n.signUp, busy: _busy, onPressed: _submit),
        SizedBox(height: wide ? 14 : 8),
        SwitchPageLink(
          question: l10n.haveAccount,
          label: l10n.signIn,
          onPressed: _toSignIn,
        ),
      ],
    );
  }
}

/// Karakter level 1 di panel kiri komputer. Namanya ikut saat diketik.
class _SideCharacter extends StatelessWidget {
  const _SideCharacter({required this.name, required this.width});

  final String name;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return SizedBox(
      width: width,
      // Sedikit di atas tengah, seperti di mockup.
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Garis XP kosong, hanya titik awalnya yang terlihat.
            const LevelEmblem(level: 1, fraction: 0.0001, size: 236),
            const SizedBox(height: 21),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.headerTitle,
                  fontSize: 34,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'Level 1 · Novice',
              style: TextStyle(
                color: c.headerSubtitle,
                fontSize: 16.5,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu karakter di HP.
class _CharacterCard extends StatelessWidget {
  const _CharacterCard({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(11.5, 7, 16, 7),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 78),
        child: Row(
          children: [
            const LevelEmblem(
              level: 1,
              fraction: 0.0001,
              size: 77,
              showWord: false,
            ),
            const SizedBox(width: 15.5),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 21,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Level 1 · Novice',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 14,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Hiasan saja: karakternya belum punya XP.
                  ExcludeSemantics(
                    child: Transform.translate(
                      offset: const Offset(-6.5, 0),
                      child: const RelicProgressLine(value: 0.001),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
