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

  @override
  String get addTask => 'Add task';

  @override
  String get taskTitleLabel => 'Task name';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteTask => 'Delete task';

  @override
  String get refresh => 'Refresh';

  @override
  String get syncSaved => 'All saved';

  @override
  String get accountTitle => 'Account';

  @override
  String get syncing => 'Syncing...';

  @override
  String get offline => 'Offline';

  @override
  String get refreshOffline =>
      'Can\'t reach the server. Your data is still saved on this device.';

  @override
  String get signOutPendingTitle => 'Some changes aren\'t sent yet';

  @override
  String get signOutDiscard => 'Sign out and discard';

  @override
  String offlinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting',
      one: '1 change waiting',
    );
    return 'Offline, $_temp0';
  }

  @override
  String signOutPendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes haven\'t reached the server',
      one: '1 change hasn\'t reached the server',
    );
    return '$_temp0. If you sign out now, they will be lost.';
  }

  @override
  String tasksDone(int done, int total) {
    return '$done of $total';
  }

  @override
  String get categoryStudy => 'Study';

  @override
  String get categoryWork => 'Work';

  @override
  String get categorySelf => 'Self';

  @override
  String get categoryHobby => 'Hobby';

  @override
  String get fieldDay => 'Day';

  @override
  String get fieldPlannedDate => 'Planned day';

  @override
  String get fieldDueDate => 'Due date';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldDifficulty => 'Difficulty';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get dayToday => 'Today';

  @override
  String get dayTomorrow => 'Tomorrow';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get noDay => 'No day';

  @override
  String get thisWeek => 'This week';

  @override
  String get noDueDate => 'No due date';

  @override
  String get noCategory => 'No category';

  @override
  String get noPriority => 'No priority';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get quickAddHint =>
      'Only the title is required. This box stays open after saving.';

  @override
  String get taskDetail => 'Task details';

  @override
  String get subtasksTitle => 'Subtasks';

  @override
  String get detailsTitle => 'Details';

  @override
  String get addSubtask => 'Add a subtask';

  @override
  String get deleteSubtask => 'Delete subtask';

  @override
  String get moveSubtask => 'Reorder';

  @override
  String get notesHint => 'Write a note';

  @override
  String get noNotes => 'None';

  @override
  String get markDone => 'Mark as done';

  @override
  String get save => 'Save';

  @override
  String get allStepsDoneTitle => 'All subtasks are done';

  @override
  String get allStepsDoneBody => 'Mark this task as done too?';

  @override
  String get notYet => 'Not yet';

  @override
  String get done => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get close => 'Close';

  @override
  String taskAdded(String title) {
    return '\"$title\" added.';
  }

  @override
  String taskDeleted(String title) {
    return '\"$title\" deleted.';
  }

  @override
  String get loading => 'Loading';

  @override
  String get loadingButton => 'Loading';

  @override
  String get loadFailedTitle => 'Can\'t load yet';

  @override
  String get loadFailedBody =>
      'Check your internet, then try again. The data on this device is safe.';

  @override
  String get back => 'Back';

  @override
  String get focusTitle => 'Focus';

  @override
  String get focusEmpty => 'Pick up to 3 of today\'s most important tasks.';

  @override
  String get pickFocus => 'Pick focus';

  @override
  String get focusQuestion => 'Which 3 matter most?';

  @override
  String get focusSubtitle => 'Your focus shows at the top of Today.';

  @override
  String focusPicked(int count, int max) {
    return '$count of $max picked';
  }

  @override
  String get todayTasksTitle => 'Today\'s tasks';

  @override
  String get noTasksToday => 'No tasks for today yet.';

  @override
  String get startToday => 'Start the day';

  @override
  String get overdueTitle => 'Overdue';

  @override
  String get otherTasksTitle => 'Other tasks';

  @override
  String doneCount(int count) {
    return 'Done ($count)';
  }

  @override
  String get emptyTodayTitle => 'What is the one most important thing today?';

  @override
  String get emptyTodayHint => 'Write one task...';

  @override
  String get allDoneTitle => 'All done for today';

  @override
  String subtaskCount(int done, int total) {
    return 'Subtasks $done/$total';
  }

  @override
  String dueDay(String day) {
    return 'due $day';
  }

  @override
  String plannedDay(String day) {
    return 'planned $day';
  }

  @override
  String get dayTodayInline => 'today';

  @override
  String get dayTomorrowInline => 'tomorrow';

  @override
  String get dayYesterdayInline => 'yesterday';

  @override
  String get taskDeletedShort => 'Task deleted';

  @override
  String get priorityNone => 'None';

  @override
  String get nextWeek => 'Next week';

  @override
  String get showSubtasks => 'Show subtasks';

  @override
  String get hideSubtasks => 'Hide subtasks';

  @override
  String get tabWeek => 'Week';

  @override
  String get tabQuestline => 'Questline';

  @override
  String get weekFocus => 'This week\'s focus';

  @override
  String get nextWeekFocus => 'Next week\'s focus';

  @override
  String get otherWeekFocus => 'That week\'s focus';

  @override
  String get toThisWeek => 'To this week';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get followingWeek => 'Following week';

  @override
  String focusDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get notPlannedTitle => 'Not planned yet';

  @override
  String get notPlannedBody => 'Pick 1 to 3 focus tasks first.';

  @override
  String get planWeek => 'Plan the Week';

  @override
  String get planThisWeek => 'Plan this week';

  @override
  String get planNextWeek => 'Plan next week';

  @override
  String get review => 'Review';

  @override
  String get reviewLastWeek => 'Review last week';

  @override
  String get reviewWeek => 'Weekly Review';

  @override
  String get noTasksYet => 'No tasks yet';

  @override
  String get noTasksThatDay => 'No tasks';

  @override
  String countDone(int count) {
    return '$count done';
  }

  @override
  String countOpen(int count) {
    return '$count not done';
  }

  @override
  String andOthers(String title, int count) {
    return '$title, and $count more';
  }

  @override
  String get unscheduled => 'Unscheduled';

  @override
  String get unscheduledInline => 'unscheduled';

  @override
  String moreCount(int count) {
    return '+$count more';
  }

  @override
  String get showLess => 'Show less';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get leftoverQuestion => 'Clear up last week';

  @override
  String get leftoverSubtitle =>
      'Decide one by one, so this week starts clean.';

  @override
  String get unfinished => 'Unfinished';

  @override
  String get keepForLater => 'Keep for later';

  @override
  String get deleteChoice => 'Delete';

  @override
  String get keepForLaterNote => 'Keep for later: moves to Unscheduled.';

  @override
  String movedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'moved $count times',
      one: 'moved once',
    );
    return '$_temp0';
  }

  @override
  String get noDueDateInline => 'no due date';

  @override
  String tasksDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks deleted',
      one: '1 task deleted',
    );
    return '$_temp0';
  }

  @override
  String get weekFocusQuestion => 'What must get done?';

  @override
  String get weekFocusSubtitle => 'Pick the 1 to 3 tasks that matter most.';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get writeNewTask => 'Write a new task';

  @override
  String get noTasksToPick => 'No tasks to pick yet. Write one first.';

  @override
  String get spreadQuestion => 'When will you do them?';

  @override
  String get spreadSubtitle => 'Pick a task, then tap its day.';

  @override
  String get putHere => 'Put here';

  @override
  String get allScheduled => 'Every task has a day.';

  @override
  String get savePlan => 'Save plan';

  @override
  String get reviewDoneQuestion => 'Look what you finished';

  @override
  String reviewDoneSubtitle(String range) {
    return 'Week of $range. Good work!';
  }

  @override
  String reviewNoneSubtitle(String range) {
    return 'Week of $range. That\'s fine, start fresh next week.';
  }

  @override
  String get tasksDoneLabel => 'tasks done';

  @override
  String seeMore(int count) {
    return 'See $count more';
  }

  @override
  String get nothingDone =>
      'No tasks finished this week yet. Pick a small one to get going.';

  @override
  String get pendingQuestion => 'What about the rest?';

  @override
  String get pendingSubtitle => 'Keep what still matters, let go of the rest.';

  @override
  String get closingQuestion => 'Another week wrapped up';

  @override
  String get closingSubtitle => 'Ready to plan the next one?';

  @override
  String get reviewFinished => 'Review finished';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }
}
