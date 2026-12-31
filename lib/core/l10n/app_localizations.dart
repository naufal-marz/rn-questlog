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

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details below to start your adventure.'**
  String get signUpSubtitle;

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

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You need the internet to sign in again.'**
  String get signOutBody;

  /// No description provided for @signOutDiscard.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway and discard'**
  String get signOutDiscard;

  /// No description provided for @offlinePending.
  ///
  /// In en, this message translates to:
  /// **'Offline, {count, plural, =1{1 change waiting} other{{count} changes waiting}}'**
  String offlinePending(int count);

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

  /// No description provided for @taskDeletedShort.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeletedShort;

  /// No description provided for @priorityNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get priorityNone;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @showSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Show subtasks'**
  String get showSubtasks;

  /// No description provided for @hideSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Hide subtasks'**
  String get hideSubtasks;

  /// No description provided for @tabWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get tabWeek;

  /// No description provided for @tabQuestline.
  ///
  /// In en, this message translates to:
  /// **'Questline'**
  String get tabQuestline;

  /// No description provided for @weekFocus.
  ///
  /// In en, this message translates to:
  /// **'This week\'s focus'**
  String get weekFocus;

  /// No description provided for @nextWeekFocus.
  ///
  /// In en, this message translates to:
  /// **'Next week\'s focus'**
  String get nextWeekFocus;

  /// No description provided for @otherWeekFocus.
  ///
  /// In en, this message translates to:
  /// **'That week\'s focus'**
  String get otherWeekFocus;

  /// No description provided for @toThisWeek.
  ///
  /// In en, this message translates to:
  /// **'To this week'**
  String get toThisWeek;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @followingWeek.
  ///
  /// In en, this message translates to:
  /// **'Following week'**
  String get followingWeek;

  /// No description provided for @focusDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String focusDone(int done, int total);

  /// No description provided for @noWeekFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'No focus yet'**
  String get noWeekFocusTitle;

  /// No description provided for @noWeekFocusBody.
  ///
  /// In en, this message translates to:
  /// **'You can pick up to 5.'**
  String get noWeekFocusBody;

  /// No description provided for @planWeek.
  ///
  /// In en, this message translates to:
  /// **'Plan the Week'**
  String get planWeek;

  /// No description provided for @planThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Plan this week'**
  String get planThisWeek;

  /// No description provided for @planNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Plan next week'**
  String get planNextWeek;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @reviewLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Review last week'**
  String get reviewLastWeek;

  /// No description provided for @reviewWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly Review'**
  String get reviewWeek;

  /// No description provided for @noTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasksYet;

  /// No description provided for @addFirstTaskBelow.
  ///
  /// In en, this message translates to:
  /// **'Add its first task below.'**
  String get addFirstTaskBelow;

  /// No description provided for @noTasksThatDay.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get noTasksThatDay;

  /// No description provided for @countDone.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String countDone(int count);

  /// No description provided for @countOpen.
  ///
  /// In en, this message translates to:
  /// **'{count} not done'**
  String countOpen(int count);

  /// No description provided for @andOthers.
  ///
  /// In en, this message translates to:
  /// **'{title}, and {count} more'**
  String andOthers(String title, int count);

  /// No description provided for @unscheduled.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get unscheduled;

  /// No description provided for @unscheduledInline.
  ///
  /// In en, this message translates to:
  /// **'unscheduled'**
  String get unscheduledInline;

  /// No description provided for @moreCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreCount(int count);

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @leftoverQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear up last week'**
  String get leftoverQuestion;

  /// No description provided for @leftoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Decide one by one, so this week starts clean.'**
  String get leftoverSubtitle;

  /// No description provided for @unfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get unfinished;

  /// No description provided for @keepForLater.
  ///
  /// In en, this message translates to:
  /// **'Keep for later'**
  String get keepForLater;

  /// No description provided for @deleteChoice.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteChoice;

  /// No description provided for @keepForLaterNote.
  ///
  /// In en, this message translates to:
  /// **'Keep for later: moves to Unscheduled.'**
  String get keepForLaterNote;

  /// No description provided for @movedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{moved once} other{moved {count} times}}'**
  String movedTimes(int count);

  /// No description provided for @noDueDateInline.
  ///
  /// In en, this message translates to:
  /// **'no due date'**
  String get noDueDateInline;

  /// No description provided for @tasksDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task deleted} other{{count} tasks deleted}}'**
  String tasksDeletedCount(int count);

  /// No description provided for @weekFocusQuestion.
  ///
  /// In en, this message translates to:
  /// **'What must get done?'**
  String get weekFocusQuestion;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @writeNewTask.
  ///
  /// In en, this message translates to:
  /// **'Write a new task'**
  String get writeNewTask;

  /// No description provided for @noTasksToPick.
  ///
  /// In en, this message translates to:
  /// **'No tasks to pick yet. Write one first.'**
  String get noTasksToPick;

  /// No description provided for @spreadQuestion.
  ///
  /// In en, this message translates to:
  /// **'When will you do them?'**
  String get spreadQuestion;

  /// No description provided for @spreadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a task, then tap its day.'**
  String get spreadSubtitle;

  /// No description provided for @putHere.
  ///
  /// In en, this message translates to:
  /// **'Put here'**
  String get putHere;

  /// No description provided for @allScheduled.
  ///
  /// In en, this message translates to:
  /// **'Every task has a day.'**
  String get allScheduled;

  /// No description provided for @savePlan.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get savePlan;

  /// No description provided for @reviewDoneQuestion.
  ///
  /// In en, this message translates to:
  /// **'Look what you finished'**
  String get reviewDoneQuestion;

  /// No description provided for @reviewDoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Week of {range}. Good work!'**
  String reviewDoneSubtitle(String range);

  /// No description provided for @reviewNoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Week of {range}. That\'s fine, let\'s start fresh.'**
  String reviewNoneSubtitle(String range);

  /// No description provided for @tasksDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'tasks done'**
  String get tasksDoneLabel;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See {count} more'**
  String seeMore(int count);

  /// No description provided for @nothingDoneThen.
  ///
  /// In en, this message translates to:
  /// **'No tasks were finished that week.'**
  String get nothingDoneThen;

  /// No description provided for @nothingDone.
  ///
  /// In en, this message translates to:
  /// **'No tasks finished this week yet. Pick a small one to get going.'**
  String get nothingDone;

  /// No description provided for @pendingQuestion.
  ///
  /// In en, this message translates to:
  /// **'What about the rest?'**
  String get pendingQuestion;

  /// No description provided for @pendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep what still matters, let go of the rest.'**
  String get pendingSubtitle;

  /// No description provided for @closingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Another week wrapped up'**
  String get closingQuestion;

  /// No description provided for @closingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to plan the next one?'**
  String get closingSubtitle;

  /// No description provided for @reviewFinished.
  ///
  /// In en, this message translates to:
  /// **'Review finished'**
  String get reviewFinished;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @questlinesActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get questlinesActive;

  /// No description provided for @shapeStaged.
  ///
  /// In en, this message translates to:
  /// **'Staged'**
  String get shapeStaged;

  /// No description provided for @shapeList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get shapeList;

  /// No description provided for @shapeStagedInfo.
  ///
  /// In en, this message translates to:
  /// **'In order, like the chapters of a thesis.'**
  String get shapeStagedInfo;

  /// No description provided for @shapeListInfo.
  ///
  /// In en, this message translates to:
  /// **'No order, like assignments per course.'**
  String get shapeListInfo;

  /// No description provided for @questTasks.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks'**
  String questTasks(int done, int total);

  /// No description provided for @questTasksDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks done'**
  String questTasksDone(int done, int total);

  /// No description provided for @countOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String countOf(int done, int total);

  /// No description provided for @sectionsFinished.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String sectionsFinished(int done, int total);

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next:'**
  String get nextUp;

  /// No description provided for @nearestDue.
  ///
  /// In en, this message translates to:
  /// **'Due soon:'**
  String get nearestDue;

  /// No description provided for @nextStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStepTitle;

  /// No description provided for @newQuestline.
  ///
  /// In en, this message translates to:
  /// **'New Questline'**
  String get newQuestline;

  /// No description provided for @createQuestline.
  ///
  /// In en, this message translates to:
  /// **'Create questline'**
  String get createQuestline;

  /// No description provided for @questlineEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Got something big to do?'**
  String get questlineEmptyTitle;

  /// No description provided for @questlineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Break it into small steps inside one questline, such as \"Thesis\" or \"Final exams\".'**
  String get questlineEmptyBody;

  /// No description provided for @goalQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the end result?'**
  String get goalQuestion;

  /// No description provided for @goalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write it as if it\'s done, so the direction is clear.'**
  String get goalSubtitle;

  /// No description provided for @questlineName.
  ///
  /// In en, this message translates to:
  /// **'Questline name'**
  String get questlineName;

  /// No description provided for @questlineNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Thesis'**
  String get questlineNameHint;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'End result'**
  String get goalLabel;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get goalHint;

  /// No description provided for @goalExample.
  ///
  /// In en, this message translates to:
  /// **'Example: all final assignments handed in'**
  String get goalExample;

  /// No description provided for @shapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get shapeTitle;

  /// No description provided for @pickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get pickOne;

  /// No description provided for @dueQuestion.
  ///
  /// In en, this message translates to:
  /// **'When is it due?'**
  String get dueQuestion;

  /// No description provided for @dueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if you don\'t know yet.'**
  String get dueSubtitle;

  /// No description provided for @weeksLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week to go} other{{count} weeks to go}}'**
  String weeksLeft(int count);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day to go} other{{count} days to go}}'**
  String daysLeft(int count);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @followingMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get followingMonth;

  /// No description provided for @pickDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDayTitle;

  /// No description provided for @pickDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a due date'**
  String get pickDueTitle;

  /// No description provided for @useThisDate.
  ///
  /// In en, this message translates to:
  /// **'Use this date'**
  String get useThisDate;

  /// No description provided for @thisFriday.
  ///
  /// In en, this message translates to:
  /// **'This Friday'**
  String get thisFriday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @noFocusThatWeek.
  ///
  /// In en, this message translates to:
  /// **'No focus that week'**
  String get noFocusThatWeek;

  /// No description provided for @questCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Quest complete!'**
  String get questCardTitle;

  /// No description provided for @questCardStreak.
  ///
  /// In en, this message translates to:
  /// **'Your flame is now {count, plural, =1{1 day} other{{count} days}}.'**
  String questCardStreak(int count);

  /// No description provided for @milestoneQuestion.
  ///
  /// In en, this message translates to:
  /// **'What are the big parts?'**
  String get milestoneQuestion;

  /// No description provided for @milestoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write 2 to 5 milestones, starting with the first.'**
  String get milestoneSubtitle;

  /// No description provided for @milestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get milestone;

  /// No description provided for @addMilestoneHere.
  ///
  /// In en, this message translates to:
  /// **'Write another milestone'**
  String get addMilestoneHere;

  /// No description provided for @firstMilestoneHere.
  ///
  /// In en, this message translates to:
  /// **'Write the first milestone'**
  String get firstMilestoneHere;

  /// No description provided for @milestoneTipTitle.
  ///
  /// In en, this message translates to:
  /// **'What is a milestone?'**
  String get milestoneTipTitle;

  /// No description provided for @milestoneTip.
  ///
  /// In en, this message translates to:
  /// **'A big stage with a result you can see, such as one chapter handed in.'**
  String get milestoneTip;

  /// No description provided for @groupQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do you want to group it?'**
  String get groupQuestion;

  /// No description provided for @groupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'There\'s no order, so you can start anywhere.'**
  String get groupSubtitle;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @groupCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group} other{{count} groups}}'**
  String groupCount(int count);

  /// No description provided for @addGroupHere.
  ///
  /// In en, this message translates to:
  /// **'Write another group'**
  String get addGroupHere;

  /// No description provided for @firstGroupHere.
  ///
  /// In en, this message translates to:
  /// **'Write the first group'**
  String get firstGroupHere;

  /// No description provided for @groupTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Example groups'**
  String get groupTipTitle;

  /// No description provided for @groupTip.
  ///
  /// In en, this message translates to:
  /// **'Courses during finals, or rooms when cleaning the house.'**
  String get groupTip;

  /// No description provided for @firstTasksQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the first step?'**
  String get firstTasksQuestion;

  /// No description provided for @firstTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write small tasks you can finish in a day.'**
  String get firstTasksSubtitle;

  /// No description provided for @groupTasksQuestion.
  ///
  /// In en, this message translates to:
  /// **'What are the tasks?'**
  String get groupTasksQuestion;

  /// No description provided for @groupTasksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write the tasks and due dates, one group at a time.'**
  String get groupTasksSubtitle;

  /// No description provided for @countTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String countTasks(int count);

  /// No description provided for @addNextTask.
  ///
  /// In en, this message translates to:
  /// **'Write the next task'**
  String get addNextTask;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeItem(String name);

  /// No description provided for @moveItem.
  ///
  /// In en, this message translates to:
  /// **'Reorder {name}'**
  String moveItem(String name);

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'The unfinished questline won\'t be saved.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @goalLine.
  ///
  /// In en, this message translates to:
  /// **'End result: {goal}'**
  String goalLine(String goal);

  /// No description provided for @sendToWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 task to this week} other{Send {count} tasks to this week}}'**
  String sendToWeek(int count);

  /// No description provided for @sentToWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task added to Not scheduled in Weekly.} other{{count} tasks added to Not scheduled in Weekly.}}'**
  String sentToWeek(int count);

  /// No description provided for @milestoneDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is done!'**
  String milestoneDone(String name);

  /// No description provided for @fillNext.
  ///
  /// In en, this message translates to:
  /// **'Now add tasks for {name}.'**
  String fillNext(String name);

  /// No description provided for @fillFirst.
  ///
  /// In en, this message translates to:
  /// **'Start with the first task for {name}.'**
  String fillFirst(String name);

  /// No description provided for @addTaskHere.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTaskHere;

  /// No description provided for @addMilestone.
  ///
  /// In en, this message translates to:
  /// **'Add milestone'**
  String get addMilestone;

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get addGroup;

  /// No description provided for @allTasksDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'All tasks are done'**
  String get allTasksDoneTitle;

  /// No description provided for @allTasksDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Is this questline complete? If something is missing, add it below.'**
  String get allTasksDoneBody;

  /// No description provided for @markQuestlineDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markQuestlineDone;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editQuestline.
  ///
  /// In en, this message translates to:
  /// **'Edit questline'**
  String get editQuestline;

  /// No description provided for @questlineMenu.
  ///
  /// In en, this message translates to:
  /// **'Questline menu'**
  String get questlineMenu;

  /// No description provided for @sectionMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu for {name}'**
  String sectionMenu(String name);

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @deleteName.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteName(String name);

  /// No description provided for @deleteWithTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and the task inside?} other{and the {count} tasks inside?}}'**
  String deleteWithTasks(int count);

  /// No description provided for @deleteEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no tasks inside.'**
  String get deleteEmpty;

  /// No description provided for @deleteKeepsXp.
  ///
  /// In en, this message translates to:
  /// **'You keep the XP you earned, and your level stays.'**
  String get deleteKeepsXp;

  /// No description provided for @deleteTasksButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 task} other{Delete {count} tasks}}'**
  String deleteTasksButton(int count);

  /// No description provided for @withoutSection.
  ///
  /// In en, this message translates to:
  /// **'Other tasks'**
  String get withoutSection;

  /// No description provided for @openQuestline.
  ///
  /// In en, this message translates to:
  /// **'Open questline'**
  String get openQuestline;

  /// No description provided for @noQuestline.
  ///
  /// In en, this message translates to:
  /// **'No questline'**
  String get noQuestline;

  /// No description provided for @questlineChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get questlineChoose;

  /// No description provided for @sectionPick.
  ///
  /// In en, this message translates to:
  /// **'Which part does it go in?'**
  String get sectionPick;

  /// No description provided for @deleteQuestlineOnly.
  ///
  /// In en, this message translates to:
  /// **'Delete questline'**
  String get deleteQuestlineOnly;

  /// No description provided for @deleteSectionOnly.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteSectionOnly;

  /// No description provided for @questlineDoneInfo.
  ///
  /// In en, this message translates to:
  /// **'Questline done'**
  String get questlineDoneInfo;

  /// No description provided for @savedChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get savedChanges;

  /// No description provided for @planToday.
  ///
  /// In en, this message translates to:
  /// **'Plan Today'**
  String get planToday;

  /// No description provided for @yesterdayQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear up yesterday'**
  String get yesterdayQuestion;

  /// No description provided for @yesterdaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Decide on what\'s unfinished, so nothing slips through.'**
  String get yesterdaySubtitle;

  /// No description provided for @unfinishedTasks.
  ///
  /// In en, this message translates to:
  /// **'Unfinished tasks'**
  String get unfinishedTasks;

  /// No description provided for @moveDay.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get moveDay;

  /// No description provided for @moveDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to which day?'**
  String get moveDayTitle;

  /// No description provided for @undecidedNote.
  ///
  /// In en, this message translates to:
  /// **'Undecided tasks stay in Overdue.'**
  String get undecidedNote;

  /// No description provided for @todayQuestion.
  ///
  /// In en, this message translates to:
  /// **'What will you do today?'**
  String get todayQuestion;

  /// No description provided for @todaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick just enough. The rest stays safe in the week plan.'**
  String get todaySubtitle;

  /// No description provided for @fromWeekPlan.
  ///
  /// In en, this message translates to:
  /// **'From this week\'s plan'**
  String get fromWeekPlan;

  /// No description provided for @dueSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoonTitle;

  /// No description provided for @pickedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String pickedOf(int done, int total);

  /// No description provided for @nothingToPick.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pick yet. Write the one thing that matters most today.'**
  String get nothingToPick;

  /// No description provided for @addNewTask.
  ///
  /// In en, this message translates to:
  /// **'Add a new task'**
  String get addNewTask;

  /// No description provided for @tasksForToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task for today} other{{count} tasks for today}}'**
  String tasksForToday(int count);

  /// No description provided for @planWeekFirst.
  ///
  /// In en, this message translates to:
  /// **'Plan the week first'**
  String get planWeekFirst;

  /// No description provided for @reviewReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your weekly review is ready!'**
  String get reviewReadyTitle;

  /// No description provided for @reviewReadyBody.
  ///
  /// In en, this message translates to:
  /// **'See how you did this week.'**
  String get reviewReadyBody;

  /// No description provided for @reviewNowOrLater.
  ///
  /// In en, this message translates to:
  /// **'Now or later tonight.'**
  String get reviewNowOrLater;

  /// No description provided for @newWeekStarts.
  ///
  /// In en, this message translates to:
  /// **'A new week begins!'**
  String get newWeekStarts;

  /// No description provided for @lastWeekDone.
  ///
  /// In en, this message translates to:
  /// **'You finished {count, plural, =1{1 task} other{{count} tasks}} last week.'**
  String lastWeekDone(int count);

  /// No description provided for @lastWeekLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task is} other{{count} tasks are}} still open from last week.'**
  String lastWeekLeft(int count);

  /// No description provided for @lastWeekDoneLeft.
  ///
  /// In en, this message translates to:
  /// **'You finished {done, plural, =1{1 task} other{{done} tasks}} last week, and {left, plural, =1{1 is} other{{left} are}} still open.'**
  String lastWeekDoneLeft(int done, int left);

  /// No description provided for @lastWeekClear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Clear it first, so it doesn\'t pile up.} other{Clear them first, so they don\'t pile up.}}'**
  String lastWeekClear(int count);

  /// No description provided for @lastWeekLook.
  ///
  /// In en, this message translates to:
  /// **'Look back at last week before you start this one.'**
  String get lastWeekLook;

  /// No description provided for @newWeekFocus.
  ///
  /// In en, this message translates to:
  /// **'Pick this week\'s focus first, so you know what to do each day.'**
  String get newWeekFocus;

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get startReview;

  /// No description provided for @straightToToday.
  ///
  /// In en, this message translates to:
  /// **'Not now, go to today'**
  String get straightToToday;

  /// No description provided for @planShort.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get planShort;

  /// No description provided for @lastWeekShort.
  ///
  /// In en, this message translates to:
  /// **'last week'**
  String get lastWeekShort;

  /// No description provided for @thisWeekShort.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get thisWeekShort;

  /// No description provided for @todayShort.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayShort;

  /// No description provided for @xpCapReached.
  ///
  /// In en, this message translates to:
  /// **'today\'s XP limit reached'**
  String get xpCapReached;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get streakDays;

  /// No description provided for @dailyQuest.
  ///
  /// In en, this message translates to:
  /// **'Daily Quest'**
  String get dailyQuest;

  /// No description provided for @levelWord.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelWord;

  /// No description provided for @levelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up!'**
  String get levelUpTitle;

  /// No description provided for @levelUpBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'Your hard work paid off.'**
  String get levelUpBodyPlain;

  /// No description provided for @levelUpBody.
  ///
  /// In en, this message translates to:
  /// **'Your hard work paid off, {name}.'**
  String levelUpBody(String name);

  /// No description provided for @xpEarnedLabel.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get xpEarnedLabel;

  /// No description provided for @hideInvite.
  ///
  /// In en, this message translates to:
  /// **'Hide this invitation'**
  String get hideInvite;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterTitle;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get statusOpen;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearRecent;

  /// No description provided for @searchIntro.
  ///
  /// In en, this message translates to:
  /// **'Type part of a task name, or use the filters above.'**
  String get searchIntro;

  /// No description provided for @searchIntroWide.
  ///
  /// In en, this message translates to:
  /// **'Type part of a task name, or use the filters beside.'**
  String get searchIntroWide;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @nothingFoundInfo.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or loosen the filters.'**
  String get nothingFoundInfo;

  /// No description provided for @infoDue.
  ///
  /// In en, this message translates to:
  /// **'due'**
  String get infoDue;

  /// No description provided for @infoDone.
  ///
  /// In en, this message translates to:
  /// **'done {day}'**
  String infoDone(String day);

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Tasks in your class\'s categories earn 20% bonus XP.'**
  String get categoriesIntro;

  /// No description provided for @defaultCategories.
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get defaultCategories;

  /// No description provided for @ownCategories.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get ownCategories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @defaultCategoriesNote.
  ///
  /// In en, this message translates to:
  /// **'Built-in categories can\'t be deleted.'**
  String get defaultCategoriesNote;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Volunteering'**
  String get categoryNameHint;

  /// No description provided for @categoryClass.
  ///
  /// In en, this message translates to:
  /// **'Matching class'**
  String get categoryClass;

  /// No description provided for @classLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} class'**
  String classLabel(String name);

  /// No description provided for @categoryMoves.
  ///
  /// In en, this message translates to:
  /// **'Everything in it moves to {category}. No tasks are deleted.'**
  String categoryMoves(String category);

  /// No description provided for @categoryDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'This category will be gone from all your devices.'**
  String get categoryDeleteAsk;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get manageCategories;

  /// No description provided for @collapseMenu.
  ///
  /// In en, this message translates to:
  /// **'Collapse menu'**
  String get collapseMenu;

  /// No description provided for @expandMenu.
  ///
  /// In en, this message translates to:
  /// **'Expand menu'**
  String get expandMenu;

  /// No description provided for @prepPack.
  ///
  /// In en, this message translates to:
  /// **'Prep Pack'**
  String get prepPack;

  /// No description provided for @dragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to one of the days'**
  String get dragHint;

  /// No description provided for @moreTasks.
  ///
  /// In en, this message translates to:
  /// **'{x, plural, one{1 more task} other{{x} more tasks}}'**
  String moreTasks(int x);

  /// No description provided for @spreadSubtitleWide.
  ///
  /// In en, this message translates to:
  /// **'Drag a task to its day, or click a task and then its day.'**
  String get spreadSubtitleWide;

  /// No description provided for @questBoard.
  ///
  /// In en, this message translates to:
  /// **'Quest Board'**
  String get questBoard;

  /// No description provided for @questBoardFrom.
  ///
  /// In en, this message translates to:
  /// **'Pick from the Quest Board'**
  String get questBoardFrom;

  /// No description provided for @dailyPack.
  ///
  /// In en, this message translates to:
  /// **'Daily pack'**
  String get dailyPack;

  /// No description provided for @yourQuests.
  ///
  /// In en, this message translates to:
  /// **'Your quests'**
  String get yourQuests;

  /// No description provided for @questsPicked.
  ///
  /// In en, this message translates to:
  /// **'{x} quests picked'**
  String questsPicked(int x);

  /// No description provided for @questsGoToday.
  ///
  /// In en, this message translates to:
  /// **'They go into today\'s tasks.'**
  String get questsGoToday;

  /// No description provided for @noQuestPicked.
  ///
  /// In en, this message translates to:
  /// **'No quests picked yet.'**
  String get noQuestPicked;

  /// No description provided for @takeQuests.
  ///
  /// In en, this message translates to:
  /// **'Take {x} quests'**
  String takeQuests(int x);

  /// No description provided for @rewardIfDone.
  ///
  /// In en, this message translates to:
  /// **'Reward if you finish them all'**
  String get rewardIfDone;

  /// No description provided for @xpReward.
  ///
  /// In en, this message translates to:
  /// **'+{x} XP'**
  String xpReward(int x);

  /// No description provided for @xpAmount.
  ///
  /// In en, this message translates to:
  /// **'{x} XP'**
  String xpAmount(int x);

  /// No description provided for @startDay.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startDay;

  /// No description provided for @startWhich.
  ///
  /// In en, this message translates to:
  /// **'Which day to start?'**
  String get startWhich;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @spreadOver.
  ///
  /// In en, this message translates to:
  /// **'Spread over {x} days'**
  String spreadOver(int x);

  /// No description provided for @questCount.
  ///
  /// In en, this message translates to:
  /// **'{x} quests'**
  String questCount(int x);

  /// No description provided for @addQuests.
  ///
  /// In en, this message translates to:
  /// **'Add {x} quests'**
  String addQuests(int x);

  /// No description provided for @uncheckHint.
  ///
  /// In en, this message translates to:
  /// **'Uncheck the quests you don\'t need.'**
  String get uncheckHint;

  /// No description provided for @questsAdded.
  ///
  /// In en, this message translates to:
  /// **'{x} quests added'**
  String questsAdded(int x);

  /// No description provided for @packLight.
  ///
  /// In en, this message translates to:
  /// **'Light Quests'**
  String get packLight;

  /// No description provided for @packStudy.
  ///
  /// In en, this message translates to:
  /// **'Study Buddy'**
  String get packStudy;

  /// No description provided for @packHome.
  ///
  /// In en, this message translates to:
  /// **'Tidy Home'**
  String get packHome;

  /// No description provided for @packExam.
  ///
  /// In en, this message translates to:
  /// **'Exam Week'**
  String get packExam;

  /// No description provided for @packDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline Week'**
  String get packDeadline;

  /// No description provided for @packWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get packWeekend;

  /// No description provided for @questDesk.
  ///
  /// In en, this message translates to:
  /// **'Tidy your desk for 10 minutes'**
  String get questDesk;

  /// No description provided for @questWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk for 15 minutes'**
  String get questWalk;

  /// No description provided for @questRead.
  ///
  /// In en, this message translates to:
  /// **'Read 5 pages'**
  String get questRead;

  /// No description provided for @questReply.
  ///
  /// In en, this message translates to:
  /// **'Reply to waiting messages'**
  String get questReply;

  /// No description provided for @questClothes.
  ///
  /// In en, this message translates to:
  /// **'Lay out tomorrow\'s clothes'**
  String get questClothes;

  /// No description provided for @questIdea.
  ///
  /// In en, this message translates to:
  /// **'Write down one idea'**
  String get questIdea;

  /// No description provided for @questNotes.
  ///
  /// In en, this message translates to:
  /// **'Reread your class notes'**
  String get questNotes;

  /// No description provided for @questFocus25.
  ///
  /// In en, this message translates to:
  /// **'Study with focus for 25 minutes'**
  String get questFocus25;

  /// No description provided for @questSummary.
  ///
  /// In en, this message translates to:
  /// **'Write a one-page summary'**
  String get questSummary;

  /// No description provided for @questPractice.
  ///
  /// In en, this message translates to:
  /// **'Do 5 practice questions'**
  String get questPractice;

  /// No description provided for @questMaterials.
  ///
  /// In en, this message translates to:
  /// **'Organise your class files'**
  String get questMaterials;

  /// No description provided for @questAsk.
  ///
  /// In en, this message translates to:
  /// **'Note one thing you don\'t get yet'**
  String get questAsk;

  /// No description provided for @questBed.
  ///
  /// In en, this message translates to:
  /// **'Make your bed'**
  String get questBed;

  /// No description provided for @questDishes.
  ///
  /// In en, this message translates to:
  /// **'Wash the dishes'**
  String get questDishes;

  /// No description provided for @questSweep.
  ///
  /// In en, this message translates to:
  /// **'Sweep one room'**
  String get questSweep;

  /// No description provided for @questTrash.
  ///
  /// In en, this message translates to:
  /// **'Take out the trash'**
  String get questTrash;

  /// No description provided for @questFold.
  ///
  /// In en, this message translates to:
  /// **'Fold clean clothes'**
  String get questFold;

  /// No description provided for @questFridge.
  ///
  /// In en, this message translates to:
  /// **'Check the fridge'**
  String get questFridge;

  /// No description provided for @prepCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect your class notes'**
  String get prepCollect;

  /// No description provided for @prepSummarise.
  ///
  /// In en, this message translates to:
  /// **'Summarise each chapter'**
  String get prepSummarise;

  /// No description provided for @prepExercises.
  ///
  /// In en, this message translates to:
  /// **'Do practice questions'**
  String get prepExercises;

  /// No description provided for @prepRepeat.
  ///
  /// In en, this message translates to:
  /// **'Go over the hard parts'**
  String get prepRepeat;

  /// No description provided for @prepTools.
  ///
  /// In en, this message translates to:
  /// **'Prepare your exam kit'**
  String get prepTools;

  /// No description provided for @prepSplit.
  ///
  /// In en, this message translates to:
  /// **'Split the work into small parts'**
  String get prepSplit;

  /// No description provided for @prepHardest.
  ///
  /// In en, this message translates to:
  /// **'Do the hardest part'**
  String get prepHardest;

  /// No description provided for @prepContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with the next part'**
  String get prepContinue;

  /// No description provided for @prepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check and improve the result'**
  String get prepCheck;

  /// No description provided for @prepSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit the final result'**
  String get prepSubmit;

  /// No description provided for @prepLaundry.
  ///
  /// In en, this message translates to:
  /// **'Do the week\'s laundry'**
  String get prepLaundry;

  /// No description provided for @prepRoom.
  ///
  /// In en, this message translates to:
  /// **'Clean your room'**
  String get prepRoom;

  /// No description provided for @prepShopping.
  ///
  /// In en, this message translates to:
  /// **'Shop for next week'**
  String get prepShopping;

  /// No description provided for @prepBag.
  ///
  /// In en, this message translates to:
  /// **'Pack your bag for Monday'**
  String get prepBag;

  /// No description provided for @firstReview.
  ///
  /// In en, this message translates to:
  /// **'Your first review is on {date}'**
  String firstReview(String date);

  /// No description provided for @reviewStillCounting.
  ///
  /// In en, this message translates to:
  /// **'Tasks you finish by tonight still count.'**
  String get reviewStillCounting;

  /// No description provided for @lastWeekResult.
  ///
  /// In en, this message translates to:
  /// **'Last week: {count, plural, =1{1 task done} other{{count} tasks done}}'**
  String lastWeekResult(int count);

  /// No description provided for @saveTask.
  ///
  /// In en, this message translates to:
  /// **'Save task'**
  String get saveTask;

  /// No description provided for @dropUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Drop here if the day is not decided yet'**
  String get dropUnscheduled;

  /// No description provided for @showDayTasks.
  ///
  /// In en, this message translates to:
  /// **'Show today\'s tasks'**
  String get showDayTasks;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @saveHabit.
  ///
  /// In en, this message translates to:
  /// **'Save habit'**
  String get saveHabit;

  /// No description provided for @habitDetail.
  ///
  /// In en, this message translates to:
  /// **'Habit details'**
  String get habitDetail;

  /// No description provided for @habitMenu.
  ///
  /// In en, this message translates to:
  /// **'Habit menu'**
  String get habitMenu;

  /// No description provided for @habitTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get habitTraining;

  /// No description provided for @habitVow.
  ///
  /// In en, this message translates to:
  /// **'Vow'**
  String get habitVow;

  /// No description provided for @habitTemptation.
  ///
  /// In en, this message translates to:
  /// **'Temptation'**
  String get habitTemptation;

  /// No description provided for @habitTrainingInfo.
  ///
  /// In en, this message translates to:
  /// **'A habit you want to do more often.'**
  String get habitTrainingInfo;

  /// No description provided for @habitVowInfo.
  ///
  /// In en, this message translates to:
  /// **'A promise you keep on schedule.'**
  String get habitVowInfo;

  /// No description provided for @habitTemptationInfo.
  ///
  /// In en, this message translates to:
  /// **'A habit you want to cut down.'**
  String get habitTemptationInfo;

  /// No description provided for @habitTrainingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + when you do it'**
  String get habitTrainingHint;

  /// No description provided for @habitVowHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + or − when it is due'**
  String get habitVowHint;

  /// No description provided for @habitTemptationHint.
  ///
  /// In en, this message translates to:
  /// **'Tap − if you slip'**
  String get habitTemptationHint;

  /// No description provided for @habitsToday.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} habits today'**
  String habitsToday(int done, int total);

  /// No description provided for @habitsNoneToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing to log today'**
  String get habitsNoneToday;

  /// No description provided for @habitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} to go.'**
  String habitsLeft(int count);

  /// No description provided for @habitsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All of today’s habits are done!'**
  String get habitsAllDone;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get longestStreak;

  /// No description provided for @longestStreakOf.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {name}, {count} {count, plural, =1{day} other{days}}'**
  String longestStreakOf(String name, int count);

  /// No description provided for @longestStreakTimesOf.
  ///
  /// In en, this message translates to:
  /// **'Longest streak: {name}, {count} in a row'**
  String longestStreakTimesOf(String name, int count);

  /// No description provided for @noStreakYet.
  ///
  /// In en, this message translates to:
  /// **'No streak yet. Start with one day.'**
  String get noStreakYet;

  /// No description provided for @habitSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get habitSummary;

  /// No description provided for @allHabitsDone.
  ///
  /// In en, this message translates to:
  /// **'All habits done that day'**
  String get allHabitsDone;

  /// No description provided for @streakWord.
  ///
  /// In en, this message translates to:
  /// **'streak'**
  String get streakWord;

  /// No description provided for @cleanDays.
  ///
  /// In en, this message translates to:
  /// **'clean days'**
  String get cleanDays;

  /// No description provided for @daysInRow.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get daysInRow;

  /// No description provided for @timesInRow.
  ///
  /// In en, this message translates to:
  /// **'in a row'**
  String get timesInRow;

  /// No description provided for @bestDays.
  ///
  /// In en, this message translates to:
  /// **'Best: {count} {count, plural, =1{day} other{days}}'**
  String bestDays(int count);

  /// No description provided for @bestTimes.
  ///
  /// In en, this message translates to:
  /// **'Best: {count} in a row'**
  String bestTimes(int count);

  /// No description provided for @fillYesterday.
  ///
  /// In en, this message translates to:
  /// **'Fill in yesterday'**
  String get fillYesterday;

  /// No description provided for @nextHabitDay.
  ///
  /// In en, this message translates to:
  /// **'Next: {day}'**
  String nextHabitDay(String day);

  /// No description provided for @noHabits.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get noHabits;

  /// No description provided for @noHabitsPhone.
  ///
  /// In en, this message translates to:
  /// **'Pick an example below or tap +.'**
  String get noHabitsPhone;

  /// No description provided for @noHabitsWide.
  ///
  /// In en, this message translates to:
  /// **'Pick an example on the side or make your own.'**
  String get noHabitsWide;

  /// No description provided for @habitExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples to start with'**
  String get habitExamples;

  /// No description provided for @exampleReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get exampleReading;

  /// No description provided for @exampleMedicine.
  ///
  /// In en, this message translates to:
  /// **'Take medicine'**
  String get exampleMedicine;

  /// No description provided for @exampleLateNight.
  ///
  /// In en, this message translates to:
  /// **'Staying up late'**
  String get exampleLateNight;

  /// No description provided for @iconAndName.
  ///
  /// In en, this message translates to:
  /// **'Icon and name'**
  String get iconAndName;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitName;

  /// No description provided for @pickIcon.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon'**
  String get pickIcon;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldType;

  /// No description provided for @typeLocked.
  ///
  /// In en, this message translates to:
  /// **'The type can’t be changed after the habit is created.'**
  String get typeLocked;

  /// No description provided for @inClass.
  ///
  /// In en, this message translates to:
  /// **'{category} belongs to the {questClass} class.'**
  String inClass(String category, String questClass);

  /// No description provided for @fieldSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get fieldSchedule;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @certainDays.
  ///
  /// In en, this message translates to:
  /// **'Certain days'**
  String get certainDays;

  /// No description provided for @scheduleNote.
  ///
  /// In en, this message translates to:
  /// **'Days off schedule don’t break your streak.'**
  String get scheduleNote;

  /// No description provided for @scheduleStreakDrop.
  ///
  /// In en, this message translates to:
  /// **'With this schedule, your streak of {count} becomes {goal}.'**
  String scheduleStreakDrop(int count, int goal);

  /// No description provided for @toNextBonus.
  ///
  /// In en, this message translates to:
  /// **'{count} more to the {xp} XP bonus at streak {goal}'**
  String toNextBonus(int count, int xp, int goal);

  /// No description provided for @allBonuses.
  ///
  /// In en, this message translates to:
  /// **'You’ve earned every bonus on this streak.'**
  String get allBonuses;

  /// No description provided for @markKept.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get markKept;

  /// No description provided for @markClean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get markClean;

  /// No description provided for @markMissed.
  ///
  /// In en, this message translates to:
  /// **'Mark as missed'**
  String get markMissed;

  /// No description provided for @markSlipped.
  ///
  /// In en, this message translates to:
  /// **'Slipped'**
  String get markSlipped;

  /// No description provided for @markPending.
  ///
  /// In en, this message translates to:
  /// **'Not filled in'**
  String get markPending;

  /// No description provided for @yesterdayUnfilled.
  ///
  /// In en, this message translates to:
  /// **'Yesterday isn’t filled in'**
  String get yesterdayUnfilled;

  /// No description provided for @yesterdayFilled.
  ///
  /// In en, this message translates to:
  /// **'Yesterday is filled in'**
  String get yesterdayFilled;

  /// No description provided for @yesterdayClean.
  ///
  /// In en, this message translates to:
  /// **'Yesterday counts as clean'**
  String get yesterdayClean;

  /// No description provided for @yesterdayNote.
  ///
  /// In en, this message translates to:
  /// **'You can fill it in until tonight.'**
  String get yesterdayNote;

  /// No description provided for @yesterdayFilledNote.
  ///
  /// In en, this message translates to:
  /// **'You can change it until tonight.'**
  String get yesterdayFilledNote;

  /// No description provided for @yesterdayCleanNote.
  ///
  /// In en, this message translates to:
  /// **'Tap − if you slipped.'**
  String get yesterdayCleanNote;

  /// No description provided for @comebackTitle.
  ///
  /// In en, this message translates to:
  /// **'Back on track, well done!'**
  String get comebackTitle;

  /// No description provided for @comebackBody.
  ///
  /// In en, this message translates to:
  /// **'It broke before, and now it’s going again.'**
  String get comebackBody;

  /// No description provided for @streakLostTitle.
  ///
  /// In en, this message translates to:
  /// **'That’s okay'**
  String get streakLostTitle;

  /// No description provided for @streakLostBody.
  ///
  /// In en, this message translates to:
  /// **'Your best streak is still saved. Ease back in.'**
  String get streakLostBody;

  /// No description provided for @habitDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit?'**
  String get habitDeleteTitle;

  /// No description provided for @habitDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'All its records will be deleted too. The XP you earned stays.'**
  String get habitDeleteNote;

  /// No description provided for @habitDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get habitDeleteConfirm;

  /// No description provided for @markPlus.
  ///
  /// In en, this message translates to:
  /// **'Log {name}'**
  String markPlus(String name);

  /// No description provided for @markMinus.
  ///
  /// In en, this message translates to:
  /// **'Log {name} as missed'**
  String markMinus(String name);

  /// No description provided for @markSlip.
  ///
  /// In en, this message translates to:
  /// **'Log a slip: {name}'**
  String markSlip(String name);

  /// No description provided for @habitsTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s habits'**
  String get habitsTodayTitle;

  /// No description provided for @habitsCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String habitsCount(int done, int total);

  /// No description provided for @habitStreakInfo.
  ///
  /// In en, this message translates to:
  /// **'{type} · streak {count}'**
  String habitStreakInfo(String type, int count);

  /// No description provided for @habitCleanInfo.
  ///
  /// In en, this message translates to:
  /// **'{type} · {count} clean {count, plural, =1{day} other{days}}'**
  String habitCleanInfo(String type, int count);

  /// No description provided for @startSmall.
  ///
  /// In en, this message translates to:
  /// **'Start with one small habit.'**
  String get startSmall;

  /// No description provided for @noOtherTasks.
  ///
  /// In en, this message translates to:
  /// **'No other tasks today.'**
  String get noOtherTasks;

  /// No description provided for @orWord.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orWord;

  /// No description provided for @vowsUnfilled.
  ///
  /// In en, this message translates to:
  /// **'Unfilled vows'**
  String get vowsUnfilled;

  /// No description provided for @vowYesterday.
  ///
  /// In en, this message translates to:
  /// **'Did you keep it yesterday?'**
  String get vowYesterday;

  /// No description provided for @vowsNote.
  ///
  /// In en, this message translates to:
  /// **'Days before yesterday can no longer be filled in.'**
  String get vowsNote;

  /// No description provided for @dontForgetHabits.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget today\'s habits'**
  String get dontForgetHabits;

  /// No description provided for @habitRecapQuestion.
  ///
  /// In en, this message translates to:
  /// **'How were your habits?'**
  String get habitRecapQuestion;

  /// No description provided for @habitRecapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recap of {range}.'**
  String habitRecapSubtitle(String range);

  /// No description provided for @timesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{time} other{times}}'**
  String timesCount(int count);

  /// No description provided for @keptOfDays.
  ///
  /// In en, this message translates to:
  /// **'{kept} of {due} {due, plural, =1{day} other{days}}'**
  String keptOfDays(int kept, int due);

  /// No description provided for @xpOfNext.
  ///
  /// In en, this message translates to:
  /// **'{current} / {needed} XP'**
  String xpOfNext(int current, int needed);

  /// No description provided for @chooseClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get chooseClass;

  /// No description provided for @classAtLevel.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String classAtLevel(int level);

  /// No description provided for @classReady.
  ///
  /// In en, this message translates to:
  /// **'You reached level {level}. Pick the class that suits your habits.'**
  String classReady(int level);

  /// No description provided for @classAnytime.
  ///
  /// In en, this message translates to:
  /// **'You can change your class at any time.'**
  String get classAnytime;

  /// No description provided for @classPreview.
  ///
  /// In en, this message translates to:
  /// **'Each class gives a bonus for one kind of task.'**
  String get classPreview;

  /// No description provided for @classScholar.
  ///
  /// In en, this message translates to:
  /// **'College and study'**
  String get classScholar;

  /// No description provided for @classWarrior.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get classWarrior;

  /// No description provided for @classMonk.
  ///
  /// In en, this message translates to:
  /// **'Health and self'**
  String get classMonk;

  /// No description provided for @classDruid.
  ///
  /// In en, this message translates to:
  /// **'Hobbies and creativity'**
  String get classDruid;

  /// No description provided for @picked.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get picked;

  /// No description provided for @becomeClass.
  ///
  /// In en, this message translates to:
  /// **'Become a {name}'**
  String becomeClass(String name);

  /// No description provided for @currentClass.
  ///
  /// In en, this message translates to:
  /// **'Your current class'**
  String get currentClass;

  /// No description provided for @classChosen.
  ///
  /// In en, this message translates to:
  /// **'You are now a {name}!'**
  String classChosen(String name);

  /// No description provided for @classBonusFor.
  ///
  /// In en, this message translates to:
  /// **'XP for {category} tasks'**
  String classBonusFor(String category);

  /// No description provided for @classBonusExample.
  ///
  /// In en, this message translates to:
  /// **'Hard task: {from} XP becomes {to} XP'**
  String classBonusExample(int from, int to);

  /// No description provided for @classUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked: choose a class'**
  String get classUnlocked;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @categoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{category} other{categories}}'**
  String categoryCount(int count);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeDevice.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get themeDevice;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Same as the theme of your laptop or phone.'**
  String get themeDeviceInfo;

  /// No description provided for @themeLightInfo.
  ///
  /// In en, this message translates to:
  /// **'Light blue and ivory paper.'**
  String get themeLightInfo;

  /// No description provided for @themeDarkInfo.
  ///
  /// In en, this message translates to:
  /// **'Jade green and soft charcoal.'**
  String get themeDarkInfo;

  /// No description provided for @themeInstant.
  ///
  /// In en, this message translates to:
  /// **'Changes as soon as you pick one.'**
  String get themeInstant;

  /// No description provided for @themeThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Only applies to this device.'**
  String get themeThisDevice;

  /// No description provided for @accountAndSync.
  ///
  /// In en, this message translates to:
  /// **'Account and Sync'**
  String get accountAndSync;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutApp;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @recordDays.
  ///
  /// In en, this message translates to:
  /// **'day record'**
  String get recordDays;

  /// No description provided for @xpToLevel.
  ///
  /// In en, this message translates to:
  /// **'XP to level {level}'**
  String xpToLevel(int level);

  /// No description provided for @questsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} more {count, plural, =1{task} other{tasks}} for bonus XP and your flame.'**
  String questsLeft(int count);

  /// No description provided for @questsMet.
  ///
  /// In en, this message translates to:
  /// **'Done! You earned the bonus XP and kept your flame.'**
  String get questsMet;

  /// No description provided for @syncedInfo.
  ///
  /// In en, this message translates to:
  /// **'Your Android and web data match.'**
  String get syncedInfo;

  /// No description provided for @syncedNow.
  ///
  /// In en, this message translates to:
  /// **'Last synced: just now.'**
  String get syncedNow;

  /// No description provided for @syncingInfo.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes are being sent and fetched.'**
  String get syncingInfo;

  /// No description provided for @offlineInfo.
  ///
  /// In en, this message translates to:
  /// **'You can keep going. Changes are sent once you are back online.'**
  String get offlineInfo;

  /// No description provided for @waitingToSend.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get waitingToSend;

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String andMore(int count);

  /// No description provided for @onlyYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this'**
  String get onlyYouTitle;

  /// No description provided for @onlyYouBody.
  ///
  /// In en, this message translates to:
  /// **'Each account is stored separately.'**
  String get onlyYouBody;

  /// No description provided for @unsentTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{change is} other{changes are}} not saved on the server'**
  String unsentTitle(int count);

  /// No description provided for @unsentBody.
  ///
  /// In en, this message translates to:
  /// **'If you sign out now, they will be lost. Connect to the internet first.'**
  String get unsentBody;

  /// No description provided for @kindTask.
  ///
  /// In en, this message translates to:
  /// **'task'**
  String get kindTask;

  /// No description provided for @kindCategory.
  ///
  /// In en, this message translates to:
  /// **'category'**
  String get kindCategory;

  /// No description provided for @kindHabit.
  ///
  /// In en, this message translates to:
  /// **'habit'**
  String get kindHabit;

  /// No description provided for @kindQuestline.
  ///
  /// In en, this message translates to:
  /// **'questline'**
  String get kindQuestline;

  /// No description provided for @changeAdded.
  ///
  /// In en, this message translates to:
  /// **'New {kind}: {name}'**
  String changeAdded(String kind, String name);

  /// No description provided for @changeEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited {kind}: {name}'**
  String changeEdited(String kind, String name);

  /// No description provided for @changeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Deleted a {kind}'**
  String changeRemoved(String kind);

  /// No description provided for @changeDone.
  ///
  /// In en, this message translates to:
  /// **'{name} completed'**
  String changeDone(String name);

  /// No description provided for @changeHabitKept.
  ///
  /// In en, this message translates to:
  /// **'{name} kept'**
  String changeHabitKept(String name);

  /// No description provided for @changeHabitLog.
  ///
  /// In en, this message translates to:
  /// **'Habit log: {name}'**
  String changeHabitLog(String name);

  /// No description provided for @changeHabitCleared.
  ///
  /// In en, this message translates to:
  /// **'Habit log cleared'**
  String get changeHabitCleared;

  /// No description provided for @changeClass.
  ///
  /// In en, this message translates to:
  /// **'Class changed to {name}'**
  String changeClass(String name);

  /// No description provided for @changeReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review bonus'**
  String get changeReview;

  /// No description provided for @changeOther.
  ///
  /// In en, this message translates to:
  /// **'Other change'**
  String get changeOther;

  /// No description provided for @aboutLead.
  ///
  /// In en, this message translates to:
  /// **'Turn your to-do list into an adventure.'**
  String get aboutLead;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your week, finish quests, and watch your character grow every day.'**
  String get aboutBody;

  /// No description provided for @madeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by'**
  String get madeBy;

  /// No description provided for @webVersion.
  ///
  /// In en, this message translates to:
  /// **'Web version'**
  String get webVersion;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Component licences'**
  String get licences;

  /// No description provided for @madeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with Flutter'**
  String get madeWith;

  /// No description provided for @continueOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Continue on the web'**
  String get continueOnWeb;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @copyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get copyAddress;

  /// No description provided for @addressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied.'**
  String get addressCopied;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open a browser. The address is {address}'**
  String openFailed(String address);

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @missedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can\'t hand it in anymore?'**
  String get missedQuestion;

  /// No description provided for @markedMissed.
  ///
  /// In en, this message translates to:
  /// **'Marked as missed'**
  String get markedMissed;

  /// No description provided for @missedSince.
  ///
  /// In en, this message translates to:
  /// **'missed, {date}'**
  String missedSince(String date);

  /// No description provided for @countMissed.
  ///
  /// In en, this message translates to:
  /// **'{count} missed'**
  String countMissed(int count);

  /// No description provided for @missedNote.
  ///
  /// In en, this message translates to:
  /// **'Missed: stays on record, won\'t ask again.'**
  String get missedNote;

  /// No description provided for @nothingWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks left waiting'**
  String get nothingWaitingTitle;

  /// No description provided for @iconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconLabel;

  /// No description provided for @iconTitle.
  ///
  /// In en, this message translates to:
  /// **'Questline icon'**
  String get iconTitle;

  /// No description provided for @iconInfo.
  ///
  /// In en, this message translates to:
  /// **'Shows on every task from this questline.'**
  String get iconInfo;

  /// No description provided for @iconExample.
  ///
  /// In en, this message translates to:
  /// **'Revise chapter 1'**
  String get iconExample;

  /// No description provided for @iconExampleInfo.
  ///
  /// In en, this message translates to:
  /// **'Example on a task card'**
  String get iconExampleInfo;

  /// No description provided for @useIcon.
  ///
  /// In en, this message translates to:
  /// **'Use this icon'**
  String get useIcon;

  /// No description provided for @iconMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get iconMap;

  /// No description provided for @iconBook.
  ///
  /// In en, this message translates to:
  /// **'Open book'**
  String get iconBook;

  /// No description provided for @iconSchool.
  ///
  /// In en, this message translates to:
  /// **'Graduation cap'**
  String get iconSchool;

  /// No description provided for @iconWork.
  ///
  /// In en, this message translates to:
  /// **'Briefcase'**
  String get iconWork;

  /// No description provided for @iconRocket.
  ///
  /// In en, this message translates to:
  /// **'Rocket'**
  String get iconRocket;

  /// No description provided for @iconFlag.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get iconFlag;

  /// No description provided for @iconStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get iconStar;

  /// No description provided for @iconHeart.
  ///
  /// In en, this message translates to:
  /// **'Heart'**
  String get iconHeart;

  /// No description provided for @iconHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get iconHome;

  /// No description provided for @iconCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get iconCode;

  /// No description provided for @iconBrush.
  ///
  /// In en, this message translates to:
  /// **'Brush'**
  String get iconBrush;

  /// No description provided for @iconMusic.
  ///
  /// In en, this message translates to:
  /// **'Music note'**
  String get iconMusic;

  /// No description provided for @iconCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get iconCamera;

  /// No description provided for @iconSend.
  ///
  /// In en, this message translates to:
  /// **'Paper plane'**
  String get iconSend;

  /// No description provided for @iconDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get iconDumbbell;

  /// No description provided for @iconCompass.
  ///
  /// In en, this message translates to:
  /// **'Compass'**
  String get iconCompass;

  /// No description provided for @iconTrophy.
  ///
  /// In en, this message translates to:
  /// **'Trophy'**
  String get iconTrophy;

  /// No description provided for @iconLeaf.
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get iconLeaf;

  /// No description provided for @questlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Questline {name}'**
  String questlineBadge(String name);

  /// No description provided for @fillingNow.
  ///
  /// In en, this message translates to:
  /// **'Filling in'**
  String get fillingNow;

  /// No description provided for @notFilled.
  ///
  /// In en, this message translates to:
  /// **'Not filled yet'**
  String get notFilled;

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoon;

  /// No description provided for @dueSoonShort.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoonShort;

  /// No description provided for @nextUpShort.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextUpShort;

  /// No description provided for @daysLate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day late} other{{count} days late}}'**
  String daysLate(int count);

  /// No description provided for @countNotDone.
  ///
  /// In en, this message translates to:
  /// **'{count} not done'**
  String countNotDone(int count);

  /// No description provided for @fillWhenNear.
  ///
  /// In en, this message translates to:
  /// **'Fill in once the part before is nearly done.'**
  String get fillWhenNear;

  /// No description provided for @percentDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get percentDoneLabel;

  /// No description provided for @dueThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Due this week'**
  String get dueThisWeek;

  /// No description provided for @lateSince.
  ///
  /// In en, this message translates to:
  /// **'overdue, {date}'**
  String lateSince(String date);

  /// No description provided for @pickWhich.
  ///
  /// In en, this message translates to:
  /// **'Which ones do you want to do this week?'**
  String get pickWhich;

  /// No description provided for @pickWhichShort.
  ///
  /// In en, this message translates to:
  /// **'Which ones will you do?'**
  String get pickWhichShort;

  /// No description provided for @lateCount.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String lateCount(int count);

  /// No description provided for @dueWeekCount.
  ///
  /// In en, this message translates to:
  /// **'{count} due this week'**
  String dueWeekCount(int count);

  /// No description provided for @pickUpTo.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {max} focuses. {count} picked.'**
  String pickUpTo(int max, int count);

  /// No description provided for @fromLastWeek.
  ///
  /// In en, this message translates to:
  /// **'from last week'**
  String get fromLastWeek;

  /// No description provided for @focusPicked.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} picked'**
  String focusPicked(int count, int max);

  /// No description provided for @homeLogo.
  ///
  /// In en, this message translates to:
  /// **'Back to the home page'**
  String get homeLogo;

  /// No description provided for @homeFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get homeFeatures;

  /// No description provided for @homeAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get homeAbout;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn your task list\ninto an adventure'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your week, finish your quests,\nand watch your character grow every day.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeStart.
  ///
  /// In en, this message translates to:
  /// **'Start for free'**
  String get homeStart;

  /// No description provided for @homeOneAccount.
  ///
  /// In en, this message translates to:
  /// **'One account for Android and web'**
  String get homeOneAccount;

  /// No description provided for @homeAppPicture.
  ///
  /// In en, this message translates to:
  /// **'The Today page on the web'**
  String get homeAppPicture;

  /// No description provided for @homeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'From planning to levelling up'**
  String get homeSectionTitle;

  /// No description provided for @homeSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Five ways RN Quest Log helps you get your work done.'**
  String get homeSectionSubtitle;

  /// No description provided for @intro1Title.
  ///
  /// In en, this message translates to:
  /// **'Finish what matters'**
  String get intro1Title;

  /// No description provided for @intro1Text.
  ///
  /// In en, this message translates to:
  /// **'Write down your tasks, pick today’s focus,\nthen clear them one by one.'**
  String get intro1Text;

  /// No description provided for @intro2Title.
  ///
  /// In en, this message translates to:
  /// **'Plan your week'**
  String get intro2Title;

  /// No description provided for @intro2Text.
  ///
  /// In en, this message translates to:
  /// **'Not sure where to start?\nWe help you make the plan.'**
  String get intro2Text;

  /// No description provided for @intro3Title.
  ///
  /// In en, this message translates to:
  /// **'Break down big work'**
  String get intro3Title;

  /// No description provided for @intro3Text.
  ///
  /// In en, this message translates to:
  /// **'Turn a big project into small steps\nyou can finish today.'**
  String get intro3Text;

  /// No description provided for @intro4Title.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get intro4Title;

  /// No description provided for @intro4Text.
  ///
  /// In en, this message translates to:
  /// **'Finish tasks and keep your habits,\nand your character grows with you.'**
  String get intro4Text;

  /// No description provided for @intro5Title.
  ///
  /// In en, this message translates to:
  /// **'One account, anywhere'**
  String get intro5Title;

  /// No description provided for @intro5Text.
  ///
  /// In en, this message translates to:
  /// **'Your data syncs between Android and web.\nEach account has its own data.'**
  String get intro5Text;

  /// No description provided for @introFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s focus'**
  String get introFocusTitle;

  /// No description provided for @introFocusLeft.
  ///
  /// In en, this message translates to:
  /// **'1 task to go'**
  String get introFocusLeft;

  /// No description provided for @introTaskReport.
  ///
  /// In en, this message translates to:
  /// **'Send the report'**
  String get introTaskReport;

  /// No description provided for @introTaskBill.
  ///
  /// In en, this message translates to:
  /// **'Pay the internet bill'**
  String get introTaskBill;

  /// No description provided for @introTaskBackground.
  ///
  /// In en, this message translates to:
  /// **'Write the background'**
  String get introTaskBackground;

  /// No description provided for @introTaskGroceries.
  ///
  /// In en, this message translates to:
  /// **'Monthly groceries'**
  String get introTaskGroceries;

  /// No description provided for @introTaskPapers.
  ///
  /// In en, this message translates to:
  /// **'Find 5 papers'**
  String get introTaskPapers;

  /// No description provided for @introThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get introThisWeek;

  /// No description provided for @introThesis.
  ///
  /// In en, this message translates to:
  /// **'Thesis'**
  String get introThesis;

  /// No description provided for @introBigWork.
  ///
  /// In en, this message translates to:
  /// **'Big project'**
  String get introBigWork;

  /// No description provided for @introFlameDays.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get introFlameDays;

  /// No description provided for @introTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get introTraining;

  /// No description provided for @introRecordDays.
  ///
  /// In en, this message translates to:
  /// **'best streak'**
  String get introRecordDays;

  /// No description provided for @introSeparate.
  ///
  /// In en, this message translates to:
  /// **'Separate data per account'**
  String get introSeparate;

  /// No description provided for @homeReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to start your adventure?'**
  String get homeReadyTitle;

  /// No description provided for @homeReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your character, then finish your first quest today.'**
  String get homeReadySubtitle;

  /// No description provided for @homeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get homeHaveAccount;

  /// No description provided for @homeBuiltWith.
  ///
  /// In en, this message translates to:
  /// **'Built with Flutter'**
  String get homeBuiltWith;

  /// No description provided for @homeSource.
  ///
  /// In en, this message translates to:
  /// **'Source code on GitHub'**
  String get homeSource;

  /// No description provided for @introChapter.
  ///
  /// In en, this message translates to:
  /// **'Part {number}'**
  String introChapter(int number);

  /// No description provided for @introTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String introTaskCount(int count);

  /// No description provided for @introOnly.
  ///
  /// In en, this message translates to:
  /// **'Only {name}'**
  String introOnly(String name);

  /// No description provided for @homeMadeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by {name}'**
  String homeMadeBy(String name);

  /// No description provided for @reminderPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderPageTitle;

  /// No description provided for @reminderAsk.
  ///
  /// In en, this message translates to:
  /// **'Want a reminder?'**
  String get reminderAsk;

  /// No description provided for @reminderWhy1.
  ///
  /// In en, this message translates to:
  /// **'So your plan and Daily Quest'**
  String get reminderWhy1;

  /// No description provided for @reminderWhy2.
  ///
  /// In en, this message translates to:
  /// **'don\'t slip by.'**
  String get reminderWhy2;

  /// No description provided for @reminderPlan.
  ///
  /// In en, this message translates to:
  /// **'Morning plan'**
  String get reminderPlan;

  /// No description provided for @reminderDailyAt.
  ///
  /// In en, this message translates to:
  /// **'Every day {time}'**
  String reminderDailyAt(String time);

  /// No description provided for @reminderSundayAt.
  ///
  /// In en, this message translates to:
  /// **'Sundays {time}'**
  String reminderSundayAt(String time);

  /// No description provided for @reminderQuiet.
  ///
  /// In en, this message translates to:
  /// **'Once it\'s done, we won\'t bother you.'**
  String get reminderQuiet;

  /// No description provided for @reminderChangeLater.
  ///
  /// In en, this message translates to:
  /// **'You can change the times in Settings.'**
  String get reminderChangeLater;

  /// No description provided for @reminderEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get reminderEnable;

  /// No description provided for @reminderNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get reminderNotNow;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsOnCount.
  ///
  /// In en, this message translates to:
  /// **'{count} on'**
  String notificationsOnCount(int count);

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationsOff;

  /// No description provided for @reminderDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get reminderDaily;

  /// No description provided for @reminderIfNotDone.
  ///
  /// In en, this message translates to:
  /// **'If not finished'**
  String get reminderIfNotDone;

  /// No description provided for @reminderEverySunday.
  ///
  /// In en, this message translates to:
  /// **'Every Sunday'**
  String get reminderEverySunday;

  /// No description provided for @notificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a time to change it.'**
  String get notificationsHint;

  /// No description provided for @notificationsLocal.
  ///
  /// In en, this message translates to:
  /// **'Applies to this phone only.'**
  String get notificationsLocal;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app.'**
  String get notificationsBlocked;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @changeTimeOf.
  ///
  /// In en, this message translates to:
  /// **'Change the time for {name}'**
  String changeTimeOf(String name);

  /// No description provided for @planReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your day'**
  String get planReminderTitle;

  /// No description provided for @planReminderBody1.
  ///
  /// In en, this message translates to:
  /// **'Skip the last-minute deadline panic.'**
  String get planReminderBody1;

  /// No description provided for @planReminderBody2.
  ///
  /// In en, this message translates to:
  /// **'Finish early and enjoy a free evening.'**
  String get planReminderBody2;

  /// No description provided for @planReminderBody3.
  ///
  /// In en, this message translates to:
  /// **'Skip the \"where do I even start?\" today.'**
  String get planReminderBody3;

  /// No description provided for @questReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Quest not finished yet'**
  String get questReminderTitle;

  /// No description provided for @questReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Finish it before the day ends for a +30 XP bonus.'**
  String get questReminderBody;

  /// No description provided for @reviewReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for your weekly review'**
  String get reviewReminderTitle;

  /// No description provided for @reviewReminderBody1.
  ///
  /// In en, this message translates to:
  /// **'How far did you get this week?'**
  String get reviewReminderBody1;

  /// No description provided for @reviewReminderBody2.
  ///
  /// In en, this message translates to:
  /// **'Which quest are you proudest of this week?'**
  String get reviewReminderBody2;

  /// No description provided for @reviewReminderBody3.
  ///
  /// In en, this message translates to:
  /// **'Curious how many quests you conquered?'**
  String get reviewReminderBody3;

  /// No description provided for @eggBalloonTitle.
  ///
  /// In en, this message translates to:
  /// **'The Lost Map Balloon'**
  String get eggBalloonTitle;

  /// No description provided for @eggBalloonStory.
  ///
  /// In en, this message translates to:
  /// **'A mapmaker dressed in green lost this balloon. As thanks, they give you a title.'**
  String get eggBalloonStory;

  /// No description provided for @eggTitleBadge.
  ///
  /// In en, this message translates to:
  /// **'Title: {name}'**
  String eggTitleBadge(String name);

  /// No description provided for @eggTitleName.
  ///
  /// In en, this message translates to:
  /// **'Friend of Maps'**
  String get eggTitleName;

  /// No description provided for @eggTapClose.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to close'**
  String get eggTapClose;

  /// No description provided for @eggClickClose.
  ///
  /// In en, this message translates to:
  /// **'Click anywhere to close'**
  String get eggClickClose;

  /// No description provided for @introPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String introPage(int page, int count);

  /// No description provided for @welcomeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String welcomeHello(String name);

  /// No description provided for @welcomeHelloPlain.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get welcomeHelloPlain;

  /// No description provided for @welcomeStory.
  ///
  /// In en, this message translates to:
  /// **'You start as a Novice.\nFinish tasks to level up.'**
  String get welcomeStory;

  /// No description provided for @welcomeWhere.
  ///
  /// In en, this message translates to:
  /// **'Where to start?'**
  String get welcomeWhere;

  /// No description provided for @welcomePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan today'**
  String get welcomePlanTitle;

  /// No description provided for @welcomePlanText.
  ///
  /// In en, this message translates to:
  /// **'Write your tasks, then pick your focus.'**
  String get welcomePlanText;

  /// No description provided for @welcomeBoardText.
  ///
  /// In en, this message translates to:
  /// **'No ideas yet? Pick an easy quest.'**
  String get welcomeBoardText;

  /// No description provided for @hintGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get hintGotIt;

  /// No description provided for @hintDailyText.
  ///
  /// In en, this message translates to:
  /// **'Finish 3 tasks today for a 30 XP bonus and to keep your streak going.'**
  String get hintDailyText;

  /// No description provided for @hintDailyProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of 3 tasks'**
  String hintDailyProgress(int done);

  /// No description provided for @hintSwipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Swipe to delete'**
  String get hintSwipeTitle;

  /// No description provided for @hintSwipeText.
  ///
  /// In en, this message translates to:
  /// **'Swipe a task to the left to delete it.'**
  String get hintSwipeText;

  /// No description provided for @hintSwipeBefore.
  ///
  /// In en, this message translates to:
  /// **'Swiped by mistake? Tap '**
  String get hintSwipeBefore;

  /// No description provided for @hintSwipeAfter.
  ///
  /// In en, this message translates to:
  /// **' below.'**
  String get hintSwipeAfter;

  /// No description provided for @hintQuestlineText.
  ///
  /// In en, this message translates to:
  /// **'A set of tasks for one goal.\nThere are two shapes to choose from:'**
  String get hintQuestlineText;

  /// No description provided for @hintStagedInfo.
  ///
  /// In en, this message translates to:
  /// **'For steps in order'**
  String get hintStagedInfo;

  /// No description provided for @hintListInfo.
  ///
  /// In en, this message translates to:
  /// **'For free groups'**
  String get hintListInfo;

  /// No description provided for @hintHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Three kinds of habit'**
  String get hintHabitTitle;

  /// No description provided for @hintHabitText.
  ///
  /// In en, this message translates to:
  /// **'The kind decides which button you press.'**
  String get hintHabitText;

  /// No description provided for @hintHabitTraining.
  ///
  /// In en, this message translates to:
  /// **'Press + when you do it'**
  String get hintHabitTraining;

  /// No description provided for @hintHabitVow.
  ///
  /// In en, this message translates to:
  /// **'+ if you kept it, − if you didn’t'**
  String get hintHabitVow;

  /// No description provided for @hintHabitTemptation.
  ///
  /// In en, this message translates to:
  /// **'Press − when you slip'**
  String get hintHabitTemptation;

  /// No description provided for @hintClassText.
  ///
  /// In en, this message translates to:
  /// **'A 20% XP bonus for tasks in the matching category. You can change it any time.'**
  String get hintClassText;

  /// No description provided for @hintClassTask.
  ///
  /// In en, this message translates to:
  /// **'{category} task, hard'**
  String hintClassTask(String category);

  /// No description provided for @hintMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move a task'**
  String get hintMoveTitle;

  /// No description provided for @hintMovePhone.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a task, then drag it to another day. Drop it on Unscheduled to leave its day open.'**
  String get hintMovePhone;

  /// No description provided for @hintMoveWide.
  ///
  /// In en, this message translates to:
  /// **'Drag a task to another day. Drop it on Unscheduled to leave its day open.'**
  String get hintMoveWide;

  /// No description provided for @hintMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed tasks'**
  String get hintMissedTitle;

  /// No description provided for @hintMissedText.
  ///
  /// In en, this message translates to:
  /// **'Can’t hand it in anymore? Turn on Missed. It stays on record, but stops asking.'**
  String get hintMissedText;

  /// No description provided for @hintMissedExample.
  ///
  /// In en, this message translates to:
  /// **'Lab report'**
  String get hintMissedExample;

  /// No description provided for @hintMissedDue.
  ///
  /// In en, this message translates to:
  /// **'due yesterday'**
  String get hintMissedDue;

  /// No description provided for @hintMissedDone.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get hintMissedDone;

  /// No description provided for @hintMissedFooter.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind? Just turn it off.'**
  String get hintMissedFooter;

  /// No description provided for @hintsRow.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get hintsRow;

  /// No description provided for @hintsReplay.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get hintsReplay;

  /// No description provided for @hintsReplayed.
  ///
  /// In en, this message translates to:
  /// **'The hints will show again.'**
  String get hintsReplayed;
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
