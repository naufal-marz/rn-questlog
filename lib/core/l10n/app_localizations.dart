import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get tabWeekly;

  /// No description provided for @tabHabit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get tabHabit;

  /// No description provided for @tabCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get tabCharacter;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon.'**
  String get comingSoon;

  /// No description provided for @emptyPage.
  ///
  /// In en, this message translates to:
  /// **'This page is not built yet.'**
  String get emptyPage;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your journey.'**
  String get signInSubtitle;

  /// No description provided for @signInOnlineInfo.
  ///
  /// In en, this message translates to:
  /// **'You only need internet to sign in. After that, the app works offline.'**
  String get signInOnlineInfo;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get noAccountYet;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your character'**
  String get signUpTitle;

  /// No description provided for @characterPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your character'**
  String get characterPlaceholder;

  /// No description provided for @characterNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Character name'**
  String get characterNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Campus email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Min. 8 characters, letters and numbers'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Type the password again'**
  String get confirmPasswordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @passwordWarning.
  ///
  /// In en, this message translates to:
  /// **'Keep your password safe. A forgotten password can\'t be recovered yet.'**
  String get passwordWarning;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be empty.'**
  String get errorRequired;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'This email address isn\'t valid.'**
  String get errorInvalidEmail;

  /// No description provided for @errorPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, with letters and numbers.'**
  String get errorPasswordRule;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match yet.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorWrongCredentials;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Please sign in.'**
  String get errorEmailTaken;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your internet connection.'**
  String get errorNoConnection;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task name'**
  String get taskTitleLabel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTask;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @syncSaved.
  ///
  /// In en, this message translates to:
  /// **'All saved'**
  String get syncSaved;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @refreshOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Your data is still saved on this device.'**
  String get refreshOffline;

  /// No description provided for @signOutPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Some changes aren\'t sent yet'**
  String get signOutPendingTitle;

  /// No description provided for @signOutDiscard.
  ///
  /// In en, this message translates to:
  /// **'Sign out and discard'**
  String get signOutDiscard;

  /// No description provided for @offlinePending.
  ///
  /// In en, this message translates to:
  /// **'Offline, {count, plural, =1{1 change waiting} other{{count} changes waiting}}'**
  String offlinePending(int count);

  /// No description provided for @signOutPendingBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change hasn\'t reached the server} other{{count} changes haven\'t reached the server}}. If you sign out now, they will be lost.'**
  String signOutPendingBody(int count);

  /// No description provided for @tasksDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String tasksDone(int done, int total);

  /// No description provided for @categoryStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get categoryStudy;

  /// No description provided for @categoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get categoryWork;

  /// No description provided for @categorySelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get categorySelf;

  /// No description provided for @categoryHobby.
  ///
  /// In en, this message translates to:
  /// **'Hobby'**
  String get categoryHobby;

  /// No description provided for @fieldDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get fieldDay;

  /// No description provided for @fieldPlannedDate.
  ///
  /// In en, this message translates to:
  /// **'Planned day'**
  String get fieldPlannedDate;

  /// No description provided for @fieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get fieldDueDate;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get fieldDifficulty;

  /// No description provided for @fieldPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @noDay.
  ///
  /// In en, this message translates to:
  /// **'No day'**
  String get noDay;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @noPriority.
  ///
  /// In en, this message translates to:
  /// **'No priority'**
  String get noPriority;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Only the title is required. This box stays open after saving.'**
  String get quickAddHint;

  /// No description provided for @taskDetail.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetail;

  /// No description provided for @subtasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasksTitle;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsTitle;

  /// No description provided for @addSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add a subtask'**
  String get addSubtask;

  /// No description provided for @deleteSubtask.
  ///
  /// In en, this message translates to:
  /// **'Delete subtask'**
  String get deleteSubtask;

  /// No description provided for @moveSubtask.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get moveSubtask;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note'**
  String get notesHint;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noNotes;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markDone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @allStepsDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'All subtasks are done'**
  String get allStepsDoneTitle;

  /// No description provided for @allStepsDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Mark this task as done too?'**
  String get allStepsDoneBody;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @taskAdded.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" added.'**
  String taskAdded(String title);

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" deleted.'**
  String taskDeleted(String title);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadingButton.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingButton;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t load yet'**
  String get loadFailedTitle;

  /// No description provided for @loadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet, then try again. The data on this device is safe.'**
  String get loadFailedBody;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @focusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusTitle;

  /// No description provided for @focusEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick up to 3 of today\'s most important tasks.'**
  String get focusEmpty;

  /// No description provided for @pickFocus.
  ///
  /// In en, this message translates to:
  /// **'Pick focus'**
  String get pickFocus;

  /// No description provided for @focusQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which 3 matter most?'**
  String get focusQuestion;

  /// No description provided for @focusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your focus shows at the top of Today.'**
  String get focusSubtitle;

  /// No description provided for @focusPicked.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} picked'**
  String focusPicked(int count, int max);

  /// No description provided for @todayTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get todayTasksTitle;

  /// No description provided for @noTasksToday.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today yet.'**
  String get noTasksToday;

  /// No description provided for @startToday.
  ///
  /// In en, this message translates to:
  /// **'Start the day'**
  String get startToday;

  /// No description provided for @overdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueTitle;

  /// No description provided for @otherTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Other tasks'**
  String get otherTasksTitle;

  /// No description provided for @doneCount.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String doneCount(int count);

  /// No description provided for @emptyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the one most important thing today?'**
  String get emptyTodayTitle;

  /// No description provided for @emptyTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Write one task...'**
  String get emptyTodayHint;

  /// No description provided for @allDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get allDoneTitle;

  /// No description provided for @subtaskCount.
  ///
  /// In en, this message translates to:
  /// **'Subtasks {done}/{total}'**
  String subtaskCount(int done, int total);

  /// No description provided for @dueDay.
  ///
  /// In en, this message translates to:
  /// **'due {day}'**
  String dueDay(String day);

  /// No description provided for @plannedDay.
  ///
  /// In en, this message translates to:
  /// **'planned {day}'**
  String plannedDay(String day);

  /// No description provided for @dayTodayInline.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dayTodayInline;

  /// No description provided for @dayTomorrowInline.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get dayTomorrowInline;

  /// No description provided for @dayYesterdayInline.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get dayYesterdayInline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
