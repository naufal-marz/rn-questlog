// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabToday => 'Today';

  @override
  String get tabWeekly => 'Weekly';

  @override
  String get tabHabit => 'Habit';

  @override
  String get tabCharacter => 'Character';

  @override
  String get addButton => 'Add';

  @override
  String get comingSoon => 'Coming soon.';

  @override
  String get emptyPage => 'This page is not built yet.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get signOut => 'Sign out';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in to continue your journey.';

  @override
  String get signInOnlineInfo =>
      'You only need internet to sign in. After that, the app works offline.';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get signUpTitle => 'Create your character';

  @override
  String get characterPlaceholder => 'Your character';

  @override
  String get characterNameLabel => 'Character name';

  @override
  String get emailLabel => 'Campus email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Min. 8 characters, letters and numbers';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Type the password again';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get passwordWarning =>
      'Keep your password safe. A forgotten password can\'t be recovered yet.';

  @override
  String get errorRequired => 'This can\'t be empty.';

  @override
  String get errorInvalidEmail => 'This email address isn\'t valid.';

  @override
  String get errorPasswordRule =>
      'At least 8 characters, with letters and numbers.';

  @override
  String get errorPasswordMismatch => 'The passwords don\'t match yet.';

  @override
  String get errorWrongCredentials => 'Wrong email or password.';

  @override
  String get errorEmailTaken =>
      'This email already has an account. Please sign in.';

  @override
  String get errorNoConnection =>
      'Can\'t reach the server. Check your internet connection.';

  @override
  String get errorTooManyAttempts => 'Too many attempts. Please wait a moment.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';
}
