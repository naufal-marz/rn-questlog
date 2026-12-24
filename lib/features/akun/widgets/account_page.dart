import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/navigation/page_transitions.dart';
import '../../../core/theme/relic_colors.dart';
import '../../../core/widgets/loading/loading_dots.dart';
import '../auth_repository.dart';

/// Kerangka layar Masuk dan Daftar. Isinya bisa digulir, dan lebarnya dibatasi
/// supaya tetap nyaman di web.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MovingPart(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kotak informasi dengan ikon di kiri.
class InfoBox extends StatelessWidget {
  const InfoBox({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
    this.isError = false,
    this.action,
  });

  final String text;
  final IconData icon;
  final bool isError;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      liveRegion: isError,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.panel,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isError ? c.danger : c.goldPale),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isError ? c.danger : c.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: TextStyle(color: c.text, fontSize: 13)),
                  ?action,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pesan gagal yang tidak terkait satu kolom, misalnya tidak ada internet.
class FailureBox extends StatelessWidget {
  const FailureBox({super.key, required this.failure, required this.onRetry});

  final AuthFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = failure == AuthFailure.noConnection;
    return InfoBox(
      isError: true,
      icon: offline ? Icons.wifi_off : Icons.error_outline,
      text: switch (failure) {
        AuthFailure.noConnection => l10n.errorNoConnection,
        AuthFailure.tooManyAttempts => l10n.errorTooManyAttempts,
        _ => l10n.errorUnknown,
      },
      action: offline
          ? TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onRetry,
              child: Text(l10n.retry),
            )
          : null,
    );
  }
}

/// Tombol utama yang bertuliskan "Sedang memuat" selama menunggu server.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton(
      // Selama menunggu, tombolnya mati tetapi warnanya tidak memudar.
      style: FilledButton.styleFrom(
        disabledBackgroundColor: colors.primary,
        disabledForegroundColor: colors.onPrimary,
      ),
      onPressed: busy ? null : onPressed,
      child: busy ? const LoadingDots() : Text(label),
    );
  }
}

/// Baris "Belum punya akun? Daftar".
class SwitchPageLink extends StatelessWidget {
  const SwitchPageLink({
    super.key,
    required this.question,
    required this.label,
    required this.onPressed,
  });

  final String question;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: TextStyle(color: context.relic.textSecondary)),
        TextButton(onPressed: onPressed, child: Text(label)),
      ],
    );
  }
}
