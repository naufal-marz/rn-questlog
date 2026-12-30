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
  String get signUpSubtitle =>
      'Fill in the details below to start your adventure.';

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
  String get syncing => 'Syncing...';

  @override
  String get offline => 'Offline';

  @override
  String get refreshOffline =>
      'Can\'t reach the server. Your data is still saved on this device.';

  @override
  String get signOutTitle => 'Sign out of your account?';

  @override
  String get signOutBody => 'You need the internet to sign in again.';

  @override
  String get signOutDiscard => 'Sign out anyway and discard';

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
  String get noWeekFocusTitle => 'No focus yet';

  @override
  String get noWeekFocusBody => 'You can pick up to 5.';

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
  String get addFirstTaskBelow => 'Add its first task below.';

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
    return 'Week of $range. That\'s fine, let\'s start fresh.';
  }

  @override
  String get tasksDoneLabel => 'tasks done';

  @override
  String seeMore(int count) {
    return 'See $count more';
  }

  @override
  String get nothingDoneThen => 'No tasks were finished that week.';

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

  @override
  String get questlinesActive => 'In progress';

  @override
  String get shapeStaged => 'Staged';

  @override
  String get shapeList => 'List';

  @override
  String get shapeStagedInfo => 'In order, like the chapters of a thesis.';

  @override
  String get shapeListInfo => 'No order, like assignments per course.';

  @override
  String questTasks(int done, int total) {
    return '$done of $total tasks';
  }

  @override
  String questTasksDone(int done, int total) {
    return '$done of $total tasks done';
  }

  @override
  String countOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String sectionsFinished(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get nextUp => 'Next:';

  @override
  String get nearestDue => 'Due soon:';

  @override
  String get nextStepTitle => 'Next step';

  @override
  String get newQuestline => 'New Questline';

  @override
  String get createQuestline => 'Create questline';

  @override
  String get questlineEmptyTitle => 'Got something big to do?';

  @override
  String get questlineEmptyBody =>
      'Break it into small steps inside one questline, such as \"Thesis\" or \"Final exams\".';

  @override
  String get goalQuestion => 'What is the end result?';

  @override
  String get goalSubtitle =>
      'Write it as if it\'s done, so the direction is clear.';

  @override
  String get questlineName => 'Questline name';

  @override
  String get questlineNameHint => 'For example: Thesis';

  @override
  String get goalLabel => 'End result';

  @override
  String get goalHint => 'Optional';

  @override
  String get goalExample => 'Example: all final assignments handed in';

  @override
  String get shapeTitle => 'Shape';

  @override
  String get pickOne => 'Pick one';

  @override
  String get dueQuestion => 'When is it due?';

  @override
  String get dueSubtitle => 'Leave it empty if you don\'t know yet.';

  @override
  String weeksLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks to go',
      one: '1 week to go',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to go',
      one: '1 day to go',
    );
    return '$_temp0';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get followingMonth => 'Next month';

  @override
  String get pickDayTitle => 'Pick a day';

  @override
  String get pickDueTitle => 'Pick a due date';

  @override
  String get useThisDate => 'Use this date';

  @override
  String get thisFriday => 'This Friday';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get noFocusThatWeek => 'No focus that week';

  @override
  String get questCardTitle => 'Daily Quest complete!';

  @override
  String questCardStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Your flame is now $_temp0.';
  }

  @override
  String get milestoneQuestion => 'What are the big parts?';

  @override
  String get milestoneSubtitle =>
      'Write 2 to 5 milestones, starting with the first.';

  @override
  String get milestone => 'Milestone';

  @override
  String get addMilestoneHere => 'Write another milestone';

  @override
  String get firstMilestoneHere => 'Write the first milestone';

  @override
  String get milestoneTipTitle => 'What is a milestone?';

  @override
  String get milestoneTip =>
      'A big stage with a result you can see, such as one chapter handed in.';

  @override
  String get groupQuestion => 'How do you want to group it?';

  @override
  String get groupSubtitle => 'There\'s no order, so you can start anywhere.';

  @override
  String get group => 'Group';

  @override
  String groupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String get addGroupHere => 'Write another group';

  @override
  String get firstGroupHere => 'Write the first group';

  @override
  String get groupTipTitle => 'Example groups';

  @override
  String get groupTip =>
      'Courses during finals, or rooms when cleaning the house.';

  @override
  String get firstTasksQuestion => 'What is the first step?';

  @override
  String get firstTasksSubtitle => 'Write small tasks you can finish in a day.';

  @override
  String get groupTasksQuestion => 'What are the tasks?';

  @override
  String get groupTasksSubtitle =>
      'Write the tasks and due dates, one group at a time.';

  @override
  String countTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get addNextTask => 'Write the next task';

  @override
  String removeItem(String name) {
    return 'Remove $name';
  }

  @override
  String moveItem(String name) {
    return 'Reorder $name';
  }

  @override
  String get discardTitle => 'Discard this draft?';

  @override
  String get discardBody => 'The unfinished questline won\'t be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String goalLine(String goal) {
    return 'End result: $goal';
  }

  @override
  String sendToWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count tasks to this week',
      one: 'Send 1 task to this week',
    );
    return '$_temp0';
  }

  @override
  String sentToWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks added to Not scheduled in Weekly.',
      one: '1 task added to Not scheduled in Weekly.',
    );
    return '$_temp0';
  }

  @override
  String milestoneDone(String name) {
    return '$name is done!';
  }

  @override
  String fillNext(String name) {
    return 'Now add tasks for $name.';
  }

  @override
  String fillFirst(String name) {
    return 'Start with the first task for $name.';
  }

  @override
  String get addTaskHere => 'Add task';

  @override
  String get addMilestone => 'Add milestone';

  @override
  String get addGroup => 'Add group';

  @override
  String get allTasksDoneTitle => 'All tasks are done';

  @override
  String get allTasksDoneBody =>
      'Is this questline complete? If something is missing, add it below.';

  @override
  String get markQuestlineDone => 'Mark as done';

  @override
  String get reopen => 'Reopen';

  @override
  String get edit => 'Edit';

  @override
  String get editQuestline => 'Edit questline';

  @override
  String get questlineMenu => 'Questline menu';

  @override
  String sectionMenu(String name) {
    return 'Menu for $name';
  }

  @override
  String get rename => 'Rename';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String deleteName(String name) {
    return 'Delete $name';
  }

  @override
  String deleteWithTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and the $count tasks inside?',
      one: 'and the task inside?',
    );
    return '$_temp0';
  }

  @override
  String get deleteEmpty => 'There are no tasks inside.';

  @override
  String get deleteKeepsXp =>
      'You keep the XP you earned, and your level stays.';

  @override
  String deleteTasksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count tasks',
      one: 'Delete 1 task',
    );
    return '$_temp0';
  }

  @override
  String get withoutSection => 'Other tasks';

  @override
  String get openQuestline => 'Open questline';

  @override
  String get noQuestline => 'No questline';

  @override
  String get questlineChoose => 'Choose';

  @override
  String get sectionPick => 'Which part does it go in?';

  @override
  String get deleteQuestlineOnly => 'Delete questline';

  @override
  String get deleteSectionOnly => 'Delete';

  @override
  String get questlineDoneInfo => 'Questline done';

  @override
  String get savedChanges => 'Save changes';

  @override
  String get planToday => 'Plan Today';

  @override
  String get yesterdayQuestion => 'Clear up yesterday';

  @override
  String get yesterdaySubtitle =>
      'Decide on what\'s unfinished, so nothing slips through.';

  @override
  String get unfinishedTasks => 'Unfinished tasks';

  @override
  String get moveDay => 'Another day';

  @override
  String get moveDayTitle => 'Move to which day?';

  @override
  String get undecidedNote => 'Undecided tasks stay in Overdue.';

  @override
  String get todayQuestion => 'What will you do today?';

  @override
  String get todaySubtitle =>
      'Pick just enough. The rest stays safe in the week plan.';

  @override
  String get fromWeekPlan => 'From this week\'s plan';

  @override
  String get dueSoonTitle => 'Due soon';

  @override
  String pickedOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String get nothingToPick =>
      'Nothing to pick yet. Write the one thing that matters most today.';

  @override
  String get addNewTask => 'Add a new task';

  @override
  String tasksForToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks for today',
      one: '1 task for today',
    );
    return '$_temp0';
  }

  @override
  String get planWeekFirst => 'Plan the week first';

  @override
  String get reviewReadyTitle => 'Your weekly review is ready!';

  @override
  String get reviewReadyBody => 'See how you did this week.';

  @override
  String get reviewNowOrLater => 'Now or later tonight.';

  @override
  String get newWeekStarts => 'A new week begins!';

  @override
  String lastWeekDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return 'You finished $_temp0 last week.';
  }

  @override
  String lastWeekLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks are',
      one: '1 task is',
    );
    return '$_temp0 still open from last week.';
  }

  @override
  String lastWeekDoneLeft(int done, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done tasks',
      one: '1 task',
    );
    String _temp1 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left are',
      one: '1 is',
    );
    return 'You finished $_temp0 last week, and $_temp1 still open.';
  }

  @override
  String lastWeekClear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Clear them first, so they don\'t pile up.',
      one: 'Clear it first, so it doesn\'t pile up.',
    );
    return '$_temp0';
  }

  @override
  String get lastWeekLook =>
      'Look back at last week before you start this one.';

  @override
  String get newWeekFocus =>
      'Pick this week\'s focus first, so you know what to do each day.';

  @override
  String get startReview => 'Start review';

  @override
  String get straightToToday => 'Not now, go to today';

  @override
  String get planShort => 'Plan';

  @override
  String get lastWeekShort => 'last week';

  @override
  String get thisWeekShort => 'this week';

  @override
  String get todayShort => 'today';

  @override
  String get xpCapReached => 'today\'s XP limit reached';

  @override
  String get streakDays => 'day streak';

  @override
  String get dailyQuest => 'Daily Quest';

  @override
  String get levelWord => 'Level';

  @override
  String get levelUpTitle => 'Level up!';

  @override
  String get levelUpBodyPlain => 'Your hard work paid off.';

  @override
  String levelUpBody(String name) {
    return 'Your hard work paid off, $name.';
  }

  @override
  String get xpEarnedLabel => 'XP earned';

  @override
  String get hideInvite => 'Hide this invitation';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search tasks';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get filterTitle => 'Filters';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAll => 'All';

  @override
  String get statusOpen => 'Not done';

  @override
  String get statusDone => 'Done';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearRecent => 'Clear';

  @override
  String get searchIntro =>
      'Type part of a task name, or use the filters above.';

  @override
  String get searchIntroWide =>
      'Type part of a task name, or use the filters beside.';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get nothingFoundInfo => 'Try another word, or loosen the filters.';

  @override
  String get infoDue => 'due';

  @override
  String infoDone(String day) {
    return 'done $day';
  }

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesIntro =>
      'Tasks in your class\'s categories earn 20% bonus XP.';

  @override
  String get defaultCategories => 'Built in';

  @override
  String get ownCategories => 'Your own';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get defaultCategoriesNote => 'Built-in categories can\'t be deleted.';

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryNameHint => 'For example: Volunteering';

  @override
  String get categoryClass => 'Matching class';

  @override
  String classLabel(String name) {
    return '$name class';
  }

  @override
  String categoryMoves(String category) {
    return 'Everything in it moves to $category. No tasks are deleted.';
  }

  @override
  String get categoryDeleteAsk =>
      'This category will be gone from all your devices.';

  @override
  String get manageCategories => 'Manage categories';

  @override
  String get collapseMenu => 'Collapse menu';

  @override
  String get expandMenu => 'Expand menu';

  @override
  String get prepPack => 'Prep Pack';

  @override
  String get dragHint => 'Drag to one of the days';

  @override
  String moreTasks(int x) {
    String _temp0 = intl.Intl.pluralLogic(
      x,
      locale: localeName,
      other: '$x more tasks',
      one: '1 more task',
    );
    return '$_temp0';
  }

  @override
  String get spreadSubtitleWide =>
      'Drag a task to its day, or click a task and then its day.';

  @override
  String get questBoard => 'Quest Board';

  @override
  String get questBoardFrom => 'Pick from the Quest Board';

  @override
  String get dailyPack => 'Daily pack';

  @override
  String get yourQuests => 'Your quests';

  @override
  String questsPicked(int x) {
    return '$x quests picked';
  }

  @override
  String get questsGoToday => 'They go into today\'s tasks.';

  @override
  String get noQuestPicked => 'No quests picked yet.';

  @override
  String takeQuests(int x) {
    return 'Take $x quests';
  }

  @override
  String get rewardIfDone => 'Reward if you finish them all';

  @override
  String xpReward(int x) {
    return '+$x XP';
  }

  @override
  String xpAmount(int x) {
    return '$x XP';
  }

  @override
  String get startDay => 'Start';

  @override
  String get startWhich => 'Which day to start?';

  @override
  String get change => 'Change';

  @override
  String spreadOver(int x) {
    return 'Spread over $x days';
  }

  @override
  String questCount(int x) {
    return '$x quests';
  }

  @override
  String addQuests(int x) {
    return 'Add $x quests';
  }

  @override
  String get uncheckHint => 'Uncheck the quests you don\'t need.';

  @override
  String questsAdded(int x) {
    return '$x quests added';
  }

  @override
  String get packLight => 'Light Quests';

  @override
  String get packStudy => 'Study Buddy';

  @override
  String get packHome => 'Tidy Home';

  @override
  String get packExam => 'Exam Week';

  @override
  String get packDeadline => 'Deadline Week';

  @override
  String get packWeekend => 'Weekend';

  @override
  String get questDesk => 'Tidy your desk for 10 minutes';

  @override
  String get questWalk => 'Walk for 15 minutes';

  @override
  String get questRead => 'Read 5 pages';

  @override
  String get questReply => 'Reply to waiting messages';

  @override
  String get questClothes => 'Lay out tomorrow\'s clothes';

  @override
  String get questIdea => 'Write down one idea';

  @override
  String get questNotes => 'Reread your class notes';

  @override
  String get questFocus25 => 'Study with focus for 25 minutes';

  @override
  String get questSummary => 'Write a one-page summary';

  @override
  String get questPractice => 'Do 5 practice questions';

  @override
  String get questMaterials => 'Organise your class files';

  @override
  String get questAsk => 'Note one thing you don\'t get yet';

  @override
  String get questBed => 'Make your bed';

  @override
  String get questDishes => 'Wash the dishes';

  @override
  String get questSweep => 'Sweep one room';

  @override
  String get questTrash => 'Take out the trash';

  @override
  String get questFold => 'Fold clean clothes';

  @override
  String get questFridge => 'Check the fridge';

  @override
  String get prepCollect => 'Collect your class notes';

  @override
  String get prepSummarise => 'Summarise each chapter';

  @override
  String get prepExercises => 'Do practice questions';

  @override
  String get prepRepeat => 'Go over the hard parts';

  @override
  String get prepTools => 'Prepare your exam kit';

  @override
  String get prepSplit => 'Split the work into small parts';

  @override
  String get prepHardest => 'Do the hardest part';

  @override
  String get prepContinue => 'Continue with the next part';

  @override
  String get prepCheck => 'Check and improve the result';

  @override
  String get prepSubmit => 'Submit the final result';

  @override
  String get prepLaundry => 'Do the week\'s laundry';

  @override
  String get prepRoom => 'Clean your room';

  @override
  String get prepShopping => 'Shop for next week';

  @override
  String get prepBag => 'Pack your bag for Monday';

  @override
  String firstReview(String date) {
    return 'Your first review is on $date';
  }

  @override
  String get reviewStillCounting => 'Tasks you finish by tonight still count.';

  @override
  String lastWeekResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks done',
      one: '1 task done',
    );
    return 'Last week: $_temp0';
  }

  @override
  String get saveTask => 'Save task';

  @override
  String get dropUnscheduled => 'Drop here if the day is not decided yet';

  @override
  String get showDayTasks => 'Show today\'s tasks';

  @override
  String get addHabit => 'Add habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get saveHabit => 'Save habit';

  @override
  String get habitDetail => 'Habit details';

  @override
  String get habitMenu => 'Habit menu';

  @override
  String get habitTraining => 'Training';

  @override
  String get habitVow => 'Vow';

  @override
  String get habitTemptation => 'Temptation';

  @override
  String get habitTrainingInfo => 'A habit you want to do more often.';

  @override
  String get habitVowInfo => 'A promise you keep on schedule.';

  @override
  String get habitTemptationInfo => 'A habit you want to cut down.';

  @override
  String get habitTrainingHint => 'Tap + when you do it';

  @override
  String get habitVowHint => 'Tap + or − when it is due';

  @override
  String get habitTemptationHint => 'Tap − if you slip';

  @override
  String habitsToday(int done, int total) {
    return '$done of $total habits today';
  }

  @override
  String get habitsNoneToday => 'Nothing to log today';

  @override
  String habitsLeft(int count) {
    return '$count to go.';
  }

  @override
  String get habitsAllDone => 'All of today’s habits are done!';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String longestStreakOf(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Longest streak: $name, $count $_temp0';
  }

  @override
  String longestStreakTimesOf(String name, int count) {
    return 'Longest streak: $name, $count in a row';
  }

  @override
  String get noStreakYet => 'No streak yet. Start with one day.';

  @override
  String get habitSummary => 'Summary';

  @override
  String get allHabitsDone => 'All habits done that day';

  @override
  String get streakWord => 'streak';

  @override
  String get cleanDays => 'clean days';

  @override
  String get daysInRow => 'days in a row';

  @override
  String get timesInRow => 'in a row';

  @override
  String bestDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'Best: $count $_temp0';
  }

  @override
  String bestTimes(int count) {
    return 'Best: $count in a row';
  }

  @override
  String get fillYesterday => 'Fill in yesterday';

  @override
  String nextHabitDay(String day) {
    return 'Next: $day';
  }

  @override
  String get noHabits => 'No habits yet';

  @override
  String get noHabitsPhone => 'Pick an example below or tap +.';

  @override
  String get noHabitsWide => 'Pick an example on the side or make your own.';

  @override
  String get habitExamples => 'Examples to start with';

  @override
  String get exampleReading => 'Reading';

  @override
  String get exampleMedicine => 'Take medicine';

  @override
  String get exampleLateNight => 'Staying up late';

  @override
  String get iconAndName => 'Icon and name';

  @override
  String get habitName => 'Habit name';

  @override
  String get pickIcon => 'Choose an icon';

  @override
  String get fieldType => 'Type';

  @override
  String get typeLocked =>
      'The type can’t be changed after the habit is created.';

  @override
  String inClass(String category, String questClass) {
    return '$category belongs to the $questClass class.';
  }

  @override
  String get fieldSchedule => 'Schedule';

  @override
  String get everyDay => 'Every day';

  @override
  String get certainDays => 'Certain days';

  @override
  String get scheduleNote => 'Days off schedule don’t break your streak.';

  @override
  String scheduleStreakDrop(int count, int goal) {
    return 'With this schedule, your streak of $count becomes $goal.';
  }

  @override
  String toNextBonus(int count, int xp, int goal) {
    return '$count more to the $xp XP bonus at streak $goal';
  }

  @override
  String get allBonuses => 'You’ve earned every bonus on this streak.';

  @override
  String get markKept => 'Done';

  @override
  String get markClean => 'Clean';

  @override
  String get markMissed => 'Mark as missed';

  @override
  String get markSlipped => 'Slipped';

  @override
  String get markPending => 'Not filled in';

  @override
  String get yesterdayUnfilled => 'Yesterday isn’t filled in';

  @override
  String get yesterdayFilled => 'Yesterday is filled in';

  @override
  String get yesterdayClean => 'Yesterday counts as clean';

  @override
  String get yesterdayNote => 'You can fill it in until tonight.';

  @override
  String get yesterdayFilledNote => 'You can change it until tonight.';

  @override
  String get yesterdayCleanNote => 'Tap − if you slipped.';

  @override
  String get comebackTitle => 'Back on track, well done!';

  @override
  String get comebackBody => 'It broke before, and now it’s going again.';

  @override
  String get streakLostTitle => 'That’s okay';

  @override
  String get streakLostBody => 'Your best streak is still saved. Ease back in.';

  @override
  String get habitDeleteTitle => 'Delete this habit?';

  @override
  String get habitDeleteNote =>
      'All its records will be deleted too. The XP you earned stays.';

  @override
  String get habitDeleteConfirm => 'Delete habit';

  @override
  String markPlus(String name) {
    return 'Log $name';
  }

  @override
  String markMinus(String name) {
    return 'Log $name as missed';
  }

  @override
  String markSlip(String name) {
    return 'Log a slip: $name';
  }

  @override
  String get habitsTodayTitle => 'Today\'s habits';

  @override
  String habitsCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String habitStreakInfo(String type, int count) {
    return '$type · streak $count';
  }

  @override
  String habitCleanInfo(String type, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$type · $count clean $_temp0';
  }

  @override
  String get startSmall => 'Start with one small habit.';

  @override
  String get noOtherTasks => 'No other tasks today.';

  @override
  String get orWord => 'or';

  @override
  String get vowsUnfilled => 'Unfilled vows';

  @override
  String get vowYesterday => 'Did you keep it yesterday?';

  @override
  String get vowsNote => 'Days before yesterday can no longer be filled in.';

  @override
  String get dontForgetHabits => 'Don\'t forget today\'s habits';

  @override
  String get habitRecapQuestion => 'How were your habits?';

  @override
  String habitRecapSubtitle(String range) {
    return 'Recap of $range.';
  }

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'times',
      one: 'time',
    );
    return '$count $_temp0';
  }

  @override
  String keptOfDays(int kept, int due) {
    String _temp0 = intl.Intl.pluralLogic(
      due,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$kept of $due $_temp0';
  }

  @override
  String xpOfNext(int current, int needed) {
    return '$current / $needed XP';
  }

  @override
  String get chooseClass => 'Choose a class';

  @override
  String classAtLevel(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String classReady(int level) {
    return 'You reached level $level. Pick the class that suits your habits.';
  }

  @override
  String get classAnytime => 'You can change your class at any time.';

  @override
  String get classPreview => 'Each class gives a bonus for one kind of task.';

  @override
  String get classScholar => 'College and study';

  @override
  String get classWarrior => 'Work';

  @override
  String get classMonk => 'Health and self';

  @override
  String get classDruid => 'Hobbies and creativity';

  @override
  String get picked => 'Selected';

  @override
  String becomeClass(String name) {
    return 'Become a $name';
  }

  @override
  String get currentClass => 'Your current class';

  @override
  String classChosen(String name) {
    return 'You are now a $name!';
  }

  @override
  String classBonusFor(String category) {
    return 'XP for $category tasks';
  }

  @override
  String classBonusExample(int from, int to) {
    return 'Hard task: $from XP becomes $to XP';
  }

  @override
  String get classUnlocked => 'Unlocked: choose a class';

  @override
  String get settings => 'Settings';

  @override
  String categoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'categories',
      one: 'category',
    );
    return '$count $_temp0';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get themeDevice => 'Match device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeDeviceInfo => 'Same as the theme of your laptop or phone.';

  @override
  String get themeLightInfo => 'Light blue and ivory paper.';

  @override
  String get themeDarkInfo => 'Jade green and soft charcoal.';

  @override
  String get themeInstant => 'Changes as soon as you pick one.';

  @override
  String get themeThisDevice => 'Only applies to this device.';

  @override
  String get accountAndSync => 'Account and Sync';

  @override
  String get aboutApp => 'About';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get recordDays => 'day record';

  @override
  String xpToLevel(int level) {
    return 'XP to level $level';
  }

  @override
  String questsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tasks',
      one: 'task',
    );
    return '$count more $_temp0 for bonus XP and your flame.';
  }

  @override
  String get questsMet => 'Done! You earned the bonus XP and kept your flame.';

  @override
  String get syncedInfo => 'Your Android and web data match.';

  @override
  String get syncedNow => 'Last synced: just now.';

  @override
  String get syncingInfo => 'Your latest changes are being sent and fetched.';

  @override
  String get offlineInfo =>
      'You can keep going. Changes are sent once you are back online.';

  @override
  String get waitingToSend => 'Waiting to be sent';

  @override
  String andMore(int count) {
    return 'and $count more';
  }

  @override
  String get onlyYouTitle => 'Only you can see this';

  @override
  String get onlyYouBody => 'Each account is stored separately.';

  @override
  String unsentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'changes are',
      one: 'change is',
    );
    return '$count $_temp0 not saved on the server';
  }

  @override
  String get unsentBody =>
      'If you sign out now, they will be lost. Connect to the internet first.';

  @override
  String get kindTask => 'task';

  @override
  String get kindCategory => 'category';

  @override
  String get kindHabit => 'habit';

  @override
  String get kindQuestline => 'questline';

  @override
  String changeAdded(String kind, String name) {
    return 'New $kind: $name';
  }

  @override
  String changeEdited(String kind, String name) {
    return 'Edited $kind: $name';
  }

  @override
  String changeRemoved(String kind) {
    return 'Deleted a $kind';
  }

  @override
  String changeDone(String name) {
    return '$name completed';
  }

  @override
  String changeHabitKept(String name) {
    return '$name kept';
  }

  @override
  String changeHabitLog(String name) {
    return 'Habit log: $name';
  }

  @override
  String get changeHabitCleared => 'Habit log cleared';

  @override
  String changeClass(String name) {
    return 'Class changed to $name';
  }

  @override
  String get changeReview => 'Weekly review bonus';

  @override
  String get changeOther => 'Other change';

  @override
  String get aboutLead => 'Turn your to-do list into an adventure.';

  @override
  String get aboutBody =>
      'Plan your week, finish quests, and watch your character grow every day.';

  @override
  String get madeBy => 'Made by';

  @override
  String get webVersion => 'Web version';

  @override
  String get sourceCode => 'Source code';

  @override
  String get licences => 'Component licences';

  @override
  String get madeWith => 'Made with Flutter';

  @override
  String get continueOnWeb => 'Continue on the web';

  @override
  String get open => 'Open';

  @override
  String get copyAddress => 'Copy address';

  @override
  String get addressCopied => 'Address copied.';

  @override
  String openFailed(String address) {
    return 'Could not open a browser. The address is $address';
  }

  @override
  String get missed => 'Missed';

  @override
  String get missedQuestion => 'Can\'t hand it in anymore?';

  @override
  String get markedMissed => 'Marked as missed';

  @override
  String missedSince(String date) {
    return 'missed, $date';
  }

  @override
  String countMissed(int count) {
    return '$count missed';
  }

  @override
  String get missedNote => 'Missed: stays on record, won\'t ask again.';

  @override
  String get nothingWaitingTitle => 'No tasks left waiting';

  @override
  String get iconLabel => 'Icon';

  @override
  String get iconTitle => 'Questline icon';

  @override
  String get iconInfo => 'Shows on every task from this questline.';

  @override
  String get iconExample => 'Revise chapter 1';

  @override
  String get iconExampleInfo => 'Example on a task card';

  @override
  String get useIcon => 'Use this icon';

  @override
  String get iconMap => 'Map';

  @override
  String get iconBook => 'Open book';

  @override
  String get iconSchool => 'Graduation cap';

  @override
  String get iconWork => 'Briefcase';

  @override
  String get iconRocket => 'Rocket';

  @override
  String get iconFlag => 'Flag';

  @override
  String get iconStar => 'Star';

  @override
  String get iconHeart => 'Heart';

  @override
  String get iconHome => 'Home';

  @override
  String get iconCode => 'Code';

  @override
  String get iconBrush => 'Brush';

  @override
  String get iconMusic => 'Music note';

  @override
  String get iconCamera => 'Camera';

  @override
  String get iconSend => 'Paper plane';

  @override
  String get iconDumbbell => 'Dumbbell';

  @override
  String get iconCompass => 'Compass';

  @override
  String get iconTrophy => 'Trophy';

  @override
  String get iconLeaf => 'Leaf';

  @override
  String questlineBadge(String name) {
    return 'Questline $name';
  }

  @override
  String get fillingNow => 'Filling in';

  @override
  String get notFilled => 'Not filled yet';

  @override
  String get dueSoon => 'Due soon';

  @override
  String get dueSoonShort => 'Due soon';

  @override
  String get nextUpShort => 'Next';

  @override
  String daysLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String countNotDone(int count) {
    return '$count not done';
  }

  @override
  String get fillWhenNear => 'Fill in once the part before is nearly done.';

  @override
  String get percentDoneLabel => 'done';

  @override
  String get dueThisWeek => 'Due this week';

  @override
  String lateSince(String date) {
    return 'overdue, $date';
  }

  @override
  String get pickWhich => 'Which ones do you want to do this week?';

  @override
  String get pickWhichShort => 'Which ones will you do?';

  @override
  String lateCount(int count) {
    return '$count overdue';
  }

  @override
  String dueWeekCount(int count) {
    return '$count due this week';
  }

  @override
  String pickUpTo(int max, int count) {
    return 'Pick up to $max focuses. $count picked.';
  }

  @override
  String get fromLastWeek => 'from last week';

  @override
  String focusPicked(int count, int max) {
    return '$count of $max picked';
  }

  @override
  String get homeLogo => 'Back to the home page';

  @override
  String get homeFeatures => 'Features';

  @override
  String get homeAbout => 'About';

  @override
  String get homeHeroTitle => 'Turn your task list\ninto an adventure';

  @override
  String get homeHeroSubtitle =>
      'Plan your week, finish your quests,\nand watch your character grow every day.';

  @override
  String get homeStart => 'Start for free';

  @override
  String get homeOneAccount => 'One account for Android and web';

  @override
  String get homeAppPicture => 'The Today page on the web';

  @override
  String get homeSectionTitle => 'From planning to levelling up';

  @override
  String get homeSectionSubtitle =>
      'Five ways RN Quest Log helps you get your work done.';

  @override
  String get intro1Title => 'Finish what matters';

  @override
  String get intro1Text =>
      'Write down your tasks, pick today’s focus,\nthen clear them one by one.';

  @override
  String get intro2Title => 'Plan your week';

  @override
  String get intro2Text =>
      'Not sure where to start?\nWe help you make the plan.';

  @override
  String get intro3Title => 'Break down big work';

  @override
  String get intro3Text =>
      'Turn a big project into small steps\nyou can finish today.';

  @override
  String get intro4Title => 'Level up';

  @override
  String get intro4Text =>
      'Finish tasks and keep your habits,\nand your character grows with you.';

  @override
  String get intro5Title => 'One account, anywhere';

  @override
  String get intro5Text =>
      'Your data syncs between Android and web.\nEach account has its own data.';

  @override
  String get introFocusTitle => 'Today’s focus';

  @override
  String get introFocusLeft => '1 task to go';

  @override
  String get introTaskReport => 'Send the report';

  @override
  String get introTaskBill => 'Pay the internet bill';

  @override
  String get introTaskBackground => 'Write the background';

  @override
  String get introTaskGroceries => 'Monthly groceries';

  @override
  String get introTaskPapers => 'Find 5 papers';

  @override
  String get introThisWeek => 'This week';

  @override
  String get introThesis => 'Thesis';

  @override
  String get introBigWork => 'Big project';

  @override
  String get introFlameDays => 'day streak';

  @override
  String get introTraining => 'Training';

  @override
  String get introRecordDays => 'best streak';

  @override
  String get introSeparate => 'Separate data per account';

  @override
  String get homeReadyTitle => 'Ready to start your adventure?';

  @override
  String get homeReadySubtitle =>
      'Create your character, then finish your first quest today.';

  @override
  String get homeHaveAccount => 'Already have an account?';

  @override
  String get homeBuiltWith => 'Built with Flutter';

  @override
  String get homeSource => 'Source code on GitHub';

  @override
  String introChapter(int number) {
    return 'Part $number';
  }

  @override
  String introTaskCount(int count) {
    return '$count tasks';
  }

  @override
  String introOnly(String name) {
    return 'Only $name';
  }

  @override
  String homeMadeBy(String name) {
    return 'Made by $name';
  }

  @override
  String get reminderPageTitle => 'Reminders';

  @override
  String get reminderAsk => 'Want a reminder?';

  @override
  String get reminderWhy1 => 'So your plan and Daily Quest';

  @override
  String get reminderWhy2 => 'don\'t slip by.';

  @override
  String get reminderPlan => 'Morning plan';

  @override
  String reminderDailyAt(String time) {
    return 'Every day $time';
  }

  @override
  String reminderSundayAt(String time) {
    return 'Sundays $time';
  }

  @override
  String get reminderQuiet => 'Once it\'s done, we won\'t bother you.';

  @override
  String get reminderChangeLater => 'You can change the times in Settings.';

  @override
  String get reminderEnable => 'Turn on reminders';

  @override
  String get reminderNotNow => 'Not now';

  @override
  String get notifications => 'Notifications';

  @override
  String notificationsOnCount(int count) {
    return '$count on';
  }

  @override
  String get notificationsOff => 'Off';

  @override
  String get reminderDaily => 'Every day';

  @override
  String get reminderIfNotDone => 'If not finished';

  @override
  String get reminderEverySunday => 'Every Sunday';

  @override
  String get notificationsHint => 'Tap a time to change it.';

  @override
  String get notificationsLocal => 'Applies to this phone only.';

  @override
  String get notificationsBlocked => 'Notifications are off for this app.';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String changeTimeOf(String name) {
    return 'Change the time for $name';
  }

  @override
  String get planReminderTitle => 'Plan your day';

  @override
  String get planReminderBody1 => 'Skip the last-minute deadline panic.';

  @override
  String get planReminderBody2 => 'Finish early and enjoy a free evening.';

  @override
  String get planReminderBody3 => 'Skip the \"where do I even start?\" today.';

  @override
  String get questReminderTitle => 'Daily Quest not finished yet';

  @override
  String get questReminderBody =>
      'Finish it before the day ends for a +30 XP bonus.';

  @override
  String get reviewReminderTitle => 'Time for your weekly review';

  @override
  String get reviewReminderBody1 => 'How far did you get this week?';

  @override
  String get reviewReminderBody2 =>
      'Which quest are you proudest of this week?';

  @override
  String get reviewReminderBody3 => 'Curious how many quests you conquered?';

  @override
  String get eggBalloonTitle => 'The Lost Map Balloon';

  @override
  String get eggBalloonStory =>
      'A mapmaker dressed in green lost this balloon. As thanks, they give you a title.';

  @override
  String eggTitleBadge(String name) {
    return 'Title: $name';
  }

  @override
  String get eggTitleName => 'Friend of Maps';

  @override
  String get eggTapClose => 'Tap anywhere to close';

  @override
  String get eggClickClose => 'Click anywhere to close';

  @override
  String introPage(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String welcomeHello(String name) {
    return 'Hello, $name!';
  }

  @override
  String get welcomeHelloPlain => 'Hello!';

  @override
  String get welcomeStory =>
      'You start as a Novice.\nFinish tasks to level up.';

  @override
  String get welcomeWhere => 'Where to start?';

  @override
  String get welcomePlanTitle => 'Plan today';

  @override
  String get welcomePlanText => 'Write your tasks, then pick your focus.';

  @override
  String get welcomeBoardText => 'No ideas yet? Pick an easy quest.';

  @override
  String get hintGotIt => 'Got it';

  @override
  String get hintDailyText =>
      'Finish 3 tasks today for a 30 XP bonus and to keep your streak going.';

  @override
  String hintDailyProgress(int done) {
    return '$done of 3 tasks';
  }

  @override
  String get hintSwipeTitle => 'Swipe to delete';

  @override
  String get hintSwipeText => 'Swipe a task to the left to delete it.';

  @override
  String get hintSwipeBefore => 'Swiped by mistake? Tap ';

  @override
  String get hintSwipeAfter => ' below.';

  @override
  String get hintQuestlineText =>
      'A set of tasks for one goal.\nThere are two shapes to choose from:';

  @override
  String get hintStagedInfo => 'For steps in order';

  @override
  String get hintListInfo => 'For free groups';

  @override
  String get hintHabitTitle => 'Three kinds of habit';

  @override
  String get hintHabitText => 'The kind decides which button you press.';

  @override
  String get hintHabitTraining => 'Press + when you do it';

  @override
  String get hintHabitVow => '+ if you kept it, − if you didn’t';

  @override
  String get hintHabitTemptation => 'Press − when you slip';

  @override
  String get hintClassText =>
      'A 20% XP bonus for tasks in the matching category. You can change it any time.';

  @override
  String hintClassTask(String category) {
    return '$category task, hard';
  }

  @override
  String get hintMoveTitle => 'Move a task';

  @override
  String get hintMovePhone =>
      'Press and hold a task, then drag it to another day. Drop it on Unscheduled to leave its day open.';

  @override
  String get hintMoveWide =>
      'Drag a task to another day. Drop it on Unscheduled to leave its day open.';

  @override
  String get hintMissedTitle => 'Missed tasks';

  @override
  String get hintMissedText =>
      'Can’t hand it in anymore? Turn on Missed. It stays on record, but stops asking.';

  @override
  String get hintMissedExample => 'Lab report';

  @override
  String get hintMissedDue => 'due yesterday';

  @override
  String get hintMissedDone => 'missed';

  @override
  String get hintMissedFooter => 'Changed your mind? Just turn it off.';

  @override
  String get hintsRow => 'Hints';

  @override
  String get hintsReplay => 'Show again';

  @override
  String get hintsReplayed => 'The hints will show again.';
}
