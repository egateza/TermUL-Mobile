// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TermUL';

  @override
  String get statusOnline => 'online';

  @override
  String get statusOffline => 'offline';

  @override
  String get statusBusy => 'reconnecting';

  @override
  String get statusIdle => 'idle';

  @override
  String hostStatusOnlineMs(int ms) {
    return 'online · $ms ms';
  }

  @override
  String get hostStatusUnreachable => 'unreachable';

  @override
  String get hostStatusNotChecked => 'Not checked yet';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClearSearch => 'Clear search';

  @override
  String get actionClose => 'Close';

  @override
  String get actionSave => 'Save';

  @override
  String get hostsTitle => 'Hosts';

  @override
  String get hostsAddHost => 'Add host';

  @override
  String get hostsSearchLabel => 'Search hosts';

  @override
  String get hostsSearchPlaceholder => 'Search name, user, or IP';

  @override
  String get filterTitle => 'Filter hosts';

  @override
  String filterDropdownLabel(String current) {
    return 'Filter hosts: $current';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterFavorites => 'Favorites';

  @override
  String get hostsRootGroup => 'No group';

  @override
  String hostsGroupToggle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hosts', one: '1 host');
    return 'Group $name, $_temp0';
  }

  @override
  String get hostsEmptyTitle => 'No hosts yet';

  @override
  String get hostsEmptyBody => 'Add your first server to connect over SSH.';

  @override
  String get hostsNoMatch => 'No matching hosts. Change the keyword or filter.';

  @override
  String get corruptHostsTitle => 'Host list is damaged';

  @override
  String corruptHostsBody(String name) {
    return 'The host list file could not be read and was saved as $name. The app starts with an empty list; the old file is not deleted.';
  }

  @override
  String get corruptKnownTitle => 'Server fingerprints lost';

  @override
  String corruptKnownBody(String name) {
    return 'The fingerprint file is damaged and was saved as $name. Every server is treated as a new host until you trust it again.';
  }

  @override
  String hostActionsTitle(String name) {
    return 'Actions for $name';
  }

  @override
  String get actionConnect => 'Connect';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionFavorite => 'Add to favorites';

  @override
  String get actionUnfavorite => 'Remove from favorites';

  @override
  String get actionDelete => 'Delete';

  @override
  String get agentNeedsCompletionTitle => 'Needs completing';

  @override
  String get agentNeedsCompletionBody =>
      'This profile uses the SSH agent on desktop. The phone has no agent, so choose a password or key on the phone and save.';

  @override
  String get actionComplete => 'Complete';

  @override
  String deleteHostTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteHostBody =>
      'The password or key stored for this host is deleted too, along with its server fingerprint. The server itself is not changed.';

  @override
  String get deleteHostFailed => 'Host not deleted. Device storage has a problem; try again.';

  @override
  String hostDeleted(String name) {
    return 'Deleted · $name';
  }

  @override
  String get formAddTitle => 'New host';

  @override
  String get formEditTitle => 'Edit host';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldHost => 'Host';

  @override
  String get fieldHostHelper => 'Host name or IP address';

  @override
  String get fieldPort => 'Port';

  @override
  String get fieldUsername => 'User';

  @override
  String get fieldGroup => 'Group (optional)';

  @override
  String get fieldGroupHelper => 'Separate levels with /, e.g. Production/Backend';

  @override
  String get authMethodLabel => 'Login method';

  @override
  String get authPassword => 'Password';

  @override
  String get authKey => 'Key';

  @override
  String get fieldPassword => 'Password';

  @override
  String get passwordStoredHint => 'Leave empty to keep the stored password';

  @override
  String get keyImport => 'Import key from file';

  @override
  String get keyReplace => 'Replace key';

  @override
  String keyReady(String type) {
    return '$type key ready to save';
  }

  @override
  String get keyStored => 'Key stored on this device';

  @override
  String get keyPassphraseEncrypted => 'This key is protected by a passphrase.';

  @override
  String get fieldPassphrase => 'Key passphrase';

  @override
  String get errNameRequired => 'Name is required';

  @override
  String get errHostRequired => 'Host is required';

  @override
  String get errPortInvalid => 'Port must be 1 to 65535';

  @override
  String get errUserRequired => 'User is required';

  @override
  String get errPasswordRequired => 'Password is required';

  @override
  String get errKeyRequired => 'Choose a private key file';

  @override
  String get errPassphraseWrong => 'Passphrase is wrong or empty';

  @override
  String get keyErrNotAKey => 'This file is not a private key (too large or not text).';

  @override
  String get keyErrNotPem => 'This file is not a key in PEM format.';

  @override
  String get keyErrPkcs8 =>
      'This key format is not supported yet (PKCS#8). Convert it with ssh-keygen -p -m PEM, or use an OpenSSH key.';

  @override
  String keyErrType(String type) {
    return '$type keys are not supported yet.';
  }

  @override
  String get keyErrMalformed => 'The key is damaged or unreadable.';

  @override
  String get lockWarningTitle => 'This phone has no screen lock';

  @override
  String get lockWarningBody =>
      'Anyone holding the phone can open this server without a password. Storing credentials here is risky, but still allowed.';

  @override
  String hostSaved(String name) {
    return 'Saved · $name';
  }

  @override
  String get saveFailed => 'Not saved. Device storage has a problem; try again.';

  @override
  String get bootLoading => 'Loading…';

  @override
  String get bootErrorTitle => 'Storage cannot be opened';

  @override
  String get bootErrorBody =>
      'Your data was not changed. Restart the app; if it keeps happening, check the phone\'s free storage.';

  @override
  String get actionAbort => 'Abort';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionBack => 'Back';

  @override
  String get terminalScrollToBottom => 'To bottom';

  @override
  String get terminalSearchOpen => 'Search terminal';

  @override
  String get terminalSearchField => 'Search terminal';

  @override
  String get terminalSearchPlaceholder => 'Search terminal';

  @override
  String get terminalSearchMatchCase => 'Match case';

  @override
  String get terminalSearchPrevious => 'Previous';

  @override
  String get terminalSearchNext => 'Next';

  @override
  String get terminalSearchClose => 'Close search';

  @override
  String get terminalSearchNone => 'None';

  @override
  String terminalSearchCount(int current, int total) {
    return '$current of $total';
  }

  @override
  String terminalSearchMany(int total) {
    return 'More than $total';
  }

  @override
  String get actionDisconnect => 'Disconnect';

  @override
  String get actionSaveAndConnect => 'Save and connect';

  @override
  String get connectPreparing => 'Unlocking credentials…';

  @override
  String connectConnecting(String name) {
    return 'Connecting to $name…';
  }

  @override
  String get authDeniedTitle => 'Authentication canceled';

  @override
  String get authDeniedBody => 'Credentials were not unlocked, so nothing was sent to the server.';

  @override
  String get authUnavailableTitle => 'Device authentication unavailable';

  @override
  String get authUnavailableBody => 'Check the screen lock or fingerprint settings on the phone, then try again.';

  @override
  String get secretMissingTitle => 'Secret missing';

  @override
  String secretMissingPasswordBody(String name) {
    return 'The password for $name was not found on this device. Enter it again to continue.';
  }

  @override
  String secretMissingKeyBody(String name) {
    return 'The key for $name was not found or cannot be opened on this device. Import it again to continue.';
  }

  @override
  String get secretWrongPassphraseBody =>
      'The stored passphrase does not match the key. Import the key again with its passphrase.';

  @override
  String get failNetworkTitle => 'Cannot connect';

  @override
  String get failNetworkBody =>
      'The server is unreachable or closed the connection. Check the address, port, and your network.';

  @override
  String get failHandshakeTitle => 'Negotiation failed';

  @override
  String get failHandshakeBody =>
      'The server uses an algorithm that is not supported yet, or the key exchange failed. Very old servers may not be reachable.';

  @override
  String get failAuthTitle => 'Login rejected';

  @override
  String get failAuthBody =>
      'The server rejected the credentials. Check the user, password, or key, then edit the host.';

  @override
  String get failRejectedTitle => 'Host key rejected';

  @override
  String get failRejectedBody =>
      'You rejected this server\'s host key. The connection was canceled and nothing was saved.';

  @override
  String get failRejectedChangedTitle => 'Connection canceled';

  @override
  String get failRejectedChangedBody => 'The changed host key was not replaced, so the connection was not opened.';

  @override
  String get failStoreTitle => 'Fingerprint not saved';

  @override
  String get failStoreBody => 'Device storage has a problem, so the connection was canceled for safety.';

  @override
  String get failUnknownTitle => 'Connection failed';

  @override
  String get failUnknownBody =>
      'An unknown error occurred. Try again; if it keeps happening, edit the host or check the server.';

  @override
  String get hostKeyNewTitle => 'New host';

  @override
  String hostKeyNewBody(String name) {
    return 'This is the first connection to $name. Make sure the fingerprint below matches the one you know before continuing.';
  }

  @override
  String get hostKeyAlgorithm => 'Algorithm';

  @override
  String get hostKeyFingerprint => 'Fingerprint (SHA256)';

  @override
  String get hostKeyNewNote =>
      'The fingerprint is saved on this device. If it changes later, you will be warned before the connection opens.';

  @override
  String get hostKeyTrustAndConnect => 'Trust and connect';

  @override
  String get hostKeyConnectOnce => 'Connect once only';

  @override
  String get hostKeyChangedTitle => 'Host key changed';

  @override
  String hostKeyChangedBody(String name) {
    return 'The fingerprint of $name differs from the stored one. The server may have been rebuilt, or the connection is being intercepted.';
  }

  @override
  String get hostKeyStored => 'Stored';

  @override
  String get hostKeyReceived => 'Received now';

  @override
  String get hostKeyAck => 'I have confirmed with the server owner that this change is legitimate';

  @override
  String get hostKeyCancelConnection => 'Cancel connection';

  @override
  String get hostKeyReplaceAndConnect => 'Replace key and connect';

  @override
  String unlockReason(String name) {
    return 'Unlock credentials for $name';
  }

  @override
  String get terminalStatusOpening => 'Opening shell…';

  @override
  String get terminalStatusConnected => 'Connected';

  @override
  String get terminalStatusEnded => 'Session ended';

  @override
  String get terminalStatusFailed => 'Shell did not open';

  @override
  String get terminalLeaveTitle => 'Disconnect?';

  @override
  String get terminalLeaveBody =>
      'The shell on the server ends too and running programs stop. Use tmux if the session must stay alive.';

  @override
  String terminalHostLabel(String name, String status) {
    return '$name, $status';
  }

  @override
  String get keyEsc => 'Escape key';

  @override
  String get keyTab => 'Tab key';

  @override
  String get keyCtrl => 'Ctrl, applies to the next keystroke';

  @override
  String get keyAlt => 'Alt, applies to the next keystroke';

  @override
  String get keyCtrlC => 'Ctrl C, stop program';

  @override
  String get keyCtrlD => 'Ctrl D, end of input';

  @override
  String get keyArrowUp => 'Up arrow';

  @override
  String get keyArrowDown => 'Down arrow';

  @override
  String get keyArrowLeft => 'Left arrow';

  @override
  String get keyArrowRight => 'Right arrow';

  @override
  String get keyHome => 'Home';

  @override
  String get keyEnd => 'End';

  @override
  String get keyPageUp => 'Page Up';

  @override
  String get keyPageDown => 'Page Down';

  @override
  String get keyPipe => 'Vertical bar';

  @override
  String get keyTilde => 'Tilde';

  @override
  String get keySlash => 'Slash';

  @override
  String get keyDash => 'Hyphen';

  @override
  String get keyFunctionToggle => 'F1 to F12 keys';

  @override
  String get keyFunctionBack => 'Back to regular keys';

  @override
  String keyFunction(int n) {
    return 'F$n';
  }

  @override
  String get quickKeysLabel => 'Terminal special keys';

  @override
  String get reconnectLostTitle => 'Connection lost';

  @override
  String get reconnectLostBody =>
      'The screen history stays here. Programs running on the server stopped, except those running inside tmux.';

  @override
  String get reconnectingTitle => 'Reconnecting…';

  @override
  String get reconnectingBody => 'The screen history stays visible.';

  @override
  String get reconnectWaitingTitle => 'Waiting for the server to be reachable…';

  @override
  String reconnectWaitingBody(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(seconds, locale: localeName, other: '$seconds seconds', one: '1 second');
    return 'Trying again in $_temp0.';
  }

  @override
  String get reconnectAuthTitle => 'Verification needed';

  @override
  String get reconnectAuthBody => 'Reconnecting requires the device fingerprint, PIN, or pattern.';

  @override
  String get reconnectShowPrompt => 'Show prompt';

  @override
  String get reconnectNow => 'Connect now';

  @override
  String get reconnectFailedTitle => 'Reconnect failed';

  @override
  String get reconnectedMarker => '— reconnected —';

  @override
  String get terminalStatusLost => 'Disconnected';

  @override
  String get terminalStatusReconnecting => 'Reconnecting…';

  @override
  String get navLabel => 'Main navigation';

  @override
  String get navHosts => 'Hosts';

  @override
  String get navSessions => 'Sessions';

  @override
  String get navSftp => 'SFTP';

  @override
  String get navSnippets => 'Snippets';

  @override
  String get navStreak => 'Streak';

  @override
  String get navSettings => 'Settings';

  @override
  String get streakTitle => 'Streak';

  @override
  String get streakTier1 => 'Ember';

  @override
  String get streakTier2 => 'Orange Flame';

  @override
  String get streakTier3 => 'Red Flame';

  @override
  String get streakTier4 => 'Magenta Flame';

  @override
  String get streakTier5 => 'Purple Flame';

  @override
  String get streakTier6 => 'Blue Flame';

  @override
  String get streakTier7 => 'Emerald Flame';

  @override
  String get streakTier8 => 'Gold Flame';

  @override
  String get streakTier9 => 'Rainbow Flame';

  @override
  String get streakFlameGray => 'Flame out';

  @override
  String get streakFlameFrozen => 'Flame frozen';

  @override
  String get streakFlameExpired => 'Flame burned out';

  @override
  String streakCountActive(int count) {
    return '${count}x';
  }

  @override
  String streakCountKindling(int count) {
    return '$count/3';
  }

  @override
  String streakChipActive(int count, String tier) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count-day', one: '1-day');
    return '$_temp0 streak, $tier. Tap to open the Streak screen.';
  }

  @override
  String streakChipKindling(int count) {
    return 'Day $count of 3 toward a streak. Tap to open the Streak screen.';
  }

  @override
  String streakChipGray(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count-day', one: '1-day');
    return '$_temp0 streak is out. Tap to open and relight it.';
  }

  @override
  String streakChipFrozen(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count-day', one: '1-day');
    return '$_temp0 streak is frozen. Tap to open and break the ice.';
  }

  @override
  String get streakHelpLabel => 'Help: how streaks work';

  @override
  String get streakSettingsLabel => 'Streak settings';

  @override
  String get streakSettingsTitle => 'Streak settings';

  @override
  String get streakStageGray => 'Tap the flame to light it';

  @override
  String get streakStageFrozen => 'Tap to break the ice';

  @override
  String get streakStageActive => 'Streak flame';

  @override
  String get streakUnitDays => 'days in a row';

  @override
  String get streakStatusActive => 'Today counts since you opened the app. See you tomorrow.';

  @override
  String get streakStatusKindling => 'Open TermUL again tomorrow. The streak lights up on day 3.';

  @override
  String get streakStatusGray =>
      'You did not open TermUL yesterday, so the flame went out. Tap the flame 3x quickly to light it again.';

  @override
  String streakStatusGrayLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count more taps', one: '1 more tap');
    return '$_temp0 to light the flame.';
  }

  @override
  String get streakStatusGrayRelit => 'The flame is lit again. Today counts.';

  @override
  String streakStatusFrozen(int missed, int need) {
    String _temp0 = intl.Intl.pluralLogic(missed, locale: localeName, other: '$missed days', one: '1 day');
    return 'You were away $_temp0, so the flame froze. Tap the flame $need times to break the ice.';
  }

  @override
  String streakStatusFrozenLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count more taps', one: '1 more tap');
    return '$_temp0 to break the ice.';
  }

  @override
  String get streakStatusFrozenRelit => 'The ice is broken! The streak continues. Today counts.';

  @override
  String get streakTodayDone => 'Done for today';

  @override
  String get streakReplay => 'Replay animation';

  @override
  String get streakWeek => 'This week';

  @override
  String get streakDayMon => 'Mon';

  @override
  String get streakDayTue => 'Tue';

  @override
  String get streakDayWed => 'Wed';

  @override
  String get streakDayThu => 'Thu';

  @override
  String get streakDayFri => 'Fri';

  @override
  String get streakDaySat => 'Sat';

  @override
  String get streakDaySun => 'Sun';

  @override
  String get streakLongest => 'Longest';

  @override
  String get streakActiveMonth => 'Active this month';

  @override
  String get streakLevel => 'Flame level';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String streakLevelValue(int level, String name) {
    return '$level · $name';
  }

  @override
  String streakNextLevel(int level, int target) {
    return 'Toward Level $level · day $target';
  }

  @override
  String streakNextProgress(int count, int target) {
    return '$count / $target';
  }

  @override
  String streakDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0 to go.';
  }

  @override
  String streakMaxLevel(String name) {
    return 'Level 9 · $name';
  }

  @override
  String get streakMaxLevelText => 'The highest level has been reached.';

  @override
  String streakLevelBadge(int level, String name, String state) {
    return 'Level $level, $name, $state';
  }

  @override
  String get streakBadgeCurrent => 'current level';

  @override
  String get streakBadgeReached => 'reached';

  @override
  String get streakBadgeLocked => 'not reached yet';

  @override
  String get streakMonth1 => 'January';

  @override
  String get streakMonthShort1 => 'Jan';

  @override
  String get streakMonth2 => 'February';

  @override
  String get streakMonthShort2 => 'Feb';

  @override
  String get streakMonth3 => 'March';

  @override
  String get streakMonthShort3 => 'Mar';

  @override
  String get streakMonth4 => 'April';

  @override
  String get streakMonthShort4 => 'Apr';

  @override
  String get streakMonth5 => 'May';

  @override
  String get streakMonthShort5 => 'May';

  @override
  String get streakMonth6 => 'June';

  @override
  String get streakMonthShort6 => 'Jun';

  @override
  String get streakMonth7 => 'July';

  @override
  String get streakMonthShort7 => 'Jul';

  @override
  String get streakMonth8 => 'August';

  @override
  String get streakMonthShort8 => 'Aug';

  @override
  String get streakMonth9 => 'September';

  @override
  String get streakMonthShort9 => 'Sep';

  @override
  String get streakMonth10 => 'October';

  @override
  String get streakMonthShort10 => 'Oct';

  @override
  String get streakMonth11 => 'November';

  @override
  String get streakMonthShort11 => 'Nov';

  @override
  String get streakMonth12 => 'December';

  @override
  String get streakMonthShort12 => 'Dec';

  @override
  String streakMonthTitle(String month, String year) {
    return '$month $year';
  }

  @override
  String get streakLegend => 'Filled box = active day. Amber frame = today. Colored dashed frame = missed day.';

  @override
  String streakAbsentFrozen(int count, String range, int need) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return 'Away $_temp0 ($range): the flame froze. Tap $need times to break the ice.';
  }

  @override
  String streakAbsentGray(int count, String range) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return 'Away $_temp0 ($range): the flame went out. Tap 3 times quickly to light it.';
  }

  @override
  String streakDayState(int day, String month, String state) {
    return '$month $day, $state';
  }

  @override
  String get streakDayActive => 'active';

  @override
  String get streakDayToday => 'today, not counted yet';

  @override
  String get streakDayTodayActive => 'today, active';

  @override
  String get streakDayAbsent => 'missed';

  @override
  String get streakDayMissed => 'inactive';

  @override
  String get streakDayFuture => 'not yet';

  @override
  String get streakHelpRow => 'How streaks work and what happens if you miss days';

  @override
  String get streakHelpTitle => 'How streaks work';

  @override
  String get streakHelp1 =>
      'A day counts when you open the app. If the date changes while the app is open, the new day counts as if you opened it again.';

  @override
  String get streakHelp2 =>
      'Days 1-2 show as an ember with an N/3 count and do not count as a streak yet. From day 3 the flame is lit.';

  @override
  String get streakHelp3 =>
      'Away 1-2 days: the flame goes out; tap 3 times quickly to light it. Away 3-10 days: the flame freezes; taps = 5 + (days away - 3), at most 10. Away more than 10 days: the streak burns out and restarts from 1/3.';

  @override
  String get streakHelpSettings => 'Set up streak display and reminders';

  @override
  String get streakHelpExamples => 'Examples if you do not open TermUL';

  @override
  String get streakExampleGrayTitle => 'Away 1-2 days';

  @override
  String get streakExampleGrayText => 'The flame goes out. Tap 3 times quickly to light it.';

  @override
  String get streakExampleFrozenTitle => 'Away 3-10 days';

  @override
  String get streakExampleFrozenText => 'The flame freezes. Taps = 5 + (days away - 3), so 5 days away = 7 taps.';

  @override
  String get streakExampleExpiredTitle => 'Away more than 10 days';

  @override
  String get streakExampleExpiredText => 'The streak burns out and restarts from 1/3.';

  @override
  String get streakCorruptTitle => 'Streak data is damaged';

  @override
  String streakCorruptBody(String name) {
    return 'The streak file could not be read and was saved as $name. The streak starts over; the old file is not deleted.';
  }

  @override
  String get streakSplashHeader => 'Daily streak';

  @override
  String get streakSplashReplay => 'Replay';

  @override
  String get streakSplashUnit => 'day streak';

  @override
  String streakSplashLit(String tier) {
    return 'Streak lit · $tier';
  }

  @override
  String streakSplashLevelUp(String tier) {
    return 'Level up · $tier';
  }

  @override
  String streakSplashCracks(int cracks, int need) {
    return 'Cracks $cracks/$need';
  }

  @override
  String get streakSplashRelit => 'The flame is lit again. The streak continues, and today counts.';

  @override
  String streakSplashExpired(int missed, int lost) {
    String _temp0 = intl.Intl.pluralLogic(missed, locale: localeName, other: '$missed days', one: '1 day');
    String _temp1 = intl.Intl.pluralLogic(lost, locale: localeName, other: '$lost-day', one: '1-day');
    return 'You were away $_temp0. Your $_temp1 streak burned out.';
  }

  @override
  String get streakSplashRestart => 'Start again today. Open TermUL 3 days in a row to light the streak.';

  @override
  String get streakSplashStageGray => 'Tap the flame three times quickly to light it';

  @override
  String get streakSplashStageFrozen => 'Tap the flame to break the ice';

  @override
  String get streakSplashContinue => 'Continue';

  @override
  String get streakSplashLater => 'Later';

  @override
  String get streakReminderTitle => 'Your streak flame is waiting';

  @override
  String get streakReminderText => 'Open TermUL today to keep your streak lit.';

  @override
  String get streakReminderChannel => 'Streak reminder';

  @override
  String get settingsStreakReminderNeedsPermission => 'Notification permission is needed for the daily reminder';

  @override
  String get settingsStreakReminderBlocked => 'Notifications are not allowed yet, so the reminder will not show.';

  @override
  String get settingsStreakShowLabel => 'Show streak flame';

  @override
  String get settingsStreakShowDesc => 'Days still count even when the icon is hidden';

  @override
  String get settingsStreakReminderLabel => 'Daily reminder';

  @override
  String get settingsStreakReminderDesc => 'Notification at 8:00 PM if you have not opened the app today';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTerminalSection => 'Terminal';

  @override
  String get settingsFontSize => 'Font size';

  @override
  String settingsFontSizeValue(int px) {
    return '$px px';
  }

  @override
  String get settingsFontSmaller => 'Smaller font';

  @override
  String get settingsFontLarger => 'Larger font';

  @override
  String get settingsLineHeight => 'Line height';

  @override
  String settingsLineHeightValue(String value) {
    return '$value×';
  }

  @override
  String get settingsLineTighter => 'Tighter lines';

  @override
  String get settingsLineLooser => 'Looser lines';

  @override
  String get settingsTerminalHint =>
      'Applies right away to open sessions. Smaller text and tighter lines fit more lines; too small is hard to read.';

  @override
  String get settingsResetDefaults => 'Restore defaults';

  @override
  String get settingsPreviewLabel => 'Terminal preview';

  @override
  String get settingsSaveFailedTitle => 'Settings not saved';

  @override
  String get settingsSaveFailedBody =>
      'Changes stay in effect until the app is closed, but will be lost after that. Check the phone\'s free storage and try again.';

  @override
  String keepAliveNotifTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions connected',
      one: '1 session connected',
    );
    return '$_temp0';
  }

  @override
  String get keepAliveDisconnectAll => 'Disconnect all';

  @override
  String get keepAliveChannelName => 'Active sessions';

  @override
  String get settingsConnectionSection => 'Connection';

  @override
  String get settingsAutoReconnectLabel => 'Reconnect automatically';

  @override
  String get settingsAutoReconnectDesc => 'When the network changes or the app becomes active again';

  @override
  String get settingsConfirmPasteLabel => 'Confirm single-line paste';

  @override
  String get settingsConfirmPasteDesc =>
      'Short text shows in a popover before pasting. Long, multi-line, or risky text is always confirmed.';

  @override
  String get settingsBellVibrateLabel => 'Vibrate on bell';

  @override
  String get settingsBellVibrateDesc =>
      'The phone vibrates briefly when the server sends a bell (for example Tab with no match in the shell), when the shell exits (exit, Ctrl+D), and when pressing back in an active session.';

  @override
  String get settingsBellShakeLabel => 'Shake screen on bell';

  @override
  String get settingsBellShakeDesc =>
      'The terminal screen shakes briefly. It does not shake when animations are reduced in the phone settings.';

  @override
  String get settingsKeepAliveLabel => 'Keep connection in background';

  @override
  String get settingsKeepAliveDesc =>
      'Sessions stay connected when the app goes to the background. Uses more battery and shows a persistent notification.';

  @override
  String get settingsKeepAliveNote =>
      'Helps the connection survive, but does not guarantee it: a network change or lost signal still drops the session, then automatic reconnect runs.';

  @override
  String get settingsKeepAliveNeedsPermission => 'Notification permission is needed to keep the connection';

  @override
  String get settingsNotifPermissionLabel => 'Notification permission';

  @override
  String get settingsNotifAllowed => 'Allowed';

  @override
  String get settingsNotifDenied => 'Not allowed yet';

  @override
  String get settingsNotifAllow => 'Allow';

  @override
  String get settingsBatteryLabel => 'Phone battery restrictions';

  @override
  String get settingsBatteryDesc =>
      'Some phones (for example HyperOS) need to be set to \"No restrictions\" so sessions are not stopped.';

  @override
  String get settingsBatteryOpen => 'Open settings';

  @override
  String get keyPaste => 'Paste';

  @override
  String get keyPasteAria => 'Paste from clipboard';

  @override
  String get pasteMenuHint => 'Goes into the prompt, not run yet';

  @override
  String get pasteEmpty => 'Clipboard is empty';

  @override
  String get pasteTooLarge => 'Text is too large to paste (at most 100,000 characters)';

  @override
  String pasteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lines', one: '1 line');
    return 'Paste $_temp0?';
  }

  @override
  String get pasteConfirm => 'Paste';

  @override
  String pasteDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lines', one: '1 line');
    return 'Pasted · $_temp0 · not run yet';
  }

  @override
  String pasteDoneRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lines', one: '1 line');
    return 'Pasted · $_temp0';
  }

  @override
  String pasteRiskNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count risky lines', one: '1 risky line');
    return '$_temp0 (e.g. rm -rf). Check before pressing Enter.';
  }

  @override
  String get pasteUnsafeNote => 'This server does not support safe paste yet: every line runs as soon as it is pasted.';

  @override
  String get pasteRiskTag => 'risky';

  @override
  String get pasteSafeNote => 'Text goes into the prompt without pressing Enter, so it does not run yet.';

  @override
  String pasteControlRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count control characters',
      one: '1 control character',
    );
    return '$_temp0 removed from the pasted text.';
  }

  @override
  String pasteMoreLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count more lines', one: '1 more line');
    return '… and $_temp0';
  }

  @override
  String selectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count characters', one: '1 character');
    return '$_temp0 selected';
  }

  @override
  String get selectionHint => 'Drag the handles to change the selection';

  @override
  String get selectionCopy => 'Copy';

  @override
  String get selectionCopyAria => 'Copy selected text';

  @override
  String get selectionAll => 'All';

  @override
  String get selectionAllAria => 'Select all text in the terminal';

  @override
  String selectionCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count characters', one: '1 character');
    return 'Copied · $_temp0';
  }

  @override
  String get selectionHandleStart => 'Selection start handle';

  @override
  String get selectionHandleEnd => 'Selection end handle';

  @override
  String get settingsHandleStyle => 'Selection handle shape';

  @override
  String get settingsHandleDrop => 'Drop';

  @override
  String get settingsHandleTriangle => 'Triangle';

  @override
  String get settingsHandleDot => 'Dot';

  @override
  String get settingsCursorShape => 'Cursor shape';

  @override
  String get settingsCursorBlock => 'Block';

  @override
  String get settingsCursorUnderline => 'Underline';

  @override
  String get settingsCursorBar => 'Bar';

  @override
  String get settingsCursorBlinkLabel => 'Blinking cursor';

  @override
  String get settingsCursorBlinkDesc => 'Does not blink when animations are reduced in the phone settings.';

  @override
  String get terminalLeaveChoiceBody =>
      'Stay connected keeps the session running in the background; reopen it from the Sessions tab. Disconnect closes the shell on the server and stops running programs.';

  @override
  String get terminalLeaveKeep => 'Stay connected in background';

  @override
  String get terminalLeaveKeepAliveOff =>
      'The \"Keep connection in background\" setting is off, so Android may drop the connection while the app is not visible.';

  @override
  String get terminalLeaveOpenSettings => 'Open Settings';

  @override
  String get sessionsTitle => 'Active sessions';

  @override
  String hostsOpenSessions(int count) {
    return 'Active sessions, $count';
  }

  @override
  String get sessionsEmptyTitle => 'No sessions in the background';

  @override
  String get sessionsEmptyBody =>
      'Press back in the terminal or SFTP and choose \"Stay connected in background\" to keep a session running and continue it from here.';

  @override
  String get sessionsHint => 'Tap a session to continue it.';

  @override
  String sessionsMulti(int count) {
    return 'Multi-session · $count';
  }

  @override
  String get sessionsMultiExpand => 'Tap to show sessions';

  @override
  String get sessionsMultiCollapse => 'Tap to hide the session list';

  @override
  String get sessionsDisconnectMultiBody =>
      'All sessions in this group will be closed. Running shells end and SFTP transfers are canceled.';

  @override
  String get sessionsDisconnectSftpBody => 'The SFTP connection is closed and running transfers are canceled.';

  @override
  String get sessionsAdd => 'Add session';

  @override
  String get sessionsAddHint => 'Choose a host and session type to add to this group.';

  @override
  String sessionsNumber(int n) {
    return 'session $n';
  }

  @override
  String sessionsStarted(String time) {
    return 'started $time';
  }

  @override
  String get sessionsStatusConnecting => 'connecting';

  @override
  String get sessionsStatusAttention => 'needs action';

  @override
  String sessionsOpenLabel(String name, String status) {
    return '$name, $status. Tap to continue.';
  }

  @override
  String sessionsDisconnectLabel(String name) {
    return 'Disconnect $name';
  }

  @override
  String get sessionsDisconnectTitle => 'Disconnect session?';

  @override
  String sessionsDisconnectBody(String name) {
    return 'The shell on $name ends too and running programs stop.';
  }

  @override
  String get sessionsDisconnectAll => 'Disconnect all';

  @override
  String sessionsDisconnectAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count sessions', one: '1 session');
    return 'Disconnect $_temp0?';
  }

  @override
  String get sessionsDisconnectAllBody =>
      'All Terminal and SFTP sessions will be closed. Shells end and SFTP transfers are canceled.';

  @override
  String get terminalLeaveChoiceTitle => 'Leave the terminal?';

  @override
  String get sftpIntro =>
      'Choose a host to browse its files. Open a separate SFTP connection, or use a terminal session that is already connected.';

  @override
  String get sftpSessionsHeading => 'Open sessions';

  @override
  String get sftpHostsHeading => 'Separate connection';

  @override
  String get sftpUseSession => 'Use open session';

  @override
  String get sftpNoHosts => 'No hosts yet. Add one first in the Hosts tab.';

  @override
  String sftpConnectedTo(String name) {
    return '$name · connected';
  }

  @override
  String get sftpUpTitle => '..';

  @override
  String get sftpUpMeta => 'Up one level';

  @override
  String get sftpFolderMeta => 'Folder';

  @override
  String get sftpEmptyFolder => 'This folder is empty';

  @override
  String get sftpLoading => 'Loading…';

  @override
  String sftpSelected(String name) {
    return '$name selected';
  }

  @override
  String get sftpCopyPath => 'Copy path';

  @override
  String get sftpPathCopied => 'Path copied';

  @override
  String get sftpRefresh => 'Reload';

  @override
  String get sftpErrNotFound => 'Folder or file not found.';

  @override
  String get sftpErrDenied => 'Permission denied for this folder.';

  @override
  String get sftpErrLost => 'Connection lost.';

  @override
  String get sftpErrOther => 'SFTP operation failed.';

  @override
  String get sftpLostTitle => 'SFTP connection lost';

  @override
  String get sftpLostBorrowedBody =>
      'Its terminal session disconnected. SFTP reconnects as soon as the session reconnects.';

  @override
  String get sftpLostOwnBody => 'Android may close connections in the background. Reconnect to continue.';

  @override
  String get sftpReconnect => 'Reconnect';

  @override
  String get sftpUnavailableTitle => 'SFTP is not available on this server';

  @override
  String get sftpUnavailableBody => 'The server does not enable the SFTP subsystem, or refuses it for this account.';

  @override
  String sftpAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes ago', one: '1 minute ago');
    return '$_temp0';
  }

  @override
  String sftpAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours ago', one: '1 hour ago');
    return '$_temp0';
  }

  @override
  String get sftpYesterday => 'yesterday';

  @override
  String get sftpJustNow => 'just now';

  @override
  String get sftpLeaveTitle => 'Leave SFTP?';

  @override
  String sftpLeaveBodyOwn(String name) {
    return 'The SFTP connection to $name will be closed. The terminal session is not affected.';
  }

  @override
  String sftpLeaveBodyBorrowed(String name) {
    return 'Only the SFTP screen is closed. The terminal session $name keeps running.';
  }

  @override
  String get sftpLeaveConfirm => 'Leave';

  @override
  String get sftpLeaveBusyTitle => 'Transfers still running';

  @override
  String sftpLeaveBusyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers are',
      one: '1 transfer is',
    );
    return '$_temp0 not finished. If you leave, all of them are canceled.';
  }

  @override
  String get sftpLeaveBusyUploadNote => 'Incomplete uploaded files are deleted from the server.';

  @override
  String get sftpLeaveBusyDownloadNote => 'Incomplete downloaded files are deleted from the device.';

  @override
  String get sftpLeaveBusyConfirm => 'Cancel transfers and leave';

  @override
  String sftpTransferUpload(String name) {
    return 'Upload $name';
  }

  @override
  String sftpTransferDownload(String name) {
    return 'Download $name';
  }

  @override
  String sftpTransferPercent(int percent) {
    return '$percent%';
  }

  @override
  String sftpDisconnectedFrom(String name) {
    return '$name · disconnected';
  }

  @override
  String get sftpReconnectingBody => 'The open folder stays visible.';

  @override
  String get sftpUploadAction => 'Upload file';

  @override
  String get sftpDownloadAction => 'Download';

  @override
  String sftpDownloaded(String location, String name) {
    return 'Downloaded to $location · $name';
  }

  @override
  String sftpUploaded(String name) {
    return 'Uploaded · $name';
  }

  @override
  String sftpTransferCancelledToast(String name) {
    return 'Canceled · $name';
  }

  @override
  String sftpDownloadFailed(String reason) {
    return 'Download failed · $reason';
  }

  @override
  String sftpUploadFailed(String reason) {
    return 'Upload failed · $reason';
  }

  @override
  String get sftpSaveFailed => 'File received, but it could not be saved to Downloads';

  @override
  String get sftpTransferCancel => 'Cancel transfer';

  @override
  String sftpConflictTitle(String name) {
    return '$name already exists';
  }

  @override
  String sftpConflictBodyUpload(String dir) {
    return 'In $dir on the server. Choose how to save it.';
  }

  @override
  String get sftpConflictBodyDownload => 'In Downloads/TermUL. Choose how to save it.';

  @override
  String sftpConflictRename(String name) {
    return 'Save as $name';
  }

  @override
  String get sftpConflictOverwrite => 'Overwrite the old file';

  @override
  String get sftpConflictOverwriteNote => 'Overwriting replaces the old file\'s contents and cannot be undone.';

  @override
  String sftpDownloadedOverwritten(String location, String name) {
    return 'Overwritten in $location · $name';
  }

  @override
  String get sftpSelectAll => 'Select all';

  @override
  String get sftpSelectionCancel => 'Cancel selection';

  @override
  String sftpSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String sftpPathsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count paths', one: '1 path');
    return '$_temp0 copied';
  }

  @override
  String sftpConflictManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items already exist',
      one: '1 item already exists',
    );
    return '$_temp0';
  }

  @override
  String get sftpConflictRenameAll => 'Save with numbered names';

  @override
  String get sftpConflictOverwriteAll => 'Overwrite all';

  @override
  String sftpDownloadedMany(int count, String location) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files', one: '1 file');
    return '$_temp0 downloaded to $location';
  }

  @override
  String sftpDownloadedManyPartial(int done, int failed) {
    String _temp0 = intl.Intl.pluralLogic(done, locale: localeName, other: '$done files', one: '1 file');
    return '$_temp0 downloaded, $failed failed';
  }

  @override
  String sftpDownloadedManySkipped(int count, String location, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count files', one: '1 file');
    return '$_temp0 downloaded to $location · $skipped skipped';
  }

  @override
  String sftpFolderNoFiles(String name) {
    return '$name contains no files';
  }

  @override
  String get sftpRefreshed => 'File list refreshed';

  @override
  String get sftpLinkTag => 'Link';

  @override
  String get terminalOpenSftp => 'Open SFTP panel';

  @override
  String sftpLeaveChoiceBody(String name) {
    return 'Stay connected keeps the SFTP connection to $name in the background; reopen it from the Sessions tab. Disconnect closes the connection.';
  }

  @override
  String get sftpLeaveKeep => 'Stay connected in background';

  @override
  String get sftpLeaveDisconnect => 'Disconnect';

  @override
  String get sftpLeaveBusyKeepNote =>
      'Transfers keep running if you choose Stay connected. Disconnecting cancels all of them.';

  @override
  String get sessionsSftpTag => 'SFTP';

  @override
  String get actionConnectSftp => 'Connect SFTP';

  @override
  String get vaultChipLocked => 'Vault locked';

  @override
  String get vaultChipOpen => 'Vault open';

  @override
  String get vaultChipLockedHint => 'Vault locked. Tap to unlock with biometrics.';

  @override
  String get vaultChipOpenHint => 'Vault open. Tap to lock.';

  @override
  String get vaultChipAlwaysOpenHint => 'Vault permanently open. Tap for details.';

  @override
  String get vaultUnlockReason => 'Unlock the vault so hosts connect without a prompt';

  @override
  String get vaultUnlockedToast => 'Vault open until the screen turns off';

  @override
  String get vaultLockedToast => 'Vault locked';

  @override
  String get vaultUnlockFailedToast => 'Vault stays locked';

  @override
  String get vaultAlwaysOpenToast => 'Vault permanently open. Turn it off in Settings, under Security.';

  @override
  String get settingsSecuritySection => 'Security';

  @override
  String get settingsVaultAlwaysOpenLabel => 'Never lock the vault';

  @override
  String get settingsVaultAlwaysOpenDesc =>
      'Hosts connect without biometrics or PIN. Anyone holding the unlocked phone can connect to all your servers.';

  @override
  String get vaultAlwaysOpenConfirmTitle => 'Never lock the vault?';

  @override
  String get vaultAlwaysOpenConfirmBody =>
      'Passwords and private keys stay encrypted, but the app will use them without asking for biometrics or PIN. If the phone is lost while unlocked, your servers are exposed too. You can turn this off at any time.';

  @override
  String get vaultAlwaysOpenConfirmAction => 'Never lock';

  @override
  String get vaultAlwaysOpenReason => 'Confirm to stop locking the vault';

  @override
  String get vaultAlwaysOpenAuthFailed => 'Canceled. The vault stays locked.';

  @override
  String get settingsDangerTag => 'Risky';

  @override
  String get importAction => 'Import profiles';

  @override
  String get importTitle => 'Import profiles';

  @override
  String get importConfirm => 'Import';

  @override
  String get importReadFailed => 'The file cannot be read.';

  @override
  String get importNothing => 'There are no profiles to import from this file.';

  @override
  String get importKeepNote => 'Profiles already on the phone are not deleted. Passwords and keys are not imported.';

  @override
  String importAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new profiles added',
      one: '1 new profile added',
    );
    return '$_temp0';
  }

  @override
  String importUpdated(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n profiles updated',
      one: '1 profile updated',
    );
    return '$_temp0';
  }

  @override
  String importCopied(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n profiles saved as copies',
      one: '1 profile saved as a copy',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n profiles skipped because they already exist',
      one: '1 profile skipped because it already exists',
    );
    return '$_temp0';
  }

  @override
  String importRejected(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n invalid entries skipped',
      one: '1 invalid entry skipped',
    );
    return '$_temp0';
  }

  @override
  String importRejectedItem(int index, String name, String reason) {
    return '#$index $name: $reason';
  }

  @override
  String importAgentNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n profiles use', one: '1 profile uses');
    return '$_temp0 the SSH agent and must be completed on the phone before connecting.';
  }

  @override
  String get importConflictLabel => 'If the profile already exists on the phone';

  @override
  String get importConflictSkip => 'Skip';

  @override
  String get importConflictUpdate => 'Update';

  @override
  String get importConflictCopy => 'Copy';

  @override
  String importWarnJump(String name) {
    return '$name: jump host not found, cleared.';
  }

  @override
  String importWarnKeyPath(String name) {
    return '$name: key path from the source device was dropped; import the key again on the phone.';
  }

  @override
  String importDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n profiles', one: '1 profile');
    return 'Imported · $_temp0';
  }

  @override
  String get importNoChange => 'No changes';

  @override
  String get importFailed => 'Import failed. The host list did not change.';

  @override
  String get hostFavoriteLabel => 'Favorite';

  @override
  String get exportAction => 'Export profiles';

  @override
  String get exportTitle => 'Export profiles';

  @override
  String get exportConfirm => 'Share';

  @override
  String exportCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n profiles', one: '1 profile');
    return '$_temp0 will be exported';
  }

  @override
  String get exportNote =>
      'This JSON file can be imported again on the phone or loaded by TermUL desktop. Choose Share to send it through another app, or Save to device to pick a location. Passwords, passphrases, and keys are not included.';

  @override
  String exportKeyConverted(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n profiles use', one: '1 profile uses');
    return '$_temp0 a key stored on the phone. In the export file the method becomes SSH agent so desktop can still load the file; complete the key on desktop.';
  }

  @override
  String get exportNothing => 'No profiles to export yet.';

  @override
  String get exportSaveToDevice => 'Save to device';

  @override
  String get exportSaved => 'Profiles saved to the device';

  @override
  String get exportFailed => 'Export failed. The file could not be shared or saved; try again.';

  @override
  String get snippetsAdd => 'New snippet';

  @override
  String get snippetsSearchLabel => 'Search snippets';

  @override
  String get snippetsSearchPlaceholder => 'Search title or command';

  @override
  String get snippetsNoMatch => 'No matching snippets. Change the keyword or filter.';

  @override
  String get snippetsEmptyTitle => 'No snippets yet';

  @override
  String get snippetsEmptyBody => 'Save frequently used commands here, with variables you fill in when using them.';

  @override
  String get snippetsCorruptTitle => 'Snippet list is damaged';

  @override
  String snippetsCorruptBody(String name) {
    return 'The snippet file could not be read and was saved as $name. The app starts with an empty list; the old file is not deleted.';
  }

  @override
  String get snippetScopeAll => 'All hosts';

  @override
  String snippetVarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count variables', one: '1 variable');
    return '$_temp0';
  }

  @override
  String get snippetFavoriteLabel => 'Favorite';

  @override
  String get snippetDetailVariable => 'Fill in values';

  @override
  String get snippetDetailRisky => 'Dangerous command. Check it before use: paste, review, then press Enter yourself.';

  @override
  String get snippetDetailNotReady => 'Fill in all variables to paste or copy.';

  @override
  String get snippetDetailCopy => 'Copy';

  @override
  String get snippetDetailEdit => 'Edit';

  @override
  String snippetCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count characters', one: '1 character');
    return 'Copied · $_temp0';
  }

  @override
  String get snippetEditorNewTitle => 'New snippet';

  @override
  String get snippetEditorEditTitle => 'Edit snippet';

  @override
  String get snippetFieldTitle => 'Title';

  @override
  String get snippetFieldTitlePlaceholder => 'E.g. Check config then reload Nginx';

  @override
  String snippetFieldCommand(String example) {
    return 'Command (multiple lines allowed; write variables as $example)';
  }

  @override
  String get snippetFieldCategory => 'Category';

  @override
  String get snippetFieldScope => 'Applies to';

  @override
  String get snippetScopeOneHost => 'One host';

  @override
  String get snippetScopePickTitle => 'Choose host';

  @override
  String get snippetFavoriteToggle => 'Mark as favorite';

  @override
  String get snippetSaved => 'Snippet saved';

  @override
  String get snippetSaveFailed => 'The snippet could not be saved. Try again.';

  @override
  String snippetDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get snippetDeleteBody => 'This snippet is permanently deleted from the device.';

  @override
  String get snippetDeleted => 'Snippet deleted';

  @override
  String get snippetDeleteFailed => 'The snippet could not be deleted. Try again.';

  @override
  String get snippetCategoryNone => 'No category';

  @override
  String get snippetsManageCategories => 'Manage categories';

  @override
  String get categoryManagerTitle => 'Manage categories';

  @override
  String get categoryManagerEmpty => 'No categories yet. Add one to group snippets.';

  @override
  String categoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count snippets', one: '1 snippet');
    return '$_temp0';
  }

  @override
  String get categoryAdd => 'New category';

  @override
  String categoryEditLabel(String name) {
    return 'Edit $name';
  }

  @override
  String categoryDeleteLabel(String name) {
    return 'Delete $name';
  }

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNewTitle => 'New category';

  @override
  String get categoryRenameTitle => 'Edit category';

  @override
  String get categoryNameTaken => 'That category name is already used.';

  @override
  String categoryNameTooLong(int max) {
    return 'Category names can be at most $max characters.';
  }

  @override
  String categoryDeleteTitle(String name) {
    return 'Delete category $name?';
  }

  @override
  String categoryDeleteBodyUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count snippets in it move',
      one: 'The 1 snippet in it moves',
    );
    return '$_temp0 to No category; snippets are not deleted.';
  }

  @override
  String get categoryDeleteBodyEmpty => 'This category is deleted from the device.';

  @override
  String get categorySaved => 'Category saved';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get categorySaveFailed => 'The category could not be saved. Try again.';

  @override
  String get categoryDeleteFailed => 'The category could not be deleted. Try again.';

  @override
  String get categoryManagerHint =>
      'Hold and drag the dot icon on the left to change the order. This order is used in the filter and the editor.';

  @override
  String categoryDragLabel(String name) {
    return 'Drag to reorder $name';
  }

  @override
  String get categoryMoveFailed => 'The category order could not be saved. Try again.';

  @override
  String get snippetDangerousTag => 'dangerous';

  @override
  String get snippetDangerousToggle => 'Mark as a dangerous command';

  @override
  String get snippetDangerousDesc => 'Each time it is used, the app warns first and asks you to confirm.';

  @override
  String get snippetDangerousDescAuto =>
      'This command is also detected as dangerous (e.g. rm -rf, dd, mkfs), so the warning still appears even with this mark off.';

  @override
  String get snippetDangerWarnTitle => 'Dangerous command';

  @override
  String get snippetDangerWarnBody =>
      'This command can damage data or services on the server if misused. Check its contents before copying and running it.';

  @override
  String get snippetDangerWarnConfirm => 'Copy anyway';

  @override
  String get snippetsSort => 'Sort snippets';

  @override
  String get snippetsSortDone => 'Done sorting';

  @override
  String get snippetsSortHint =>
      'Hold and drag the dot icon on the left to reorder snippets. All snippets are shown while sorting.';

  @override
  String snippetsSortDragLabel(String title) {
    return 'Drag to reorder $title';
  }

  @override
  String get snippetMoveFailed => 'The snippet order could not be saved. Try again.';

  @override
  String snippetDeleteLabel(String title) {
    return 'Delete $title';
  }

  @override
  String snippetPasteTo(String target) {
    return 'Paste into $target';
  }

  @override
  String get snippetPasteRun => 'Paste & run';

  @override
  String snippetPasted(String target) {
    return 'Pasted into $target · not run yet';
  }

  @override
  String snippetRan(String target) {
    return 'Ran in $target';
  }

  @override
  String get snippetDangerWarnPaste => 'Paste anyway';

  @override
  String get keySnippetsAria => 'Snippets';

  @override
  String get snippetPickerEmpty => 'No snippets for this host yet. Create one in the Snippets tab.';

  @override
  String get snippetPanelManage => 'Manage all';

  @override
  String get navSettingsUpdate => 'Settings, update available';

  @override
  String get settingsUpdateSection => 'Updates';

  @override
  String get updateRowLabel => 'App updates';

  @override
  String get updateStatusIdle => 'Not checked yet';

  @override
  String get updateStatusChecking => 'Checking…';

  @override
  String get updateStatusUpToDate => 'Up to date';

  @override
  String get updateStatusNoRelease => 'No release on GitHub yet';

  @override
  String updateStatusAvailable(String version) {
    return 'Version $version available';
  }

  @override
  String updateStatusDownloading(String version) {
    return 'Downloading version $version';
  }

  @override
  String updateStatusReady(String version) {
    return 'Version $version ready to install';
  }

  @override
  String get updateStatusCheckFailed => 'Check failed';

  @override
  String updateStatusDownloadFailed(String version) {
    return 'Failed to download version $version';
  }

  @override
  String get updateStatusInstallFailed => 'Failed to open the installer';

  @override
  String get updateFailureNetwork => 'Cannot reach GitHub. Check your connection and try again.';

  @override
  String get updateFailureServer => 'GitHub is refusing requests right now. Try again later.';

  @override
  String get updateFailureBadRelease => 'The latest release has no manifest this app can read.';

  @override
  String get updateFailureChecksum =>
      'The downloaded file does not match the release checksum, so it was not installed.';

  @override
  String get updateFailureStorage => 'The file could not be saved. Free up storage and try again.';

  @override
  String get updateFailureInstall => 'The Android installer could not be opened. Try again.';

  @override
  String get updateCheck => 'Check';

  @override
  String get updateRetry => 'Try again';

  @override
  String get updateDownload => 'Download and install';

  @override
  String get updateCancel => 'Cancel download';

  @override
  String get updateInstall => 'Install';

  @override
  String updateSize(String size) {
    return 'Size $size';
  }

  @override
  String updateProgress(String received, String total) {
    return '$received of $total';
  }

  @override
  String get updateNotesLabel => 'Release notes';

  @override
  String get updateInstallNote =>
      'Android will ask for confirmation. Hosts, snippets, and the vault stay because the app is updated, not reinstalled.';

  @override
  String get updatePermissionTitle => 'Allow installs from TermUL';

  @override
  String get updatePermissionBody =>
      'Turn on \"Allow from this source\" for TermUL, then come back and tap Install again.';

  @override
  String get updatePermissionOpen => 'Open settings';

  @override
  String updateVersionFooter(String name, int build) {
    return 'TermUL Mobile $name · build $build';
  }

  @override
  String get updateFailureSignature => 'The release signature is invalid, so the update was rejected.';

  @override
  String get updateFailureSigner =>
      'This APK is signed with a different key or is not for this app, so it was not installed.';

  @override
  String get updateAutoCheckLabel => 'Check for updates automatically';

  @override
  String get updateAutoCheckDesc => 'When the app opens and every 12 hours while it is open. Installing stays manual.';

  @override
  String whatsNewTitle(String version) {
    return 'What\'s new in $version';
  }

  @override
  String get settingsSftpEditorSection => 'SFTP editor';

  @override
  String get settingsSftpEditorLabel => 'File editor';

  @override
  String get settingsSftpEditorDesc => 'Allow server files to be opened and edited in the app';

  @override
  String get settingsSftpExtensionsLabel => 'Editable file extensions';

  @override
  String get settingsSftpExtensionsDesc => 'The Edit action appears for a single file whose extension is in this list.';

  @override
  String get settingsSftpExtensionInput => 'New extension';

  @override
  String get settingsSftpExtensionPlaceholder => 'Example: *.yaml';

  @override
  String get settingsSftpExtensionHelper => 'Use a pattern like *.yaml. Tap the delete button to remove an extension.';

  @override
  String get settingsSftpExtensionAdd => 'Add';

  @override
  String settingsSftpExtensionRemove(String extension) {
    return 'Remove $extension';
  }

  @override
  String get settingsSftpExtensionInvalid => 'Enter an extension like *.yaml.';

  @override
  String get settingsSftpExtensionExists => 'That extension already exists.';

  @override
  String get settingsSftpExtensionEmpty => 'No extensions yet. No files can be edited.';

  @override
  String get sftpEditAction => 'Edit';

  @override
  String get sftpEditorTitle => 'Edit file';

  @override
  String get sftpEditorLoading => 'Reading file…';

  @override
  String get sftpEditorLoadFailed => 'The file cannot be opened. Check permissions and the SFTP connection.';

  @override
  String get sftpEditorTooLarge => 'The file exceeds the 1 MB editor limit.';

  @override
  String get sftpEditorNotText => 'The file is not editable UTF-8 text.';

  @override
  String get sftpEditorSaveAction => 'Save';

  @override
  String get sftpEditorSaving => 'Saving…';

  @override
  String get sftpEditorSaved => 'Saved and uploaded';

  @override
  String get sftpEditorUnsaved => 'Changes not uploaded yet';

  @override
  String get sftpEditorSaveFailed => 'Changes could not be saved. The original file on the server is kept.';

  @override
  String get sftpEditorConnectionLost => 'The SFTP connection was lost. Reconnect before saving.';

  @override
  String get sftpEditorLeaveTitle => 'Discard changes?';

  @override
  String get sftpEditorLeaveBody => 'Unsaved changes will be lost.';

  @override
  String get sftpEditorLeaveAction => 'Discard changes';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keyInsert => 'Insert';

  @override
  String get keyDelete => 'Delete';

  @override
  String get keyCtrlZ => 'Ctrl Z, suspend process';

  @override
  String get keyCtrlL => 'Ctrl L, clear screen';

  @override
  String get keyCtrlR => 'Ctrl R, search history';

  @override
  String get keyCtrlA => 'Ctrl A, start of line';

  @override
  String get keyCtrlE => 'Ctrl E, end of line';

  @override
  String get keyCtrlW => 'Ctrl W, delete word';

  @override
  String get keyCtrlU => 'Ctrl U, delete line';

  @override
  String get keyCtrlK => 'Ctrl K, delete to end of line';

  @override
  String get keyCtrlB => 'Ctrl B, tmux prefix';

  @override
  String get keyCtrlX => 'Ctrl X';

  @override
  String get settingsQuickKeysLabel => 'Quick keys';

  @override
  String settingsQuickKeysSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count keys', one: '1 key');
    return '2 rows · $_temp0';
  }

  @override
  String get quickKeysTitle => 'Quick keys';

  @override
  String get quickKeysPreviewLabel => 'Quick key bar preview';

  @override
  String get quickKeysFixedNote =>
      'The first seven columns are visible without scrolling; the rest scroll together with both rows.';

  @override
  String quickKeysRow(int n) {
    return 'Row $n';
  }

  @override
  String quickKeysCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get quickKeysEmptyRow => 'This row is empty.';

  @override
  String get quickKeysAdd => 'Add key';

  @override
  String get quickKeysFull => 'Row full';

  @override
  String quickKeysRemove(String name) {
    return 'Remove $name';
  }

  @override
  String quickKeysDragLabel(String name) {
    return 'Drag to reorder $name';
  }

  @override
  String quickKeysAddTitle(int n) {
    return 'Add to row $n';
  }

  @override
  String get quickKeysAddHint => 'Keys already used in either row are dimmed.';

  @override
  String quickKeysUsed(String name) {
    return '$name, already used';
  }

  @override
  String get quickKeysGroupAction => 'Modifiers and actions';

  @override
  String get quickKeysGroupNav => 'Navigation';

  @override
  String get quickKeysGroupCtrl => 'Ctrl shortcuts';

  @override
  String get quickKeysGroupSymbol => 'Symbols';

  @override
  String get terminalMenuTitle => 'Terminal';

  @override
  String terminalMenuTarget(String target, int lines) {
    String _temp0 = intl.Intl.pluralLogic(lines, locale: localeName, other: '$lines lines', one: '1 line');
    return '$target · $_temp0';
  }

  @override
  String get terminalMenuSelect => 'Select text';

  @override
  String get terminalMenuCopyAll => 'Copy all';

  @override
  String get terminalMenuPaste => 'Paste';

  @override
  String get terminalMenuPasteEmpty => 'Paste, clipboard is empty';

  @override
  String get terminalMenuSnippets => 'Snippets';

  @override
  String get terminalMenuClipboard => 'Clipboard:';

  @override
  String get terminalMenuSave => 'Save transcript';

  @override
  String get terminalMenuSaveBody => 'The whole scrollback as .txt in Downloads/TermUL';

  @override
  String get terminalMenuShare => 'Share transcript';

  @override
  String get terminalMenuShareBody => 'Send through another app on the phone';

  @override
  String get terminalMenuKeepOn => 'Keep screen on';

  @override
  String get terminalMenuKeepOnOn => 'On while this terminal is open';

  @override
  String get terminalMenuKeepOnOff => 'Off; the screen turns off per the phone settings';

  @override
  String get terminalMenuClear => 'Clear screen';

  @override
  String get terminalMenuClearBody => 'Scrollback on the phone is deleted; the session on the server keeps running';

  @override
  String get terminalMenuClearUnavailable => 'Not available while a full-screen program is running (vim, htop)';

  @override
  String get terminalKeepOnChip => 'on';

  @override
  String get terminalKeepOnChipAria => 'Keep screen on';

  @override
  String get selectionGuideStart => 'Drag the handle to the start of the selection';

  @override
  String get selectionGuideEnd => 'Now drag to the end of the selection';

  @override
  String selectionGuideStep(int step, int total) {
    return '$step/$total';
  }

  @override
  String terminalCopiedLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lines', one: '1 line');
    return 'Copied · $_temp0';
  }

  @override
  String get terminalTranscriptEmpty => 'The terminal is still empty';

  @override
  String terminalTranscriptSaved(String location, String name) {
    return 'Saved to $location · $name';
  }

  @override
  String get terminalTranscriptSaveFailed => 'The transcript could not be saved';

  @override
  String get terminalTranscriptShareFailed => 'The share menu could not be opened';

  @override
  String get terminalTranscriptShareTitle => 'Share transcript';

  @override
  String get terminalCleared => 'Screen cleared';

  @override
  String updateDownloadNotificationTitle(String version) {
    return 'Downloading TermUL $version';
  }

  @override
  String updateReadyNotificationTitle(String version) {
    return 'TermUL $version downloaded';
  }

  @override
  String get updateReadyNotificationText => 'Open TermUL to verify and install.';

  @override
  String get updateNotificationChannel => 'Updates';

  @override
  String get updateBackgroundNote => 'The download keeps running even if the app is closed.';

  @override
  String get updateVerifying => 'Verifying file…';

  @override
  String get sessionGroupActive => 'Active';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageSystem => 'Follow system';

  @override
  String get languageNameId => 'Indonesia';

  @override
  String get languageNameEn => 'English';

  @override
  String get settingsLanguageHint =>
      'Follow system uses Bahasa Indonesia if the phone language is Indonesian, otherwise English.';

  @override
  String get importErrorTooLarge => 'The file is too large for a profile list.';

  @override
  String get importErrorNotText => 'The file is not text.';

  @override
  String get importErrorNotJson => 'The file is not valid JSON.';

  @override
  String get importErrorNotProfileList => 'The file is not a TermUL profile list.';

  @override
  String get importErrorNoProfiles => 'The file has no \"profiles\" list.';

  @override
  String get importRejectNotObject => 'Entry is not an object';

  @override
  String get importRejectDuplicateId => 'Duplicate id in the file';

  @override
  String get importRejectInvalid => 'Invalid profile data';

  @override
  String get hostLastUsedJustNow => 'Last used a few seconds ago';

  @override
  String hostLastUsedSeconds(int count) {
    return 'Last used $count seconds ago';
  }

  @override
  String hostLastUsedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes', one: '1 minute');
    return 'Last used $_temp0 ago';
  }

  @override
  String hostLastUsedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours', one: '1 hour');
    return 'Last used $_temp0 ago';
  }

  @override
  String hostLastUsedAt(String time) {
    return 'Last used $time';
  }

  @override
  String get snippetsManage => 'Manage snippets';

  @override
  String get snippetsImport => 'Import snippets';

  @override
  String get snippetsExport => 'Export snippets';

  @override
  String get snippetsExportSaved => 'Snippets saved to the device';

  @override
  String get snippetsExportFailed => 'Snippets could not be exported. Try again.';

  @override
  String snippetsImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count snippets', one: '1 snippet');
    return '$_temp0 imported';
  }

  @override
  String get snippetsImportFailed => 'The snippet file is invalid or could not be read.';

  @override
  String sessionGroupAllLabel(int count) {
    return 'All sessions, $count more';
  }

  @override
  String sessionGroupAllTitle(int count) {
    return 'All sessions ($count)';
  }

  @override
  String get settingsSftpSection => 'SFTP';

  @override
  String get settingsGeneralSection => 'General';

  @override
  String get settingsAboutSection => 'About';

  @override
  String settingsTerminalSummary(int px, String cursor) {
    return '$px px · Cursor: $cursor';
  }

  @override
  String settingsSftpSummaryOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count extensions', one: '1 extension');
    return 'Editor on · $_temp0';
  }

  @override
  String get settingsSftpSummaryOff => 'Editor off';

  @override
  String get settingsConnectionSummaryKeepAlive => 'Stays connected in background';

  @override
  String get settingsConnectionSummaryAuto => 'Reconnects automatically';

  @override
  String get settingsConnectionSummaryManual => 'Reconnect manually';

  @override
  String get settingsSecuritySummaryLocked => 'Vault locks';

  @override
  String get settingsSecuritySummaryOpen => 'Vault never locks';

  @override
  String settingsGeneralSummary(String language) {
    return 'Language: $language';
  }

  @override
  String settingsAboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAboutUpdateAvailable => 'Update available';
}
