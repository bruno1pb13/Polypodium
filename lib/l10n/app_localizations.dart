import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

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
    Locale('pt')
  ];

  /// No description provided for @navMyPlants.
  ///
  /// In en, this message translates to:
  /// **'My Plants'**
  String get navMyPlants;

  /// No description provided for @navAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get navSpecies;

  /// No description provided for @navLocations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get navLocations;

  /// No description provided for @navSoils.
  ///
  /// In en, this message translates to:
  /// **'Soils'**
  String get navSoils;

  /// No description provided for @navDefensivos.
  ///
  /// In en, this message translates to:
  /// **'Pesticides'**
  String get navDefensivos;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get requiredField;

  /// No description provided for @requiredShort.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredShort;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @defaultValue.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultValue;

  /// No description provided for @notInformed.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notInformed;

  /// No description provided for @notAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed.'**
  String get notAllowed;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @migrate.
  ///
  /// In en, this message translates to:
  /// **'Migrate'**
  String get migrate;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @positiveNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number'**
  String get positiveNumberRequired;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get nameRequired;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introGetStarted;

  /// No description provided for @introWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Polypodium'**
  String get introWelcomeTitle;

  /// No description provided for @introWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A care journal for your plant collection: what each one needs, everything you\'ve done for it and when it\'s time to water, all in one place. Getting started takes less than a minute.'**
  String get introWelcomeBody;

  /// No description provided for @introRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Watering reminders'**
  String get introRemindersTitle;

  /// No description provided for @introRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when it\'s time to water, following each plant\'s own schedule, at the time of day you choose.'**
  String get introRemindersBody;

  /// No description provided for @introRemindersTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get introRemindersTimeLabel;

  /// No description provided for @introRemindersEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get introRemindersEnable;

  /// No description provided for @introRemindersEnabled.
  ///
  /// In en, this message translates to:
  /// **'Reminders on!'**
  String get introRemindersEnabled;

  /// No description provided for @introRemindersLaterNote.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get introRemindersLaterNote;

  /// Date pattern used for dates embedded in persisted history notes
  ///
  /// In en, this message translates to:
  /// **'M/d/yyyy'**
  String get dateFormatPattern;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day} other{{days} days}}'**
  String daysCount(int days);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorGeneric(String error);

  /// No description provided for @syncDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 update synced} other{{count} updates synced}}'**
  String syncDownloaded(int count);

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server — using local data'**
  String get syncOffline;

  /// No description provided for @syncEssentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading your garden'**
  String get syncEssentialsTitle;

  /// No description provided for @syncEssentialsBody.
  ///
  /// In en, this message translates to:
  /// **'Plants, species and locations first. The history keeps coming in the background afterwards.'**
  String get syncEssentialsBody;

  /// No description provided for @syncInBackground.
  ///
  /// In en, this message translates to:
  /// **'Syncing in the background — data may be incomplete'**
  String get syncInBackground;

  /// No description provided for @syncProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String syncProgressCount(int done, int total);

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get pendingSync;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @allSynced.
  ///
  /// In en, this message translates to:
  /// **'Everything synced'**
  String get allSynced;

  /// No description provided for @pendingEventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} pending event} other{{count} pending events}}'**
  String pendingEventsCount(int count);

  /// No description provided for @autoSync.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync'**
  String get autoSync;

  /// No description provided for @autoSyncOnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every 5 minutes (30 in battery saver on Android)'**
  String get autoSyncOnSubtitle;

  /// No description provided for @autoSyncOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Disabled — sync manually'**
  String get autoSyncOffSubtitle;

  /// No description provided for @localWorkspaceNoSync.
  ///
  /// In en, this message translates to:
  /// **'Garden on this device only, no syncing'**
  String get localWorkspaceNoSync;

  /// No description provided for @manageWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'Manage gardens'**
  String get manageWorkspaces;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorSyncReceive.
  ///
  /// In en, this message translates to:
  /// **'Error receiving data from the server'**
  String get errorSyncReceive;

  /// No description provided for @errorSyncSend.
  ///
  /// In en, this message translates to:
  /// **'Error sending data to the server'**
  String get errorSyncSend;

  /// No description provided for @errorNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Not authenticated'**
  String get errorNotAuthenticated;

  /// No description provided for @errorServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Server unavailable or invalid URL'**
  String get errorServerUnavailable;

  /// No description provided for @errorAdminForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have administrator permission.'**
  String get errorAdminForbidden;

  /// No description provided for @errorLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to sign in'**
  String get errorLoginFailed;

  /// No description provided for @errorRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create account'**
  String get errorRegisterFailed;

  /// No description provided for @errorServerCommunication.
  ///
  /// In en, this message translates to:
  /// **'Error communicating with the server'**
  String get errorServerCommunication;

  /// No description provided for @errorSpeciesInUse.
  ///
  /// In en, this message translates to:
  /// **'A species with linked plants cannot be deleted.'**
  String get errorSpeciesInUse;

  /// No description provided for @errorSoilInUse.
  ///
  /// In en, this message translates to:
  /// **'A soil with linked plants cannot be deleted.'**
  String get errorSoilInUse;

  /// No description provided for @locationUnsupportedPlatform.
  ///
  /// In en, this message translates to:
  /// **'Geolocation is not supported on Linux desktop.'**
  String get locationUnsupportedPlatform;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'GPS is turned off. Enable it and try again.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied. Enable it in the device settings.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationFetchError.
  ///
  /// In en, this message translates to:
  /// **'Could not get the location: {error}'**
  String locationFetchError(String error);

  /// No description provided for @galleryPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission to access the gallery was denied'**
  String get galleryPermissionDenied;

  /// No description provided for @imageSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Image saved to gallery'**
  String get imageSavedToGallery;

  /// No description provided for @imageSaveError.
  ///
  /// In en, this message translates to:
  /// **'Error saving image: {error}'**
  String imageSaveError(String error);

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Error sharing: {error}'**
  String shareError(String error);

  /// No description provided for @saveToGallery.
  ///
  /// In en, this message translates to:
  /// **'Save to gallery'**
  String get saveToGallery;

  /// No description provided for @irrigationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get irrigationChannelName;

  /// No description provided for @irrigationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Watering reminders for your plants'**
  String get irrigationChannelDescription;

  /// No description provided for @irrigationNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to water! 🌿'**
  String get irrigationNotificationTitle;

  /// No description provided for @irrigationNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{nickname} needs to be watered today.'**
  String irrigationNotificationBody(String nickname);

  /// No description provided for @irrigationNotificationBodyMany.
  ///
  /// In en, this message translates to:
  /// **'{count} plants need watering today: {names}.'**
  String irrigationNotificationBodyMany(int count, String names);

  /// No description provided for @irrigationNotificationBodyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} plants need water today.'**
  String irrigationNotificationBodyCount(int count);

  /// No description provided for @pesticideChannelName.
  ///
  /// In en, this message translates to:
  /// **'Pesticides'**
  String get pesticideChannelName;

  /// No description provided for @pesticideChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Pesticide reapplication reminders'**
  String get pesticideChannelDescription;

  /// No description provided for @pesticideNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to reapply! 🧪'**
  String get pesticideNotificationTitle;

  /// No description provided for @pesticideNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{nickname} needs a pesticide reapplication today.'**
  String pesticideNotificationBody(String nickname);

  /// No description provided for @pesticideNotificationBodyMany.
  ///
  /// In en, this message translates to:
  /// **'{count} plants need reapplication today: {names}.'**
  String pesticideNotificationBodyMany(int count, String names);

  /// No description provided for @pesticideNotificationBodyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} plants need reapplication today.'**
  String pesticideNotificationBodyCount(int count);

  /// No description provided for @notificationActionWatered.
  ///
  /// In en, this message translates to:
  /// **'Watered'**
  String get notificationActionWatered;

  /// No description provided for @notificationActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Remind in 3 h'**
  String get notificationActionSnooze;

  /// No description provided for @careChannelName.
  ///
  /// In en, this message translates to:
  /// **'Other reminders'**
  String get careChannelName;

  /// No description provided for @careChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Recurring fertilizing, pruning and other care reminders'**
  String get careChannelDescription;

  /// No description provided for @careNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {type} {emoji}'**
  String careNotificationTitle(String type, String emoji);

  /// No description provided for @careNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Due today for {nickname}.'**
  String careNotificationBody(String nickname);

  /// No description provided for @careNotificationBodyMany.
  ///
  /// In en, this message translates to:
  /// **'Due today for {count} plants: {names}.'**
  String careNotificationBodyMany(int count, String names);

  /// No description provided for @careNotificationBodyCount.
  ///
  /// In en, this message translates to:
  /// **'Due today for {count} plants.'**
  String careNotificationBodyCount(int count);

  /// No description provided for @remindersSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersSectionTitle;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recurring reminders. Add one here, or fill in \"Repeat every\" when recording fertilizing, pruning, repotting or pesticide.'**
  String get remindersEmpty;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @reminderTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get reminderTypeLabel;

  /// No description provided for @reminderIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Every how many days'**
  String get reminderIntervalLabel;

  /// No description provided for @reminderIntervalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of days between 1 and 365'**
  String get reminderIntervalInvalid;

  /// No description provided for @reminderEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get reminderEnabledLabel;

  /// No description provided for @reminderPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get reminderPaused;

  /// No description provided for @reminderEvery.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Every day} other{Every {days} days}}'**
  String reminderEvery(int days);

  /// No description provided for @reminderNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String reminderNextDate(String date);

  /// No description provided for @reminderOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Overdue by {days} day} other{Overdue by {days} days}}'**
  String reminderOverdue(int days);

  /// No description provided for @reminderLastDone.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String reminderLastDone(String date);

  /// No description provided for @reminderNeverDone.
  ///
  /// In en, this message translates to:
  /// **'Not recorded yet'**
  String get reminderNeverDone;

  /// No description provided for @agendaOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get agendaOverdue;

  /// No description provided for @agendaToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get agendaToday;

  /// No description provided for @agendaNextDays.
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String agendaNextDays(int days);

  /// No description provided for @agendaTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get agendaTomorrow;

  /// No description provided for @agendaRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get agendaRecord;

  /// No description provided for @agendaPesticideTask.
  ///
  /// In en, this message translates to:
  /// **'Pesticide reapplication'**
  String get agendaPesticideTask;

  /// No description provided for @agendaAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up! 🌿'**
  String get agendaAllCaughtUp;

  /// No description provided for @agendaAllCaughtUpHint.
  ///
  /// In en, this message translates to:
  /// **'No care due in the next {days} days.'**
  String agendaAllCaughtUpHint(int days);

  /// Home-screen widget header: overdue plus due-today tasks.
  ///
  /// In en, this message translates to:
  /// **'{count} due today'**
  String homeWidgetDueCount(int count);

  /// No description provided for @homeWidgetOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days} d late'**
  String homeWidgetOverdue(int days);

  /// No description provided for @homeWidgetToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get homeWidgetToday;

  /// No description provided for @homeWidgetMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String homeWidgetMore(int count);

  /// No description provided for @deleteReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder?'**
  String get deleteReminderTitle;

  /// No description provided for @deleteReminderBody.
  ///
  /// In en, this message translates to:
  /// **'The diary entries are kept; only the reminder is removed.'**
  String get deleteReminderBody;

  /// No description provided for @historyPlantAdded.
  ///
  /// In en, this message translates to:
  /// **'Plant added to the system:'**
  String get historyPlantAdded;

  /// No description provided for @historyFieldNickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get historyFieldNickname;

  /// No description provided for @historyFieldSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get historyFieldSpecies;

  /// No description provided for @historyFieldSoil.
  ///
  /// In en, this message translates to:
  /// **'Soil'**
  String get historyFieldSoil;

  /// No description provided for @historyFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get historyFieldLocation;

  /// No description provided for @historyFieldAcquisitionDate.
  ///
  /// In en, this message translates to:
  /// **'Acquisition date'**
  String get historyFieldAcquisitionDate;

  /// No description provided for @historyFieldWateringFrequency.
  ///
  /// In en, this message translates to:
  /// **'Watering frequency'**
  String get historyFieldWateringFrequency;

  /// No description provided for @historyAcquiredOn.
  ///
  /// In en, this message translates to:
  /// **'Acquired on'**
  String get historyAcquiredOn;

  /// No description provided for @historyCustomWatering.
  ///
  /// In en, this message translates to:
  /// **'Custom watering: {days}'**
  String historyCustomWatering(String days);

  /// No description provided for @historyUpdatedHeader.
  ///
  /// In en, this message translates to:
  /// **'Updated information:'**
  String get historyUpdatedHeader;

  /// No description provided for @searchPlantsHint.
  ///
  /// In en, this message translates to:
  /// **'Search plants...'**
  String get searchPlantsHint;

  /// No description provided for @searchSpeciesHint.
  ///
  /// In en, this message translates to:
  /// **'Search species...'**
  String get searchSpeciesHint;

  /// No description provided for @searchSoilsHint.
  ///
  /// In en, this message translates to:
  /// **'Search soils...'**
  String get searchSoilsHint;

  /// No description provided for @searchLocationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search locations...'**
  String get searchLocationsHint;

  /// No description provided for @sortWateringNeeds.
  ///
  /// In en, this message translates to:
  /// **'Watering needs'**
  String get sortWateringNeeds;

  /// No description provided for @sortNameAZ.
  ///
  /// In en, this message translates to:
  /// **'Name (A-Z)'**
  String get sortNameAZ;

  /// No description provided for @sortNameZA.
  ///
  /// In en, this message translates to:
  /// **'Name (Z-A)'**
  String get sortNameZA;

  /// No description provided for @sortLastWatered.
  ///
  /// In en, this message translates to:
  /// **'Last watered'**
  String get sortLastWatered;

  /// No description provided for @sortDateAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get sortDateAdded;

  /// No description provided for @sortPopularNameAZ.
  ///
  /// In en, this message translates to:
  /// **'Popular Name (A-Z)'**
  String get sortPopularNameAZ;

  /// No description provided for @sortPopularNameZA.
  ///
  /// In en, this message translates to:
  /// **'Popular Name (Z-A)'**
  String get sortPopularNameZA;

  /// No description provided for @sortScientificNameAZ.
  ///
  /// In en, this message translates to:
  /// **'Scientific Name (A-Z)'**
  String get sortScientificNameAZ;

  /// No description provided for @sortScientificNameZA.
  ///
  /// In en, this message translates to:
  /// **'Scientific Name (Z-A)'**
  String get sortScientificNameZA;

  /// No description provided for @sortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewestFirst;

  /// No description provided for @sortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldestFirst;

  /// No description provided for @sortByType.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get sortByType;

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @errorLoadingPlants.
  ///
  /// In en, this message translates to:
  /// **'Error loading plants: {error}'**
  String errorLoadingPlants(String error);

  /// No description provided for @noPlantsFound.
  ///
  /// In en, this message translates to:
  /// **'No plants found'**
  String get noPlantsFound;

  /// No description provided for @noPlantsRegistered.
  ///
  /// In en, this message translates to:
  /// **'No plants registered'**
  String get noPlantsRegistered;

  /// No description provided for @allPlantsArchived.
  ///
  /// In en, this message translates to:
  /// **'All plants are archived'**
  String get allPlantsArchived;

  /// No description provided for @allPlantsArchivedHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on \"Show archived\" in the menu to see them, or tap + to add a new plant.'**
  String get allPlantsArchivedHint;

  /// No description provided for @deletePlantsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete {count} plant?} other{Delete {count} plants?}}'**
  String deletePlantsTitle(int count);

  /// No description provided for @deletePlantsBody.
  ///
  /// In en, this message translates to:
  /// **'All records of these plants will be removed.'**
  String get deletePlantsBody;

  /// No description provided for @deletePlantTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete plant?'**
  String get deletePlantTitle;

  /// No description provided for @deletePlantBody.
  ///
  /// In en, this message translates to:
  /// **'All records of this plant will be removed.'**
  String get deletePlantBody;

  /// No description provided for @deletePlantArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'To keep its diary, consider archiving it instead.'**
  String get deletePlantArchiveHint;

  /// No description provided for @deletePlantsArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'To keep their diaries, consider archiving them instead.'**
  String get deletePlantsArchiveHint;

  /// No description provided for @plantStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get plantStatusActive;

  /// No description provided for @plantStatusDead.
  ///
  /// In en, this message translates to:
  /// **'Dead'**
  String get plantStatusDead;

  /// No description provided for @plantStatusDonated.
  ///
  /// In en, this message translates to:
  /// **'Donated'**
  String get plantStatusDonated;

  /// No description provided for @plantStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get plantStatusArchived;

  /// No description provided for @plantStatusMarkDead.
  ///
  /// In en, this message translates to:
  /// **'Mark as dead'**
  String get plantStatusMarkDead;

  /// No description provided for @plantStatusMarkDonated.
  ///
  /// In en, this message translates to:
  /// **'Mark as donated'**
  String get plantStatusMarkDonated;

  /// No description provided for @plantStatusArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get plantStatusArchive;

  /// No description provided for @plantStatusReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get plantStatusReactivate;

  /// No description provided for @plantStatusChange.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get plantStatusChange;

  /// No description provided for @plantStatusSince.
  ///
  /// In en, this message translates to:
  /// **'{status} since {date}'**
  String plantStatusSince(String status, String date);

  /// No description provided for @plantInactiveHint.
  ///
  /// In en, this message translates to:
  /// **'No reminders while inactive. The diary is kept.'**
  String get plantInactiveHint;

  /// No description provided for @showArchivedPlants.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get showArchivedPlants;

  /// No description provided for @historyFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get historyFieldStatus;

  /// No description provided for @historyFieldParent.
  ///
  /// In en, this message translates to:
  /// **'Cutting of'**
  String get historyFieldParent;

  /// No description provided for @speciesSurvivalRate.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, one{Survival: {percent}% ({alive} of {total} plant)} other{Survival: {percent}% ({alive} of {total} plants)}}'**
  String speciesSurvivalRate(int total, int percent, int alive);

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} selected}}'**
  String selectedCount(int count);

  /// No description provided for @deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get deleteSelected;

  /// No description provided for @bulkEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Bulk entry'**
  String get bulkEntryButton;

  /// No description provided for @waterSelected.
  ///
  /// In en, this message translates to:
  /// **'Water selected'**
  String get waterSelected;

  /// No description provided for @bulkEntrySelected.
  ///
  /// In en, this message translates to:
  /// **'Add entry for selected'**
  String get bulkEntrySelected;

  /// No description provided for @waterAll.
  ///
  /// In en, this message translates to:
  /// **'Water all'**
  String get waterAll;

  /// No description provided for @irrigationRecordedForPlants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Watering recorded for {count} plant} other{Watering recorded for {count} plants}}'**
  String irrigationRecordedForPlants(int count);

  /// No description provided for @noPlantsAtLocation.
  ///
  /// In en, this message translates to:
  /// **'No plants at this location'**
  String get noPlantsAtLocation;

  /// No description provided for @plantsAtLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Assign this location to a plant to see it here.'**
  String get plantsAtLocationHint;

  /// No description provided for @noPlantsOfSpecies.
  ///
  /// In en, this message translates to:
  /// **'No plants of this species'**
  String get noPlantsOfSpecies;

  /// No description provided for @plantsOfSpeciesHint.
  ///
  /// In en, this message translates to:
  /// **'Add a plant of this species to see it here.'**
  String get plantsOfSpeciesHint;

  /// No description provided for @editPlant.
  ///
  /// In en, this message translates to:
  /// **'Edit plant'**
  String get editPlant;

  /// No description provided for @newPlant.
  ///
  /// In en, this message translates to:
  /// **'New plant'**
  String get newPlant;

  /// No description provided for @addPlant.
  ///
  /// In en, this message translates to:
  /// **'Add plant'**
  String get addPlant;

  /// No description provided for @sectionIdentification.
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get sectionIdentification;

  /// No description provided for @sectionCare.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get sectionCare;

  /// No description provided for @sectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get sectionDetails;

  /// No description provided for @sectionInformation.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get sectionInformation;

  /// No description provided for @sectionCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get sectionCoordinates;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @nicknameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Living room fern'**
  String get nicknameHint;

  /// No description provided for @nicknameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a nickname'**
  String get nicknameRequired;

  /// No description provided for @speciesRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a species'**
  String get speciesRequired;

  /// No description provided for @selectSpeciesFromList.
  ///
  /// In en, this message translates to:
  /// **'Select a species from the list'**
  String get selectSpeciesFromList;

  /// No description provided for @newSoilType.
  ///
  /// In en, this message translates to:
  /// **'New soil type'**
  String get newSoilType;

  /// No description provided for @newLocation.
  ///
  /// In en, this message translates to:
  /// **'New location'**
  String get newLocation;

  /// No description provided for @irrigationFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Watering frequency (days)'**
  String get irrigationFrequencyLabel;

  /// No description provided for @irrigationFrequencyShort.
  ///
  /// In en, this message translates to:
  /// **'Watering frequency'**
  String get irrigationFrequencyShort;

  /// No description provided for @irrigationFrequencyHelper.
  ///
  /// In en, this message translates to:
  /// **'If set, the app will send watering reminders.'**
  String get irrigationFrequencyHelper;

  /// No description provided for @recommendedSuffix.
  ///
  /// In en, this message translates to:
  /// **'(recommended)'**
  String get recommendedSuffix;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @acquisitionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Acquisition date'**
  String get acquisitionDateLabel;

  /// No description provided for @acquiredOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Acquired on'**
  String get acquiredOnLabel;

  /// No description provided for @plantNotFound.
  ///
  /// In en, this message translates to:
  /// **'Plant not found'**
  String get plantNotFound;

  /// No description provided for @soilLabel.
  ///
  /// In en, this message translates to:
  /// **'Soil'**
  String get soilLabel;

  /// No description provided for @needsWater.
  ///
  /// In en, this message translates to:
  /// **'Needs water!'**
  String get needsWater;

  /// No description provided for @lastWateringNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Last watering not recorded'**
  String get lastWateringNotRecorded;

  /// No description provided for @daysOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day overdue} other{{days} days overdue}}'**
  String daysOverdue(int days);

  /// No description provided for @wateredNow.
  ///
  /// In en, this message translates to:
  /// **'Watered now'**
  String get wateredNow;

  /// No description provided for @irrigationRecorded.
  ///
  /// In en, this message translates to:
  /// **'Watering recorded!'**
  String get irrigationRecorded;

  /// No description provided for @entriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entriesTitle;

  /// No description provided for @entryTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry types'**
  String get entryTypesTitle;

  /// No description provided for @filterTypes.
  ///
  /// In en, this message translates to:
  /// **'Filter types'**
  String get filterTypes;

  /// No description provided for @noEntriesFound.
  ///
  /// In en, this message translates to:
  /// **'No entries found'**
  String get noEntriesFound;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get deleteEntryTitle;

  /// No description provided for @severityMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get severityMild;

  /// No description provided for @severityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get severityModerate;

  /// No description provided for @severitySevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get severitySevere;

  /// No description provided for @severityActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get severityActive;

  /// No description provided for @pestBadge.
  ///
  /// In en, this message translates to:
  /// **'Pest'**
  String get pestBadge;

  /// No description provided for @pesticideActiveControlBadge.
  ///
  /// In en, this message translates to:
  /// **'Pest control'**
  String get pesticideActiveControlBadge;

  /// No description provided for @pesticideReapplyBadge.
  ///
  /// In en, this message translates to:
  /// **'Reapply'**
  String get pesticideReapplyBadge;

  /// No description provided for @waterBadge.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get waterBadge;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @nextPesticideApplication.
  ///
  /// In en, this message translates to:
  /// **'Next application: {date}'**
  String nextPesticideApplication(String date);

  /// No description provided for @needsPesticideApplication.
  ///
  /// In en, this message translates to:
  /// **'Apply pesticide!'**
  String get needsPesticideApplication;

  /// No description provided for @pesticideApproachingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pesticide due soon'**
  String get pesticideApproachingTitle;

  /// No description provided for @nextPesticideInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Next application in {days} day} other{Next application in {days} days}}'**
  String nextPesticideInDays(int days);

  /// No description provided for @entryTypeIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Watering'**
  String get entryTypeIrrigation;

  /// No description provided for @entryTypeFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizing'**
  String get entryTypeFertilizer;

  /// No description provided for @entryTypePruning.
  ///
  /// In en, this message translates to:
  /// **'Pruning'**
  String get entryTypePruning;

  /// No description provided for @entryTypeObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get entryTypeObservation;

  /// No description provided for @entryTypeHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get entryTypeHeight;

  /// No description provided for @entryTypeChlorosis.
  ///
  /// In en, this message translates to:
  /// **'Chlorosis'**
  String get entryTypeChlorosis;

  /// No description provided for @entryTypePest.
  ///
  /// In en, this message translates to:
  /// **'Pests'**
  String get entryTypePest;

  /// No description provided for @entryTypePesticide.
  ///
  /// In en, this message translates to:
  /// **'Pesticides'**
  String get entryTypePesticide;

  /// No description provided for @entryTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get entryTypeOther;

  /// No description provided for @entryTypeHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get entryTypeHistory;

  /// No description provided for @entryTypeRepotting.
  ///
  /// In en, this message translates to:
  /// **'Repotting'**
  String get entryTypeRepotting;

  /// No description provided for @newEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get newEntryTitle;

  /// No description provided for @newBulkEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{New entry ({count} plant)} other{New entry ({count} plants)}}'**
  String newBulkEntryTitle(int count);

  /// No description provided for @entryTypeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry type'**
  String get entryTypeCardTitle;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @noteHintIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Anything in the water? Any observations?'**
  String get noteHintIrrigation;

  /// No description provided for @noteHintFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Frequency, application method...'**
  String get noteHintFertilizer;

  /// No description provided for @noteHintPruning.
  ///
  /// In en, this message translates to:
  /// **'How was the plant before pruning?'**
  String get noteHintPruning;

  /// No description provided for @noteHintObservation.
  ///
  /// In en, this message translates to:
  /// **'How is the plant today?'**
  String get noteHintObservation;

  /// No description provided for @noteHintHeight.
  ///
  /// In en, this message translates to:
  /// **'Any observations about growth?'**
  String get noteHintHeight;

  /// No description provided for @noteHintChlorosis.
  ///
  /// In en, this message translates to:
  /// **'Which leaves are affected?'**
  String get noteHintChlorosis;

  /// No description provided for @noteHintPest.
  ///
  /// In en, this message translates to:
  /// **'Where was it found? Any treatment?'**
  String get noteHintPest;

  /// No description provided for @noteHintPesticide.
  ///
  /// In en, this message translates to:
  /// **'Where was it applied? Any reaction from the plant?'**
  String get noteHintPesticide;

  /// No description provided for @noteHintRepotting.
  ///
  /// In en, this message translates to:
  /// **'How were the roots? Was the plant divided?'**
  String get noteHintRepotting;

  /// No description provided for @noteHintDefault.
  ///
  /// In en, this message translates to:
  /// **'Optional notes...'**
  String get noteHintDefault;

  /// No description provided for @photoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoTitle;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get saveEntry;

  /// No description provided for @saveEntryForPlants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Save for {count} plant} other{Save for {count} plants}}'**
  String saveEntryForPlants(int count);

  /// No description provided for @pruningFormation.
  ///
  /// In en, this message translates to:
  /// **'Formation'**
  String get pruningFormation;

  /// No description provided for @pruningCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get pruningCleaning;

  /// No description provided for @pruningRejuvenation.
  ///
  /// In en, this message translates to:
  /// **'Rejuvenation'**
  String get pruningRejuvenation;

  /// No description provided for @pruningHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get pruningHarvest;

  /// No description provided for @pruningReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get pruningReasonHint;

  /// No description provided for @irrigationScarce.
  ///
  /// In en, this message translates to:
  /// **'Scarce'**
  String get irrigationScarce;

  /// No description provided for @irrigationScarceDesc.
  ///
  /// In en, this message translates to:
  /// **'Soil slightly moist'**
  String get irrigationScarceDesc;

  /// No description provided for @irrigationModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get irrigationModerate;

  /// No description provided for @irrigationModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'Normal watering, soil well moistened'**
  String get irrigationModerateDesc;

  /// No description provided for @irrigationIntense.
  ///
  /// In en, this message translates to:
  /// **'Intense'**
  String get irrigationIntense;

  /// No description provided for @irrigationIntenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Soaked soil / long duration'**
  String get irrigationIntenseDesc;

  /// No description provided for @irrigationIntensityHint.
  ///
  /// In en, this message translates to:
  /// **'Watering intensity (optional)'**
  String get irrigationIntensityHint;

  /// No description provided for @fertilizerProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Product(s) used — optional'**
  String get fertilizerProductsHint;

  /// No description provided for @productLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productLabel;

  /// No description provided for @productHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Growth fertilizer'**
  String get productHint;

  /// No description provided for @doseLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get doseLabel;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @pesticideProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Applied pesticide(s)'**
  String get pesticideProductsHint;

  /// No description provided for @pesticideDoseLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose/Amount'**
  String get pesticideDoseLabel;

  /// No description provided for @pesticideDoseHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: 2ml/L'**
  String get pesticideDoseHint;

  /// No description provided for @addDefensivo.
  ///
  /// In en, this message translates to:
  /// **'Add pesticide'**
  String get addDefensivo;

  /// No description provided for @defensivoRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a pesticide'**
  String get defensivoRequired;

  /// No description provided for @pesticideRecurrenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat application in (optional)'**
  String get pesticideRecurrenceLabel;

  /// No description provided for @pesticideRecurrenceHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to skip the reapplication reminder.'**
  String get pesticideRecurrenceHint;

  /// No description provided for @entryReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (optional)'**
  String get entryReminderLabel;

  /// No description provided for @entryReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Creates or updates this care\'s reminder, shown under Reminders and in the agenda. Leave blank to keep it as is.'**
  String get entryReminderHint;

  /// No description provided for @pesticideReminderInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Pesticide reapplication'**
  String get pesticideReminderInfoTitle;

  /// No description provided for @pesticideReminderInfoBody.
  ///
  /// In en, this message translates to:
  /// **'This reminder comes from the latest pesticide entry. To change it, record a new application with another interval, or with none to end it.'**
  String get pesticideReminderInfoBody;

  /// No description provided for @pesticideReminderRecord.
  ///
  /// In en, this message translates to:
  /// **'Record application'**
  String get pesticideReminderRecord;

  /// No description provided for @daysSuffix.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysSuffix;

  /// No description provided for @healthScoreHint.
  ///
  /// In en, this message translates to:
  /// **'Plant health score (optional)'**
  String get healthScoreHint;

  /// No description provided for @healthCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get healthCritical;

  /// No description provided for @healthBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get healthBad;

  /// No description provided for @healthRegular.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get healthRegular;

  /// No description provided for @healthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get healthGood;

  /// No description provided for @healthExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get healthExcellent;

  /// No description provided for @healthSummary.
  ///
  /// In en, this message translates to:
  /// **'Health {score}/5'**
  String healthSummary(int score);

  /// No description provided for @heightSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Plant height'**
  String get heightSectionTitle;

  /// No description provided for @heightCmLabel.
  ///
  /// In en, this message translates to:
  /// **'Height in cm'**
  String get heightCmLabel;

  /// No description provided for @heightHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: 32.5'**
  String get heightHint;

  /// No description provided for @heightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid height in cm'**
  String get heightInvalid;

  /// No description provided for @heightMeasureHint.
  ///
  /// In en, this message translates to:
  /// **'Measure from soil level to the tallest leaf.'**
  String get heightMeasureHint;

  /// No description provided for @severitySelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select the severity *'**
  String get severitySelectHint;

  /// No description provided for @chlorosisCured.
  ///
  /// In en, this message translates to:
  /// **'Cured'**
  String get chlorosisCured;

  /// No description provided for @chlorosisCuredDesc.
  ///
  /// In en, this message translates to:
  /// **'Plant with no active chlorosis'**
  String get chlorosisCuredDesc;

  /// No description provided for @chlorosisMildDesc.
  ///
  /// In en, this message translates to:
  /// **'Few yellowing leaves'**
  String get chlorosisMildDesc;

  /// No description provided for @chlorosisModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'Several leaves affected'**
  String get chlorosisModerateDesc;

  /// No description provided for @chlorosisSevereDesc.
  ///
  /// In en, this message translates to:
  /// **'Most leaves affected'**
  String get chlorosisSevereDesc;

  /// No description provided for @pestTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pest type'**
  String get pestTypeLabel;

  /// No description provided for @pestTypeHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Mealybug, Aphid, Mite...'**
  String get pestTypeHint;

  /// No description provided for @pestTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the pest type'**
  String get pestTypeRequired;

  /// No description provided for @pestSeverityHint.
  ///
  /// In en, this message translates to:
  /// **'Infestation severity *'**
  String get pestSeverityHint;

  /// No description provided for @pestEradicated.
  ///
  /// In en, this message translates to:
  /// **'Eradicated'**
  String get pestEradicated;

  /// No description provided for @pestEradicatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Plant free of pests'**
  String get pestEradicatedDesc;

  /// No description provided for @pestMildDesc.
  ///
  /// In en, this message translates to:
  /// **'Few individuals / small area'**
  String get pestMildDesc;

  /// No description provided for @pestModerateDesc.
  ///
  /// In en, this message translates to:
  /// **'Several areas affected'**
  String get pestModerateDesc;

  /// No description provided for @pestSevereDesc.
  ///
  /// In en, this message translates to:
  /// **'Widespread infestation'**
  String get pestSevereDesc;

  /// No description provided for @productsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} product} other{{count} products}}'**
  String productsCount(int count);

  /// No description provided for @viewDiary.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get viewDiary;

  /// No description provided for @viewCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get viewCharts;

  /// No description provided for @viewPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get viewPhotos;

  /// No description provided for @chartGrowthTitle.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get chartGrowthTitle;

  /// No description provided for @chartHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Overall health'**
  String get chartHealthTitle;

  /// No description provided for @chartWateringTitle.
  ///
  /// In en, this message translates to:
  /// **'Watering regularity'**
  String get chartWateringTitle;

  /// No description provided for @chartNeedTwoHeights.
  ///
  /// In en, this message translates to:
  /// **'Record the height at least twice to see the growth curve.'**
  String get chartNeedTwoHeights;

  /// No description provided for @chartNeedTwoHealth.
  ///
  /// In en, this message translates to:
  /// **'Record observations with a health score to see the trend.'**
  String get chartNeedTwoHealth;

  /// No description provided for @chartNeedTwoWaterings.
  ///
  /// In en, this message translates to:
  /// **'Record at least two waterings to see the intervals.'**
  String get chartNeedTwoWaterings;

  /// No description provided for @chartsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No chart data yet. Log heights, health scores and waterings in the diary.'**
  String get chartsEmpty;

  /// No description provided for @photosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos in the entries yet. Add photos to entries to build the visual timeline.'**
  String get photosEmpty;

  /// No description provided for @chartWateringSummary.
  ///
  /// In en, this message translates to:
  /// **'Average: every {avg} days · Ideal: every {ideal} days'**
  String chartWateringSummary(String avg, int ideal);

  /// No description provided for @chartWateringAvgOnly.
  ///
  /// In en, this message translates to:
  /// **'Average: every {avg} days'**
  String chartWateringAvgOnly(String avg);

  /// No description provided for @chartIdealLabel.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get chartIdealLabel;

  /// No description provided for @editSpecies.
  ///
  /// In en, this message translates to:
  /// **'Edit species'**
  String get editSpecies;

  /// No description provided for @newSpecies.
  ///
  /// In en, this message translates to:
  /// **'New species'**
  String get newSpecies;

  /// No description provided for @addSpecies.
  ///
  /// In en, this message translates to:
  /// **'Add species'**
  String get addSpecies;

  /// No description provided for @popularNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Popular name'**
  String get popularNameLabel;

  /// No description provided for @scientificNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Scientific name'**
  String get scientificNameLabel;

  /// No description provided for @scientificNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Nephrolepis exaltata'**
  String get scientificNameHint;

  /// No description provided for @defaultIrrigationFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Default watering frequency (days)'**
  String get defaultIrrigationFrequencyLabel;

  /// No description provided for @recommendedSoils.
  ///
  /// In en, this message translates to:
  /// **'Recommended soils'**
  String get recommendedSoils;

  /// No description provided for @speciesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get speciesFieldLabel;

  /// No description provided for @speciesSearchFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Search the official or local database...'**
  String get speciesSearchFieldHint;

  /// No description provided for @noSpeciesFound.
  ///
  /// In en, this message translates to:
  /// **'No species found'**
  String get noSpeciesFound;

  /// No description provided for @noSpeciesRegistered.
  ///
  /// In en, this message translates to:
  /// **'No species registered'**
  String get noSpeciesRegistered;

  /// No description provided for @deleteSpeciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete species?'**
  String get deleteSpeciesTitle;

  /// No description provided for @floraBrasilBanner.
  ///
  /// In en, this message translates to:
  /// **'Using official data from Flora e Funga do Brasil (JBRJ).'**
  String get floraBrasilBanner;

  /// No description provided for @totalSpeciesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Total species available: {count}'**
  String totalSpeciesAvailable(String count);

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update: {date}'**
  String lastUpdate(String date);

  /// No description provided for @downloadUpdatedDataset.
  ///
  /// In en, this message translates to:
  /// **'Download updated version (JBRJ)'**
  String get downloadUpdatedDataset;

  /// No description provided for @datasetDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Starting download of the official dataset...'**
  String get datasetDownloadStarted;

  /// No description provided for @datasetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Dataset updated successfully!'**
  String get datasetUpdated;

  /// No description provided for @datasetUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Error updating: {error}'**
  String datasetUpdateError(String error);

  /// No description provided for @speciesCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Species care'**
  String get speciesCareTitle;

  /// No description provided for @lightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightLabel;

  /// No description provided for @lightFullSun.
  ///
  /// In en, this message translates to:
  /// **'Full sun'**
  String get lightFullSun;

  /// No description provided for @lightPartialShade.
  ///
  /// In en, this message translates to:
  /// **'Partial shade'**
  String get lightPartialShade;

  /// No description provided for @lightIndirectBright.
  ///
  /// In en, this message translates to:
  /// **'Bright indirect light'**
  String get lightIndirectBright;

  /// No description provided for @lightShade.
  ///
  /// In en, this message translates to:
  /// **'Shade'**
  String get lightShade;

  /// No description provided for @humidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidityLabel;

  /// No description provided for @humidityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get humidityLow;

  /// No description provided for @humidityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get humidityMedium;

  /// No description provided for @humidityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get humidityHigh;

  /// No description provided for @petToxicityLabel.
  ///
  /// In en, this message translates to:
  /// **'Pet toxicity'**
  String get petToxicityLabel;

  /// No description provided for @petToxicityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get petToxicityUnknown;

  /// No description provided for @petToxicityNonToxic.
  ///
  /// In en, this message translates to:
  /// **'Non-toxic'**
  String get petToxicityNonToxic;

  /// No description provided for @petToxicityToxic.
  ///
  /// In en, this message translates to:
  /// **'Toxic'**
  String get petToxicityToxic;

  /// No description provided for @toxicToPetsBadge.
  ///
  /// In en, this message translates to:
  /// **'Toxic to pets'**
  String get toxicToPetsBadge;

  /// No description provided for @floweringLabel.
  ///
  /// In en, this message translates to:
  /// **'Flowering months'**
  String get floweringLabel;

  /// No description provided for @floweringIn.
  ///
  /// In en, this message translates to:
  /// **'Flowers in: {months}'**
  String floweringIn(String months);

  /// No description provided for @careNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Care notes'**
  String get careNotesLabel;

  /// No description provided for @soilSandy.
  ///
  /// In en, this message translates to:
  /// **'Sandy'**
  String get soilSandy;

  /// No description provided for @soilClay.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get soilClay;

  /// No description provided for @soilLoamy.
  ///
  /// In en, this message translates to:
  /// **'Loam'**
  String get soilLoamy;

  /// No description provided for @soilPeaty.
  ///
  /// In en, this message translates to:
  /// **'Peaty'**
  String get soilPeaty;

  /// No description provided for @soilChalky.
  ///
  /// In en, this message translates to:
  /// **'Chalky'**
  String get soilChalky;

  /// No description provided for @soilSilty.
  ///
  /// In en, this message translates to:
  /// **'Silty'**
  String get soilSilty;

  /// No description provided for @soilLatosol.
  ///
  /// In en, this message translates to:
  /// **'Latosol'**
  String get soilLatosol;

  /// No description provided for @soilArgisol.
  ///
  /// In en, this message translates to:
  /// **'Argisol'**
  String get soilArgisol;

  /// No description provided for @soilTerraRoxa.
  ///
  /// In en, this message translates to:
  /// **'Terra Roxa'**
  String get soilTerraRoxa;

  /// No description provided for @soilMassape.
  ///
  /// In en, this message translates to:
  /// **'Massapê'**
  String get soilMassape;

  /// No description provided for @soilAlluvial.
  ///
  /// In en, this message translates to:
  /// **'Alluvial/Floodplain'**
  String get soilAlluvial;

  /// No description provided for @soilTerraVegetal.
  ///
  /// In en, this message translates to:
  /// **'Topsoil'**
  String get soilTerraVegetal;

  /// No description provided for @soilPottingMix.
  ///
  /// In en, this message translates to:
  /// **'Potting Mix'**
  String get soilPottingMix;

  /// No description provided for @soilWormCastings.
  ///
  /// In en, this message translates to:
  /// **'Worm Castings'**
  String get soilWormCastings;

  /// No description provided for @soilSucculentMix.
  ///
  /// In en, this message translates to:
  /// **'Succulent Mix'**
  String get soilSucculentMix;

  /// No description provided for @soilCoconutFiber.
  ///
  /// In en, this message translates to:
  /// **'Coconut Fiber'**
  String get soilCoconutFiber;

  /// No description provided for @soilManure.
  ///
  /// In en, this message translates to:
  /// **'Aged Manure'**
  String get soilManure;

  /// No description provided for @soilSandyDesc.
  ///
  /// In en, this message translates to:
  /// **'High drainage, low nutrient retention.'**
  String get soilSandyDesc;

  /// No description provided for @soilClayDesc.
  ///
  /// In en, this message translates to:
  /// **'High water retention, tends to compact.'**
  String get soilClayDesc;

  /// No description provided for @soilLoamyDesc.
  ///
  /// In en, this message translates to:
  /// **'Balanced mix of sand, silt and clay.'**
  String get soilLoamyDesc;

  /// No description provided for @soilPeatyDesc.
  ///
  /// In en, this message translates to:
  /// **'Rich in organic matter, retains a lot of moisture.'**
  String get soilPeatyDesc;

  /// No description provided for @soilChalkyDesc.
  ///
  /// In en, this message translates to:
  /// **'Stony and alkaline, good drainage.'**
  String get soilChalkyDesc;

  /// No description provided for @soilSiltyDesc.
  ///
  /// In en, this message translates to:
  /// **'Retains moisture well, fertile and soft.'**
  String get soilSiltyDesc;

  /// No description provided for @soilLatosolDesc.
  ///
  /// In en, this message translates to:
  /// **'Rich in iron and aluminum. Very porous and well drained.'**
  String get soilLatosolDesc;

  /// No description provided for @soilArgisolDesc.
  ///
  /// In en, this message translates to:
  /// **'Clay accumulation at depth. Erosion risk.'**
  String get soilArgisolDesc;

  /// No description provided for @soilTerraRoxaDesc.
  ///
  /// In en, this message translates to:
  /// **'Volcanic origin. Extremely fertile with a reddish color.'**
  String get soilTerraRoxaDesc;

  /// No description provided for @soilMassapeDesc.
  ///
  /// In en, this message translates to:
  /// **'Dark, very clayey and fertile. Typical of NE Brazil.'**
  String get soilMassapeDesc;

  /// No description provided for @soilAlluvialDesc.
  ///
  /// In en, this message translates to:
  /// **'River sediments. Naturally fertile and young.'**
  String get soilAlluvialDesc;

  /// No description provided for @soilTerraVegetalDesc.
  ///
  /// In en, this message translates to:
  /// **'Mineral soil mixed with decomposed plant matter.'**
  String get soilTerraVegetalDesc;

  /// No description provided for @soilPottingMixDesc.
  ///
  /// In en, this message translates to:
  /// **'Balanced mix of peat, pine bark and perlite.'**
  String get soilPottingMixDesc;

  /// No description provided for @soilWormCastingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Rich in NPK and microorganisms. Great fertilizer.'**
  String get soilWormCastingsDesc;

  /// No description provided for @soilSucculentMixDesc.
  ///
  /// In en, this message translates to:
  /// **'High drainage. 50% organic and 50% sand or perlite.'**
  String get soilSucculentMixDesc;

  /// No description provided for @soilCoconutFiberDesc.
  ///
  /// In en, this message translates to:
  /// **'Improves aeration and keeps moisture controlled.'**
  String get soilCoconutFiberDesc;

  /// No description provided for @soilManureDesc.
  ///
  /// In en, this message translates to:
  /// **'Rich organic fertilizer. Always use it decomposed.'**
  String get soilManureDesc;

  /// No description provided for @editSoil.
  ///
  /// In en, this message translates to:
  /// **'Edit soil'**
  String get editSoil;

  /// No description provided for @newSoil.
  ///
  /// In en, this message translates to:
  /// **'New Soil'**
  String get newSoil;

  /// No description provided for @createSoil.
  ///
  /// In en, this message translates to:
  /// **'Create soil'**
  String get createSoil;

  /// No description provided for @selectSoilTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Soil'**
  String get selectSoilTitle;

  /// No description provided for @soilTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Soil type'**
  String get soilTypeLabel;

  /// No description provided for @soilNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Soil Name'**
  String get soilNameLabel;

  /// No description provided for @soilNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Premium Organic Soil'**
  String get soilNameHint;

  /// No description provided for @compositionLabel.
  ///
  /// In en, this message translates to:
  /// **'Composition (optional)'**
  String get compositionLabel;

  /// No description provided for @compositionHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: 40% humus, 30% perlite, 30% coconut fiber'**
  String get compositionHint;

  /// No description provided for @compositionHelper.
  ///
  /// In en, this message translates to:
  /// **'One line describing the mix.'**
  String get compositionHelper;

  /// No description provided for @imageSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Image Source (optional)'**
  String get imageSourceLabel;

  /// No description provided for @imageSourceHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: https://example.com/photo'**
  String get imageSourceHint;

  /// No description provided for @imageSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String imageSource(String source);

  /// No description provided for @tapToChangeImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to change the image'**
  String get tapToChangeImage;

  /// No description provided for @noSoilsFound.
  ///
  /// In en, this message translates to:
  /// **'No soils found'**
  String get noSoilsFound;

  /// No description provided for @noSoilsRegistered.
  ///
  /// In en, this message translates to:
  /// **'No soil types registered'**
  String get noSoilsRegistered;

  /// No description provided for @deleteSoilTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete soil?'**
  String get deleteSoilTitle;

  /// No description provided for @editDefensivo.
  ///
  /// In en, this message translates to:
  /// **'Edit pesticide'**
  String get editDefensivo;

  /// No description provided for @newDefensivo.
  ///
  /// In en, this message translates to:
  /// **'New Pesticide'**
  String get newDefensivo;

  /// No description provided for @createDefensivo.
  ///
  /// In en, this message translates to:
  /// **'Create pesticide'**
  String get createDefensivo;

  /// No description provided for @selectDefensivoTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Pesticide'**
  String get selectDefensivoTitle;

  /// No description provided for @defensivoFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Pesticide'**
  String get defensivoFieldLabel;

  /// No description provided for @defensivoNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Pesticide Name'**
  String get defensivoNameLabel;

  /// No description provided for @defensivoNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Bordeaux mixture'**
  String get defensivoNameHint;

  /// No description provided for @defensivoCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get defensivoCategoryLabel;

  /// No description provided for @defensivoCategoryInsecticide.
  ///
  /// In en, this message translates to:
  /// **'Insecticide'**
  String get defensivoCategoryInsecticide;

  /// No description provided for @defensivoCategoryFungicide.
  ///
  /// In en, this message translates to:
  /// **'Fungicide'**
  String get defensivoCategoryFungicide;

  /// No description provided for @defensivoCategoryHerbicide.
  ///
  /// In en, this message translates to:
  /// **'Herbicide'**
  String get defensivoCategoryHerbicide;

  /// No description provided for @defensivoCategoryAcaricide.
  ///
  /// In en, this message translates to:
  /// **'Acaricide'**
  String get defensivoCategoryAcaricide;

  /// No description provided for @defensivoCategoryBactericide.
  ///
  /// In en, this message translates to:
  /// **'Bactericide'**
  String get defensivoCategoryBactericide;

  /// No description provided for @defensivoCategoryNematicide.
  ///
  /// In en, this message translates to:
  /// **'Nematicide'**
  String get defensivoCategoryNematicide;

  /// No description provided for @defensivoCategoryCustom.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get defensivoCategoryCustom;

  /// No description provided for @defensivoCustomCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom category'**
  String get defensivoCustomCategoryLabel;

  /// No description provided for @defensivoCustomCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Biological'**
  String get defensivoCustomCategoryHint;

  /// No description provided for @defensivoCompositionLabel.
  ///
  /// In en, this message translates to:
  /// **'Composition and application instructions (optional)'**
  String get defensivoCompositionLabel;

  /// No description provided for @defensivoCompositionHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Active ingredient, recommended dose, how to apply'**
  String get defensivoCompositionHint;

  /// No description provided for @defensivoCarenciaLabel.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal / re-entry period (optional)'**
  String get defensivoCarenciaLabel;

  /// No description provided for @defensivoCarenciaHint.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get defensivoCarenciaHint;

  /// No description provided for @searchDefensivosHint.
  ///
  /// In en, this message translates to:
  /// **'Search pesticides...'**
  String get searchDefensivosHint;

  /// No description provided for @noDefensivosFound.
  ///
  /// In en, this message translates to:
  /// **'No pesticides found'**
  String get noDefensivosFound;

  /// No description provided for @noDefensivosRegistered.
  ///
  /// In en, this message translates to:
  /// **'No pesticides registered'**
  String get noDefensivosRegistered;

  /// No description provided for @deleteDefensivoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete pesticide?'**
  String get deleteDefensivoTitle;

  /// No description provided for @deleteDefensivoBody.
  ///
  /// In en, this message translates to:
  /// **'Records that already used this pesticide will not be affected.'**
  String get deleteDefensivoBody;

  /// No description provided for @editLocation.
  ///
  /// In en, this message translates to:
  /// **'Edit location'**
  String get editLocation;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocation;

  /// No description provided for @locationNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Living room, Balcony, Bedroom'**
  String get locationNameHint;

  /// No description provided for @latitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitudeLabel;

  /// No description provided for @longitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitudeLabel;

  /// No description provided for @outOfRange.
  ///
  /// In en, this message translates to:
  /// **'Out of range [{min}, {max}]'**
  String outOfRange(String min, String max);

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting location...'**
  String get gettingLocation;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @noLocationsFound.
  ///
  /// In en, this message translates to:
  /// **'No locations found'**
  String get noLocationsFound;

  /// No description provided for @noLocationsRegistered.
  ///
  /// In en, this message translates to:
  /// **'No locations registered'**
  String get noLocationsRegistered;

  /// No description provided for @deleteLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete location?'**
  String get deleteLocationTitle;

  /// No description provided for @deleteLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Plants linked to this location will not be deleted, but will be left without a location.'**
  String get deleteLocationBody;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get settingsSync;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @wateringNotifications.
  ///
  /// In en, this message translates to:
  /// **'Watering Notifications'**
  String get wateringNotifications;

  /// No description provided for @wateringNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable reminders'**
  String get wateringNotificationsSubtitle;

  /// No description provided for @notificationTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get notificationTime;

  /// No description provided for @notificationTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When watering reminders are shown'**
  String get notificationTimeSubtitle;

  /// No description provided for @transparencyAndBlur.
  ///
  /// In en, this message translates to:
  /// **'Transparency and Blur'**
  String get transparencyAndBlur;

  /// No description provided for @transparencyAndBlurSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visual effects on cards and menus'**
  String get transparencyAndBlurSubtitle;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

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

  /// No description provided for @noRemoteWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'No garden on a server yet. To use the same garden on several devices, connect to the address of a Polypodium server. Don\'t have a server? The documentation shows how to run your own.'**
  String get noRemoteWorkspaces;

  /// No description provided for @addRemoteWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Connect to a server'**
  String get addRemoteWorkspace;

  /// No description provided for @reconnectWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Reconnect \"{name}\"'**
  String reconnectWorkspace(String name);

  /// No description provided for @disconnectBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be signed out on this device. The data already downloaded stays here, but it stops syncing until you sign in again. Nothing is deleted on the server.'**
  String get disconnectBody;

  /// No description provided for @deleteWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from this device?'**
  String deleteWorkspaceTitle(String name);

  /// No description provided for @deleteWorkspaceBody.
  ///
  /// In en, this message translates to:
  /// **'This erases this garden\'s plants, records and photos from this device. Your account and the data on the server are not affected: connect again to download them.\n\nChanges that haven\'t synced yet will be lost.'**
  String get deleteWorkspaceBody;

  /// No description provided for @adminPermissionLost.
  ///
  /// In en, this message translates to:
  /// **'You no longer have administrator permission.'**
  String get adminPermissionLost;

  /// No description provided for @renameWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Rename garden'**
  String get renameWorkspace;

  /// No description provided for @localChip.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get localChip;

  /// No description provided for @localNoSync.
  ///
  /// In en, this message translates to:
  /// **'Local — does not sync'**
  String get localNoSync;

  /// No description provided for @dataOnlyOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Data only on this device'**
  String get dataOnlyOnDevice;

  /// No description provided for @diskUsage.
  ///
  /// In en, this message translates to:
  /// **'On this device: {total} (photos {photos})'**
  String diskUsage(String total, String photos);

  /// No description provided for @diskUsageTotal.
  ///
  /// In en, this message translates to:
  /// **'All gardens on this device: {total}'**
  String diskUsageTotal(String total);

  /// No description provided for @serverAdministration.
  ///
  /// In en, this message translates to:
  /// **'Server administration'**
  String get serverAdministration;

  /// No description provided for @serverAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddressTitle;

  /// No description provided for @createFirstAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create the server\'s first account'**
  String get createFirstAccountTitle;

  /// No description provided for @migrateLocalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Migrate local data?'**
  String get migrateLocalDataTitle;

  /// No description provided for @migrateLocalDataBody.
  ///
  /// In en, this message translates to:
  /// **'This device has a garden saved only on it. Do you want to copy it to this server now? Your plants, species, locations, records and photos are sent, and the garden on this device stays as it is.'**
  String get migrateLocalDataBody;

  /// No description provided for @serverUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrlLabel;

  /// No description provided for @firstAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'This server has no accounts yet. The account you create now becomes the server\'s administrator: it signs in here and creates the accounts of everyone else.'**
  String get firstAccountInfo;

  /// No description provided for @workspaceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Garden name'**
  String get workspaceNameLabel;

  /// No description provided for @workspaceNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Home greenhouse'**
  String get workspaceNameHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordMinChars.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordMinChars;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDontMatch;

  /// No description provided for @unexpectedConnectError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error while connecting.'**
  String get unexpectedConnectError;

  /// No description provided for @unexpectedLoginError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error while signing in.'**
  String get unexpectedLoginError;

  /// No description provided for @unexpectedRegisterError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error while creating the account.'**
  String get unexpectedRegisterError;

  /// No description provided for @unexpectedMigrateError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error while migrating the data.'**
  String get unexpectedMigrateError;

  /// No description provided for @promoteToAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Promote to admin?'**
  String get promoteToAdminTitle;

  /// No description provided for @demoteToMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Demote to member?'**
  String get demoteToMemberTitle;

  /// No description provided for @promoteToAdminBody.
  ///
  /// In en, this message translates to:
  /// **'{email} will get full server administration access.'**
  String promoteToAdminBody(String email);

  /// No description provided for @demoteToMemberBody.
  ///
  /// In en, this message translates to:
  /// **'{email} will lose server administration access.'**
  String demoteToMemberBody(String email);

  /// No description provided for @promote.
  ///
  /// In en, this message translates to:
  /// **'Promote'**
  String get promote;

  /// No description provided for @demote.
  ///
  /// In en, this message translates to:
  /// **'Demote'**
  String get demote;

  /// No description provided for @promoteToAdmin.
  ///
  /// In en, this message translates to:
  /// **'Promote to admin'**
  String get promoteToAdmin;

  /// No description provided for @demoteToMember.
  ///
  /// In en, this message translates to:
  /// **'Demote to member'**
  String get demoteToMember;

  /// No description provided for @disableAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable account?'**
  String get disableAccountTitle;

  /// No description provided for @enableAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-enable account?'**
  String get enableAccountTitle;

  /// No description provided for @disableAccountBody.
  ///
  /// In en, this message translates to:
  /// **'{email} will no longer be able to sign in. The data is kept.'**
  String disableAccountBody(String email);

  /// No description provided for @enableAccountBody.
  ///
  /// In en, this message translates to:
  /// **'{email} will be able to sign in again.'**
  String enableAccountBody(String email);

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Re-enable'**
  String get enable;

  /// No description provided for @disableAccount.
  ///
  /// In en, this message translates to:
  /// **'Disable account'**
  String get disableAccount;

  /// No description provided for @enableAccount.
  ///
  /// In en, this message translates to:
  /// **'Re-enable account'**
  String get enableAccount;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get addUser;

  /// No description provided for @errorLoadingUsers.
  ///
  /// In en, this message translates to:
  /// **'Error loading users: {error}'**
  String errorLoadingUsers(String error);

  /// No description provided for @errorLoadingStatus.
  ///
  /// In en, this message translates to:
  /// **'Error loading status: {error}'**
  String errorLoadingStatus(String error);

  /// No description provided for @errorLoadingPermissions.
  ///
  /// In en, this message translates to:
  /// **'Error loading permissions: {error}'**
  String errorLoadingPermissions(String error);

  /// No description provided for @serverCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverCardTitle;

  /// No description provided for @serverUptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime: {uptime}'**
  String serverUptime(String uptime);

  /// No description provided for @serverVersion.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String serverVersion(String version);

  /// No description provided for @serverUsers.
  ///
  /// In en, this message translates to:
  /// **'Users: {count}'**
  String serverUsers(String count);

  /// No description provided for @memberPermissions.
  ///
  /// In en, this message translates to:
  /// **'Member permissions'**
  String get memberPermissions;

  /// No description provided for @memberExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Members can export their own data'**
  String get memberExportSubtitle;

  /// No description provided for @memberImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Members can import data from a backup'**
  String get memberImportSubtitle;

  /// No description provided for @youChip.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youChip;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @accountDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get accountDisabled;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creates a .zip file with the data and photos'**
  String get exportDataSubtitle;

  /// No description provided for @importDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Merges an exported backup with the current data'**
  String get importDataSubtitle;

  /// No description provided for @checkingPermission.
  ///
  /// In en, this message translates to:
  /// **'Checking permission...'**
  String get checkingPermission;

  /// No description provided for @permissionCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the permission with the server.'**
  String get permissionCheckFailed;

  /// No description provided for @connectToTransfer.
  ///
  /// In en, this message translates to:
  /// **'Connect to the server to export or import.'**
  String get connectToTransfer;

  /// No description provided for @disabledByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Disabled by the server administrator.'**
  String get disabledByAdmin;

  /// No description provided for @dataExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Data exported to {path}'**
  String dataExportedTo(String path);

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Error exporting: {error}'**
  String exportError(String error);

  /// No description provided for @importDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data?'**
  String get importDataTitle;

  /// No description provided for @importDataBody.
  ///
  /// In en, this message translates to:
  /// **'The data from \"{fileName}\" will be merged into this garden\'s data. Items edited more recently in the app are kept.'**
  String importDataBody(String fileName);

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{applied, plural, one{Import complete: {applied} item applied.} other{Import complete: {applied} items applied.}}'**
  String importDone(int applied);

  /// No description provided for @importDoneWithSkipped.
  ///
  /// In en, this message translates to:
  /// **'Import complete: {applied} item(s) applied, {skipped} skipped for being older.'**
  String importDoneWithSkipped(int applied, int skipped);

  /// No description provided for @backupCorrupt.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file.'**
  String get backupCorrupt;

  /// No description provided for @backupUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized file: expected a backup .zip or .json.'**
  String get backupUnrecognized;

  /// No description provided for @backupNotPolypodium.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Polypodium backup.'**
  String get backupNotPolypodium;

  /// No description provided for @backupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'Backup created by a newer version of the app. Update Polypodium to import it.'**
  String get backupNewerVersion;

  /// No description provided for @entryPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo from {date}'**
  String entryPhotoLabel(String date);

  /// No description provided for @plantPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String plantPhotoLabel(String name);

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @selectPlant.
  ///
  /// In en, this message translates to:
  /// **'Select {name}'**
  String selectPlant(String name);

  /// No description provided for @addSoil.
  ///
  /// In en, this message translates to:
  /// **'Add soil'**
  String get addSoil;

  /// No description provided for @deletePlant.
  ///
  /// In en, this message translates to:
  /// **'Delete plant'**
  String get deletePlant;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get changeImage;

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

  /// No description provided for @chartGrowthSemantics.
  ///
  /// In en, this message translates to:
  /// **'Growth chart: {count} height records, from {first} cm to {last} cm'**
  String chartGrowthSemantics(int count, String first, String last);

  /// No description provided for @chartHealthSemantics.
  ///
  /// In en, this message translates to:
  /// **'Health chart: {count} scores, most recent {score}/5'**
  String chartHealthSemantics(int count, int score);

  /// No description provided for @chartWateringSemantics.
  ///
  /// In en, this message translates to:
  /// **'Watering chart: {count} intervals between waterings. {summary}'**
  String chartWateringSemantics(int count, String summary);

  /// No description provided for @repottingHint.
  ///
  /// In en, this message translates to:
  /// **'The new pot and, if it changed, the soil.'**
  String get repottingHint;

  /// No description provided for @potDiameterLabel.
  ///
  /// In en, this message translates to:
  /// **'Pot diameter'**
  String get potDiameterLabel;

  /// No description provided for @potMaterialLabel.
  ///
  /// In en, this message translates to:
  /// **'Pot material'**
  String get potMaterialLabel;

  /// No description provided for @potMaterialPlastic.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get potMaterialPlastic;

  /// No description provided for @potMaterialClay.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get potMaterialClay;

  /// No description provided for @potMaterialCeramic.
  ///
  /// In en, this message translates to:
  /// **'Ceramic'**
  String get potMaterialCeramic;

  /// No description provided for @potMaterialFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric'**
  String get potMaterialFabric;

  /// No description provided for @potMaterialOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get potMaterialOther;

  /// No description provided for @newSoilLabel.
  ///
  /// In en, this message translates to:
  /// **'New soil'**
  String get newSoilLabel;

  /// No description provided for @newSoilHint.
  ///
  /// In en, this message translates to:
  /// **'Also changes the plant\'s soil.'**
  String get newSoilHint;

  /// No description provided for @keepCurrentSoil.
  ///
  /// In en, this message translates to:
  /// **'Keep the current soil'**
  String get keepCurrentSoil;

  /// No description provided for @potDiameterSummary.
  ///
  /// In en, this message translates to:
  /// **'{diameter} cm pot'**
  String potDiameterSummary(String diameter);

  /// No description provided for @parentPlantLabel.
  ///
  /// In en, this message translates to:
  /// **'Cutting of'**
  String get parentPlantLabel;

  /// No description provided for @parentPlantHelper.
  ///
  /// In en, this message translates to:
  /// **'The plant this one was propagated from.'**
  String get parentPlantHelper;

  /// No description provided for @cuttingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cuttings'**
  String get cuttingsLabel;

  /// No description provided for @createCutting.
  ///
  /// In en, this message translates to:
  /// **'Create cutting'**
  String get createCutting;

  /// No description provided for @cuttingNicknameSuggestion.
  ///
  /// In en, this message translates to:
  /// **'{name} (cutting)'**
  String cuttingNicknameSuggestion(String name);

  /// No description provided for @parentPlantRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed plant'**
  String get parentPlantRemoved;

  /// No description provided for @carenciaUntil.
  ///
  /// In en, this message translates to:
  /// **'Pre-harvest interval until {date}'**
  String carenciaUntil(String date);

  /// No description provided for @carenciaBadge.
  ///
  /// In en, this message translates to:
  /// **'Interval until {date}'**
  String carenciaBadge(String date);

  /// No description provided for @carenciaDoNotHarvest.
  ///
  /// In en, this message translates to:
  /// **'Do not harvest until {date}'**
  String carenciaDoNotHarvest(String date);

  /// No description provided for @carenciaDoNotHarvestProducts.
  ///
  /// In en, this message translates to:
  /// **'Do not harvest — {products}'**
  String carenciaDoNotHarvestProducts(String products);

  /// No description provided for @entryTypeHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get entryTypeHarvest;

  /// No description provided for @noteHintHarvest.
  ///
  /// In en, this message translates to:
  /// **'Ripeness, quality, where it went...'**
  String get noteHintHarvest;

  /// No description provided for @harvestHint.
  ///
  /// In en, this message translates to:
  /// **'How much was harvested.'**
  String get harvestHint;

  /// No description provided for @harvestQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get harvestQuantityLabel;

  /// No description provided for @harvestUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get harvestUnitLabel;

  /// No description provided for @harvestUnitG.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get harvestUnitG;

  /// No description provided for @harvestUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get harvestUnitKg;

  /// No description provided for @harvestUnitUnits.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get harvestUnitUnits;

  /// No description provided for @harvestUnitBunches.
  ///
  /// In en, this message translates to:
  /// **'bunches'**
  String get harvestUnitBunches;

  /// No description provided for @harvestAmountG.
  ///
  /// In en, this message translates to:
  /// **'{quantity} g'**
  String harvestAmountG(String quantity);

  /// No description provided for @harvestAmountKg.
  ///
  /// In en, this message translates to:
  /// **'{quantity} kg'**
  String harvestAmountKg(String quantity);

  /// No description provided for @harvestAmountUnits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{quantity} unit} other{{quantity} units}}'**
  String harvestAmountUnits(num count, String quantity);

  /// No description provided for @harvestAmountBunches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{quantity} bunch} other{{quantity} bunches}}'**
  String harvestAmountBunches(num count, String quantity);

  /// No description provided for @harvestDuringCarencia.
  ///
  /// In en, this message translates to:
  /// **'Harvested during the pre-harvest interval'**
  String get harvestDuringCarencia;

  /// No description provided for @harvestCarenciaDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Harvest during the pre-harvest interval?'**
  String get harvestCarenciaDialogTitle;

  /// No description provided for @harvestCarenciaDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This plant is in the pre-harvest interval until {date}. Harvesting now may leave pesticide residue.'**
  String harvestCarenciaDialogBody(String date);

  /// No description provided for @harvestCarenciaDialogBulkBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 plant is in the pre-harvest interval. Harvesting it now may leave pesticide residue:} other{{count} plants are in the pre-harvest interval. Harvesting them now may leave pesticide residue:}}'**
  String harvestCarenciaDialogBulkBody(int count);

  /// No description provided for @harvestCarenciaPlantLine.
  ///
  /// In en, this message translates to:
  /// **'{plant}: until {date}'**
  String harvestCarenciaPlantLine(String plant, String date);

  /// No description provided for @carenciaProductsLine.
  ///
  /// In en, this message translates to:
  /// **'Products: {products}'**
  String carenciaProductsLine(String products);

  /// No description provided for @harvestCarenciaQuestion.
  ///
  /// In en, this message translates to:
  /// **'Record the harvest anyway? It will be marked as made during the interval.'**
  String get harvestCarenciaQuestion;

  /// No description provided for @harvestCarenciaConfirm.
  ///
  /// In en, this message translates to:
  /// **'Record anyway'**
  String get harvestCarenciaConfirm;

  /// No description provided for @harvestTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Harvests'**
  String get harvestTotalsTitle;

  /// No description provided for @harvestTotalsSummary.
  ///
  /// In en, this message translates to:
  /// **'Harvested in total: {amounts}'**
  String harvestTotalsSummary(String amounts);

  /// No description provided for @setAsCover.
  ///
  /// In en, this message translates to:
  /// **'Set as cover'**
  String get setAsCover;

  /// No description provided for @useLatestAsCover.
  ///
  /// In en, this message translates to:
  /// **'Use the latest photo as cover'**
  String get useLatestAsCover;

  /// No description provided for @coverBadge.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverBadge;

  /// No description provided for @coverPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover photo from {date}'**
  String coverPhotoLabel(String date);

  /// No description provided for @photoOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'show photo options'**
  String get photoOptionsHint;

  /// No description provided for @coverPhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cover updated'**
  String get coverPhotoUpdated;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @photosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosTitle;

  /// No description provided for @photosCounter.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String photosCounter(int count, int max);

  /// No description provided for @photoNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {total}'**
  String photoNumberLabel(int index, int total);

  /// No description provided for @removePhotoNumber.
  ///
  /// In en, this message translates to:
  /// **'Remove photo {index}'**
  String removePhotoNumber(int index);

  /// No description provided for @entryPhotoNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {total} from {date}'**
  String entryPhotoNumberLabel(int index, int total, String date);

  /// No description provided for @photoPosition.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String photoPosition(int index, int total);

  /// No description provided for @compareWithFirst.
  ///
  /// In en, this message translates to:
  /// **'Compare with the first photo'**
  String get compareWithFirst;

  /// No description provided for @compareWithOther.
  ///
  /// In en, this message translates to:
  /// **'Compare with another photo'**
  String get compareWithOther;

  /// No description provided for @pickPhotoToCompare.
  ///
  /// In en, this message translates to:
  /// **'Pick another photo to compare'**
  String get pickPhotoToCompare;

  /// No description provided for @comparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Before and after'**
  String get comparisonTitle;

  /// No description provided for @comparisonBefore.
  ///
  /// In en, this message translates to:
  /// **'Before · {date}'**
  String comparisonBefore(String date);

  /// No description provided for @comparisonAfter.
  ///
  /// In en, this message translates to:
  /// **'After · {date}'**
  String comparisonAfter(String date);

  /// No description provided for @comparisonSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get comparisonSideBySide;

  /// No description provided for @comparisonSlider.
  ///
  /// In en, this message translates to:
  /// **'Slider'**
  String get comparisonSlider;

  /// No description provided for @comparisonDivider.
  ///
  /// In en, this message translates to:
  /// **'Divider between the photos'**
  String get comparisonDivider;

  /// No description provided for @labelsGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate labels'**
  String get labelsGenerate;

  /// No description provided for @labelsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 label} other{{count} labels}}'**
  String labelsTitle(int count);

  /// No description provided for @labelsPages.
  ///
  /// In en, this message translates to:
  /// **'{pages, plural, one{Fits on 1 A4 page} other{Fits on {pages} A4 pages}}'**
  String labelsPages(int pages);

  /// No description provided for @labelsSheetLayout.
  ///
  /// In en, this message translates to:
  /// **'Sheet layout'**
  String get labelsSheetLayout;

  /// No description provided for @labelsPresetA4x24.
  ///
  /// In en, this message translates to:
  /// **'24 per sheet · 70 × 37 mm'**
  String get labelsPresetA4x24;

  /// No description provided for @labelsPresetA4x10.
  ///
  /// In en, this message translates to:
  /// **'10 per sheet · 99 × 57 mm'**
  String get labelsPresetA4x10;

  /// No description provided for @labelsShowLocation.
  ///
  /// In en, this message translates to:
  /// **'Show location'**
  String get labelsShowLocation;

  /// No description provided for @labelsShowAcquisitionDate.
  ///
  /// In en, this message translates to:
  /// **'Show acquisition date'**
  String get labelsShowAcquisitionDate;

  /// No description provided for @labelsAcquiredOn.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String labelsAcquiredOn(String date);

  /// No description provided for @labelsPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get labelsPrint;

  /// No description provided for @labelsSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get labelsSharePdf;

  /// No description provided for @labelsSavePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get labelsSavePdf;

  /// No description provided for @labelsSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Labels saved to {path}'**
  String labelsSavedTo(String path);

  /// No description provided for @labelsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the labels: {error}'**
  String labelsError(String error);

  /// No description provided for @labelsPreview.
  ///
  /// In en, this message translates to:
  /// **'Label preview'**
  String get labelsPreview;

  /// No description provided for @labelScan.
  ///
  /// In en, this message translates to:
  /// **'Scan label'**
  String get labelScan;

  /// No description provided for @labelScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a plant or pot label'**
  String get labelScanHint;

  /// No description provided for @labelScanCameraError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera'**
  String get labelScanCameraError;

  /// No description provided for @labelScanInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code isn\'t a Polypodium label'**
  String get labelScanInvalid;

  /// No description provided for @labelPlantNotFound.
  ///
  /// In en, this message translates to:
  /// **'Plant not found in this space'**
  String get labelPlantNotFound;

  /// No description provided for @plantShortCode.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String plantShortCode(String code);

  /// No description provided for @plantShortCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Printed on the label. Type it in the plant search to find this plant without the QR code'**
  String get plantShortCodeHint;

  /// No description provided for @gardenMembers.
  ///
  /// In en, this message translates to:
  /// **'Garden members'**
  String get gardenMembers;

  /// No description provided for @gardenPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal garden'**
  String get gardenPersonal;

  /// No description provided for @gardenOf.
  ///
  /// In en, this message translates to:
  /// **'{email}\'s garden'**
  String gardenOf(String email);

  /// No description provided for @gardenRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get gardenRoleOwner;

  /// No description provided for @gardenRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get gardenRoleMember;

  /// No description provided for @gardenYou.
  ///
  /// In en, this message translates to:
  /// **'{email} (you)'**
  String gardenYou(String email);

  /// No description provided for @gardenYouAreOwner.
  ///
  /// In en, this message translates to:
  /// **'You own this garden'**
  String get gardenYouAreOwner;

  /// No description provided for @gardenYouAreMember.
  ///
  /// In en, this message translates to:
  /// **'You are a member of this garden'**
  String get gardenYouAreMember;

  /// No description provided for @gardenAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get gardenAddMember;

  /// No description provided for @gardenAddMemberHint.
  ///
  /// In en, this message translates to:
  /// **'The member needs an account on this server, created by its administrator.'**
  String get gardenAddMemberHint;

  /// No description provided for @gardenMemberAdded.
  ///
  /// In en, this message translates to:
  /// **'{email} added.'**
  String gardenMemberAdded(String email);

  /// No description provided for @gardenRemoveMemberTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {email}'**
  String gardenRemoveMemberTooltip(String email);

  /// No description provided for @gardenRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get gardenRemoveMemberTitle;

  /// No description provided for @gardenRemoveMemberBody.
  ///
  /// In en, this message translates to:
  /// **'{email} will no longer sync this garden. What they recorded stays in it.'**
  String gardenRemoveMemberBody(String email);

  /// No description provided for @gardenRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get gardenRemove;

  /// No description provided for @gardenLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave garden'**
  String get gardenLeave;

  /// No description provided for @gardenLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You stop taking part in this garden, and this device stops syncing with it. The data already downloaded stays here.'**
  String get gardenLeaveBody;

  /// No description provided for @gardenLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the garden.'**
  String get gardenLeft;

  /// No description provided for @newSharedGarden.
  ///
  /// In en, this message translates to:
  /// **'New shared garden'**
  String get newSharedGarden;

  /// No description provided for @newSharedGardenBody.
  ///
  /// In en, this message translates to:
  /// **'Creates an empty garden on this server and opens it here. Then invite people under \"Garden members\" to share it.'**
  String get newSharedGardenBody;

  /// No description provided for @gardenNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Garden name'**
  String get gardenNameLabel;

  /// No description provided for @openGarden.
  ///
  /// In en, this message translates to:
  /// **'Open another garden'**
  String get openGarden;

  /// No description provided for @pickGardenTitle.
  ///
  /// In en, this message translates to:
  /// **'Which garden?'**
  String get pickGardenTitle;

  /// No description provided for @pickGardenBody.
  ///
  /// In en, this message translates to:
  /// **'This account takes part in shared gardens on this server. Pick the one to open; you can open the others later.'**
  String get pickGardenBody;

  /// No description provided for @errorGardenAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this garden.'**
  String get errorGardenAccessDenied;

  /// No description provided for @errorGardensUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t support shared gardens yet. Update it to use them.'**
  String get errorGardensUnsupported;

  /// No description provided for @errorGardenAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account with this e-mail on this server.'**
  String get errorGardenAccountNotFound;

  /// No description provided for @errorGardenAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'This account is already a member.'**
  String get errorGardenAlreadyMember;

  /// No description provided for @gardenRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gardenRetry;

  /// No description provided for @mcpAccess.
  ///
  /// In en, this message translates to:
  /// **'AI access (MCP)'**
  String get mcpAccess;

  /// No description provided for @mcpIntro.
  ///
  /// In en, this message translates to:
  /// **'Connect AI assistants such as Claude or Cursor to this garden over MCP. Each token reaches only this garden, with your account\'s access.'**
  String get mcpIntro;

  /// No description provided for @mcpEndpoint.
  ///
  /// In en, this message translates to:
  /// **'MCP server address'**
  String get mcpEndpoint;

  /// No description provided for @mcpCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get mcpCopy;

  /// No description provided for @mcpCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get mcpCopied;

  /// No description provided for @mcpNoTokens.
  ///
  /// In en, this message translates to:
  /// **'No tokens yet.'**
  String get mcpNoTokens;

  /// No description provided for @mcpNewToken.
  ///
  /// In en, this message translates to:
  /// **'New token'**
  String get mcpNewToken;

  /// No description provided for @mcpTokenNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (e.g. Claude on my laptop)'**
  String get mcpTokenNameLabel;

  /// No description provided for @mcpAllowWrite.
  ///
  /// In en, this message translates to:
  /// **'Allow changes'**
  String get mcpAllowWrite;

  /// No description provided for @mcpAllowWriteHint.
  ///
  /// In en, this message translates to:
  /// **'The assistant can record waterings and create or edit plants. Otherwise it only reads.'**
  String get mcpAllowWriteHint;

  /// No description provided for @mcpCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get mcpCreate;

  /// No description provided for @mcpReadWrite.
  ///
  /// In en, this message translates to:
  /// **'Read and write'**
  String get mcpReadWrite;

  /// No description provided for @mcpReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get mcpReadOnly;

  /// No description provided for @mcpNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Never used'**
  String get mcpNeverUsed;

  /// No description provided for @mcpLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used on {date}'**
  String mcpLastUsed(String date);

  /// No description provided for @mcpTokenCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Token created'**
  String get mcpTokenCreatedTitle;

  /// No description provided for @mcpTokenCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Copy it now: it won\'t be shown again. Anyone holding this token can reach the garden.'**
  String get mcpTokenCreatedBody;

  /// No description provided for @mcpClaudeCodeCommand.
  ///
  /// In en, this message translates to:
  /// **'Command for Claude Code'**
  String get mcpClaudeCodeCommand;

  /// No description provided for @mcpDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get mcpDone;

  /// No description provided for @mcpRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get mcpRevoke;

  /// No description provided for @mcpRevokeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Revoke {name}'**
  String mcpRevokeTooltip(String name);

  /// No description provided for @mcpRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke token?'**
  String get mcpRevokeTitle;

  /// No description provided for @mcpRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'Assistants using \"{name}\" lose access right away.'**
  String mcpRevokeBody(String name);

  /// No description provided for @mcpAllowOnServer.
  ///
  /// In en, this message translates to:
  /// **'Allow AI assistants (MCP)'**
  String get mcpAllowOnServer;

  /// No description provided for @mcpAllowOnServerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Members can create tokens that let assistants such as Claude read and, if allowed, change their gardens. Turning it off blocks every token at once.'**
  String get mcpAllowOnServerSubtitle;

  /// No description provided for @mcpDisabledOnServer.
  ///
  /// In en, this message translates to:
  /// **'MCP access is turned off on this server.'**
  String get mcpDisabledOnServer;

  /// No description provided for @mcpDisabledOnServerHint.
  ///
  /// In en, this message translates to:
  /// **'A server administrator can turn it on under Server administration. Existing tokens work again once it is on.'**
  String get mcpDisabledOnServerHint;

  /// No description provided for @errorMcpUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t offer MCP access yet. Update it to use it.'**
  String get errorMcpUnsupported;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @dashboardGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get dashboardGoodMorning;

  /// No description provided for @dashboardGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get dashboardGoodAfternoon;

  /// No description provided for @dashboardGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get dashboardGoodEvening;

  /// No description provided for @dashboardSummaryDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 care task due today} other{{count} care tasks due today}}'**
  String dashboardSummaryDue(int count);

  /// No description provided for @dashboardSummaryClear.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date 🌿'**
  String get dashboardSummaryClear;

  /// No description provided for @dashboardTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s care'**
  String get dashboardTodayTitle;

  /// No description provided for @dashboardSeeAgenda.
  ///
  /// In en, this message translates to:
  /// **'See agenda'**
  String get dashboardSeeAgenda;

  /// No description provided for @dashboardMoreTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{+1 more task} other{+{count} more tasks}}'**
  String dashboardMoreTasks(int count);

  /// No description provided for @dashboardNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today.'**
  String get dashboardNothingDue;

  /// No description provided for @dashboardUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 task in the coming days} other{{count} tasks in the coming days}}'**
  String dashboardUpcoming(int count);

  /// No description provided for @dashboardHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Garden health'**
  String get dashboardHealthTitle;

  /// No description provided for @dashboardHealthy.
  ///
  /// In en, this message translates to:
  /// **'healthy'**
  String get dashboardHealthy;

  /// No description provided for @dashboardHealthyLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the plants are healthy'**
  String dashboardHealthyLabel(int percent);

  /// No description provided for @dashboardAllHealthy.
  ///
  /// In en, this message translates to:
  /// **'Every plant is doing well.'**
  String get dashboardAllHealthy;

  /// No description provided for @dashboardNeedWater.
  ///
  /// In en, this message translates to:
  /// **'Need water'**
  String get dashboardNeedWater;

  /// No description provided for @dashboardWithPests.
  ///
  /// In en, this message translates to:
  /// **'With pests'**
  String get dashboardWithPests;

  /// No description provided for @dashboardWithChlorosis.
  ///
  /// In en, this message translates to:
  /// **'With chlorosis'**
  String get dashboardWithChlorosis;

  /// No description provided for @dashboardPesticideDue.
  ///
  /// In en, this message translates to:
  /// **'Pesticide due'**
  String get dashboardPesticideDue;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @activityStreak.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{1 day in a row} other{{days} days in a row}}'**
  String activityStreak(int days);

  /// No description provided for @dashboardYourGarden.
  ///
  /// In en, this message translates to:
  /// **'Your garden'**
  String get dashboardYourGarden;

  /// No description provided for @dashboardSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashboardSeeAll;

  /// No description provided for @activityYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get activityYesterday;

  /// No description provided for @dashboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your garden'**
  String get dashboardEmptyTitle;

  /// No description provided for @dashboardEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first plant to follow its care, health and activity here.'**
  String get dashboardEmptyBody;

  /// No description provided for @activityRangeMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get activityRangeMonth;

  /// No description provided for @activityRangeQuarter.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get activityRangeQuarter;

  /// No description provided for @activityRangeYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get activityRangeYear;

  /// No description provided for @activityRangeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged in this period.'**
  String get activityRangeEmpty;

  /// No description provided for @activityHeatmapTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries in the last year} one{1 entry in the last year} other{{count} entries in the last year}}'**
  String activityHeatmapTitle(int count);

  /// No description provided for @activityHeatmapLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} entries on {days} of the last {range} days'**
  String activityHeatmapLabel(int count, int days, int range);

  /// No description provided for @activityDayTooltip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} one{1 entry} other{{count} entries}} · {date}'**
  String activityDayTooltip(int count, String date);

  /// No description provided for @activityLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get activityLess;

  /// No description provided for @activityMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get activityMore;

  /// No description provided for @weatherForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather forecast'**
  String get weatherForecastTitle;

  /// No description provided for @weatherFetchForLocations.
  ///
  /// In en, this message translates to:
  /// **'Fetch forecasts for locations'**
  String get weatherFetchForLocations;

  /// No description provided for @weatherFetchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Locations with coordinates get a daily forecast. Nearby locations share a single lookup.'**
  String get weatherFetchSubtitle;

  /// No description provided for @weatherRegions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No regions yet} one{1 region} other{{count} regions}}'**
  String weatherRegions(int count);

  /// No description provided for @weatherNeverFetched.
  ///
  /// In en, this message translates to:
  /// **'Not fetched yet'**
  String get weatherNeverFetched;

  /// No description provided for @weatherLastFetched.
  ///
  /// In en, this message translates to:
  /// **'Last update: {date}'**
  String weatherLastFetched(String date);

  /// No description provided for @weatherFailingRegions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 region failed its last fetch} other{{count} regions failed their last fetch}}'**
  String weatherFailingRegions(int count);

  /// No description provided for @weatherRefreshNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get weatherRefreshNow;

  /// No description provided for @weatherSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather forecast'**
  String get weatherSetupTitle;

  /// No description provided for @weatherSetupBody.
  ///
  /// In en, this message translates to:
  /// **'This server can fetch the weather forecast every day for locations that have coordinates. Turn it on? You can change this later in the server administration.'**
  String get weatherSetupBody;

  /// No description provided for @weatherSetupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The approximate coordinates of your locations are sent to the Open-Meteo service.'**
  String get weatherSetupPrivacy;

  /// No description provided for @weatherSetupEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get weatherSetupEnable;

  /// No description provided for @localWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather forecast'**
  String get localWeatherTitle;

  /// No description provided for @weatherToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get weatherToday;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get weatherClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherFog;

  /// No description provided for @weatherDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get weatherDrizzle;

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherRain;

  /// No description provided for @weatherSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherSnow;

  /// No description provided for @weatherShowers.
  ///
  /// In en, this message translates to:
  /// **'Rain showers'**
  String get weatherShowers;

  /// No description provided for @weatherThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherThunderstorm;

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get seasonAutumn;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// No description provided for @seasonNextIn.
  ///
  /// In en, this message translates to:
  /// **'{season} · {next} in {days, plural, =0{less than a day} one{1 day} other{{days} days}}'**
  String seasonNextIn(String season, String next, int days);

  /// No description provided for @navPots.
  ///
  /// In en, this message translates to:
  /// **'Pots'**
  String get navPots;

  /// No description provided for @potKindPot.
  ///
  /// In en, this message translates to:
  /// **'Pot'**
  String get potKindPot;

  /// No description provided for @potKindPlanter.
  ///
  /// In en, this message translates to:
  /// **'Planter'**
  String get potKindPlanter;

  /// No description provided for @potKindBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get potKindBed;

  /// No description provided for @potKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get potKindOther;

  /// No description provided for @potKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get potKindLabel;

  /// No description provided for @addPot.
  ///
  /// In en, this message translates to:
  /// **'Add pot'**
  String get addPot;

  /// No description provided for @editPot.
  ///
  /// In en, this message translates to:
  /// **'Edit pot'**
  String get editPot;

  /// No description provided for @newPotTitle.
  ///
  /// In en, this message translates to:
  /// **'New pot'**
  String get newPotTitle;

  /// No description provided for @potNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Big blue pot'**
  String get potNameHint;

  /// No description provided for @potNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get potNameRequired;

  /// No description provided for @potDiameterField.
  ///
  /// In en, this message translates to:
  /// **'Diameter'**
  String get potDiameterField;

  /// No description provided for @potNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get potNotesLabel;

  /// No description provided for @potLocationCascadeHint.
  ///
  /// In en, this message translates to:
  /// **'Changing the location also moves the plants in this pot.'**
  String get potLocationCascadeHint;

  /// No description provided for @searchPotsHint.
  ///
  /// In en, this message translates to:
  /// **'Search pots...'**
  String get searchPotsHint;

  /// No description provided for @sortMostPlants.
  ///
  /// In en, this message translates to:
  /// **'Most plants'**
  String get sortMostPlants;

  /// No description provided for @noPotsFound.
  ///
  /// In en, this message translates to:
  /// **'No pots found'**
  String get noPotsFound;

  /// No description provided for @noPotsRegistered.
  ///
  /// In en, this message translates to:
  /// **'No pots registered'**
  String get noPotsRegistered;

  /// No description provided for @potPlantCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Empty} one{1 plant} other{{count} plants}}'**
  String potPlantCount(int count);

  /// No description provided for @deletePotTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete pot?'**
  String get deletePotTitle;

  /// No description provided for @deletePotBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The pot is empty.} one{The plant in this pot will not be deleted; it will be left without a pot.} other{The {count} plants in this pot will not be deleted; they will be left without a pot.}}'**
  String deletePotBody(int count);

  /// No description provided for @potPlantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Plants in this pot'**
  String get potPlantsTitle;

  /// No description provided for @potEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No plants in this pot yet'**
  String get potEmptyHint;

  /// No description provided for @addPlantsToPot.
  ///
  /// In en, this message translates to:
  /// **'Add plants'**
  String get addPlantsToPot;

  /// No description provided for @addPlantsToPotTitle.
  ///
  /// In en, this message translates to:
  /// **'Add plants to {pot}'**
  String addPlantsToPotTitle(String pot);

  /// No description provided for @moveHereCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Move here} other{Move here ({count})}}'**
  String moveHereCount(int count);

  /// No description provided for @movePlantToOtherPot.
  ///
  /// In en, this message translates to:
  /// **'Move to another pot'**
  String get movePlantToOtherPot;

  /// No description provided for @removePlantFromPot.
  ///
  /// In en, this message translates to:
  /// **'Take out of the pot'**
  String get removePlantFromPot;

  /// No description provided for @moveAllPlantsTo.
  ///
  /// In en, this message translates to:
  /// **'Move all to…'**
  String get moveAllPlantsTo;

  /// No description provided for @movePotToLocation.
  ///
  /// In en, this message translates to:
  /// **'Move pot to…'**
  String get movePotToLocation;

  /// No description provided for @chooseLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a location'**
  String get chooseLocationTitle;

  /// No description provided for @potLabel.
  ///
  /// In en, this message translates to:
  /// **'Pot'**
  String get potLabel;

  /// No description provided for @noPot.
  ///
  /// In en, this message translates to:
  /// **'No pot'**
  String get noPot;

  /// No description provided for @newPotEllipsis.
  ///
  /// In en, this message translates to:
  /// **'New pot…'**
  String get newPotEllipsis;

  /// No description provided for @changePot.
  ///
  /// In en, this message translates to:
  /// **'Change pot'**
  String get changePot;

  /// No description provided for @choosePotTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a pot'**
  String get choosePotTitle;

  /// No description provided for @sharesPotWith.
  ///
  /// In en, this message translates to:
  /// **'Shares the pot with: {names}'**
  String sharesPotWith(String names);

  /// No description provided for @repottingMovedToPot.
  ///
  /// In en, this message translates to:
  /// **'Moved to pot {pot}'**
  String repottingMovedToPot(String pot);

  /// No description provided for @repottingRemovedFromPot.
  ///
  /// In en, this message translates to:
  /// **'Taken out of its pot'**
  String get repottingRemovedFromPot;

  /// No description provided for @repottingPotHint.
  ///
  /// In en, this message translates to:
  /// **'Picking a pot moves the plant into it when saved. A new pot takes the diameter and material above.'**
  String get repottingPotHint;

  /// No description provided for @historyFieldPot.
  ///
  /// In en, this message translates to:
  /// **'Pot'**
  String get historyFieldPot;

  /// No description provided for @plantsMoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No plant moved} one{1 plant moved} other{{count} plants moved}}'**
  String plantsMoved(int count);

  /// No description provided for @potEntryAction.
  ///
  /// In en, this message translates to:
  /// **'New entry for the pot'**
  String get potEntryAction;

  /// No description provided for @potEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Entry in {pot} — 1 plant} other{Entry in {pot} — {count} plants}}'**
  String potEntryTitle(String pot, int count);

  /// No description provided for @potEntryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add plants to the pot to record entries for it'**
  String get potEntryEmptyHint;

  /// No description provided for @waterPot.
  ///
  /// In en, this message translates to:
  /// **'Water the pot'**
  String get waterPot;

  /// No description provided for @potPlantPickerOtherPot.
  ///
  /// In en, this message translates to:
  /// **'In another pot: {pot}'**
  String potPlantPickerOtherPot(String pot);

  /// No description provided for @keepCurrentPot.
  ///
  /// In en, this message translates to:
  /// **'Keep the current pot'**
  String get keepCurrentPot;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String updateAvailable(String version);

  /// No description provided for @updateAvailableNoVersion.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateAvailableNoVersion;

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateInstall;

  /// No description provided for @updateDismiss.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get updateDismiss;

  /// No description provided for @updateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateCheck;

  /// No description provided for @updateCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String updateCurrentVersion(String version);

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version'**
  String get updateUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates'**
  String get updateCheckFailed;

  /// No description provided for @updateFound.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateFound;

  /// No description provided for @serverUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} of the server is available'**
  String serverUpdateAvailable(String version);

  /// No description provided for @serverOutdatedBanner.
  ///
  /// In en, this message translates to:
  /// **'Server outdated: {current} → {latest}'**
  String serverOutdatedBanner(String current, String latest);

  /// No description provided for @serverOutdatedDismiss.
  ///
  /// In en, this message translates to:
  /// **'Hide this notice'**
  String get serverOutdatedDismiss;

  /// No description provided for @wateringPostponedRain.
  ///
  /// In en, this message translates to:
  /// **'Watering postponed {days, plural, one{{days} day} other{{days} days}} for rain'**
  String wateringPostponedRain(int days);

  /// No description provided for @wateringPostponedCool.
  ///
  /// In en, this message translates to:
  /// **'Watering postponed {days, plural, one{{days} day} other{{days} days}} for cool weather'**
  String wateringPostponedCool(int days);

  /// No description provided for @wateringAdvancedHeat.
  ///
  /// In en, this message translates to:
  /// **'Watering brought forward {days, plural, one{{days} day} other{{days} days}} for heat'**
  String wateringAdvancedHeat(int days);

  /// No description provided for @wateringRainDetail.
  ///
  /// In en, this message translates to:
  /// **'{mm} mm of rain since the last watering or forecast'**
  String wateringRainDetail(String mm);

  /// No description provided for @wateringCoolDetail.
  ///
  /// In en, this message translates to:
  /// **'Cooler days than usual: the plant uses less water'**
  String get wateringCoolDetail;

  /// No description provided for @wateringHeatDetail.
  ///
  /// In en, this message translates to:
  /// **'Hotter, drier days than usual: the plant uses more water'**
  String get wateringHeatDetail;

  /// No description provided for @nextWateringOn.
  ///
  /// In en, this message translates to:
  /// **'Next watering: {date}'**
  String nextWateringOn(String date);

  /// No description provided for @locationExposedToRain.
  ///
  /// In en, this message translates to:
  /// **'Exposed to rain'**
  String get locationExposedToRain;

  /// No description provided for @locationExposedToRainHint.
  ///
  /// In en, this message translates to:
  /// **'Plants here get rain (outdoors, uncovered). With the weather forecast on, rain can postpone their watering and the dashboard warns about strong cold and heat.'**
  String get locationExposedToRainHint;

  /// No description provided for @wateringRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather-adjusted watering'**
  String get wateringRulesTitle;

  /// No description provided for @wateringRulesEnable.
  ///
  /// In en, this message translates to:
  /// **'Adjust watering to the weather'**
  String get wateringRulesEnable;

  /// No description provided for @wateringRulesEnableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Postpones watering when it rains on plants in locations exposed to rain, and brings it forward on hot days.'**
  String get wateringRulesEnableSubtitle;

  /// No description provided for @wateringRuleMinRain.
  ///
  /// In en, this message translates to:
  /// **'Minimum rain'**
  String get wateringRuleMinRain;

  /// No description provided for @wateringRuleMinRainHint.
  ///
  /// In en, this message translates to:
  /// **'Daily rain below this is ignored'**
  String get wateringRuleMinRainHint;

  /// No description provided for @wateringRuleRainEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Rain that counts'**
  String get wateringRuleRainEfficiency;

  /// No description provided for @wateringRuleRainEfficiencyHint.
  ///
  /// In en, this message translates to:
  /// **'Share of the rain that reaches the roots. 0% means rain never postpones'**
  String get wateringRuleRainEfficiencyHint;

  /// No description provided for @wateringRuleMaxPostpone.
  ///
  /// In en, this message translates to:
  /// **'Postpone at most'**
  String get wateringRuleMaxPostpone;

  /// No description provided for @wateringRuleMaxPostponeHint.
  ///
  /// In en, this message translates to:
  /// **'Never more than the plant\'s own interval either. 0 turns postponing off'**
  String get wateringRuleMaxPostponeHint;

  /// No description provided for @wateringRuleMaxAdvance.
  ///
  /// In en, this message translates to:
  /// **'Bring forward at most'**
  String get wateringRuleMaxAdvance;

  /// No description provided for @wateringRuleMaxAdvanceHint.
  ///
  /// In en, this message translates to:
  /// **'Never more than half the plant\'s interval either. 0 turns bringing forward off'**
  String get wateringRuleMaxAdvanceHint;

  /// No description provided for @wateringRuleMinDemand.
  ///
  /// In en, this message translates to:
  /// **'Least water used on a mild day'**
  String get wateringRuleMinDemand;

  /// No description provided for @wateringRuleMinDemandHint.
  ///
  /// In en, this message translates to:
  /// **'Compared with a typical day. 100% means mild days never postpone'**
  String get wateringRuleMinDemandHint;

  /// No description provided for @wateringRuleMaxDemand.
  ///
  /// In en, this message translates to:
  /// **'Most water used on a hot day'**
  String get wateringRuleMaxDemand;

  /// No description provided for @wateringRuleMaxDemandHint.
  ///
  /// In en, this message translates to:
  /// **'Compared with a typical day. 100% means heat never brings watering forward'**
  String get wateringRuleMaxDemandHint;

  /// No description provided for @wateringRulesReset.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get wateringRulesReset;

  /// No description provided for @wateringRuleDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{off} one{{days} day} other{{days} days}}'**
  String wateringRuleDays(int days);

  /// No description provided for @wateringRuleMm.
  ///
  /// In en, this message translates to:
  /// **'{mm} mm'**
  String wateringRuleMm(String mm);

  /// No description provided for @wateringRuleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default: {value}'**
  String wateringRuleDefault(String value);

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {url}'**
  String linkOpenFailed(String url);

  /// No description provided for @viewDocumentation.
  ///
  /// In en, this message translates to:
  /// **'View documentation'**
  String get viewDocumentation;

  /// No description provided for @workspacesHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get workspacesHelp;

  /// No description provided for @workspacesIntro.
  ///
  /// In en, this message translates to:
  /// **'A garden is a separate set of plants and records. It can live on this device only or on a Polypodium server, your own or one someone invited you to, so you can use several devices, keep a backup and share it with other people.'**
  String get workspacesIntro;

  /// No description provided for @serverStepBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the address of the Polypodium server you want to sync with. It can be a server you run yourself or one whose administrator gave you an account.'**
  String get serverStepBody;

  /// No description provided for @serverUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'For example, my-server.com or http://192.168.0.10:8080'**
  String get serverUrlHelper;

  /// No description provided for @noServerYet.
  ///
  /// In en, this message translates to:
  /// **'No server yet? See how to set one up'**
  String get noServerYet;

  /// No description provided for @loginStepBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your account on this server. If you don\'t have one, ask the server\'s administrator: they create accounts in the app.'**
  String get loginStepBody;

  /// No description provided for @disconnectWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect \"{name}\"?'**
  String disconnectWorkspaceTitle(String name);

  /// No description provided for @renameWorkspaceHelper.
  ///
  /// In en, this message translates to:
  /// **'The name only changes on this device.'**
  String get renameWorkspaceHelper;

  /// No description provided for @otherPlatformAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Polypodium on your phone'**
  String get otherPlatformAndroidTitle;

  /// No description provided for @otherPlatformAndroidBody.
  ///
  /// In en, this message translates to:
  /// **'Take your garden with you: on Android you record care right next to the plant, scan labels with the camera and see today\'s watering in a home screen widget. Scan the code with your phone or open Google Play.'**
  String get otherPlatformAndroidBody;

  /// No description provided for @otherPlatformAndroidAction.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play'**
  String get otherPlatformAndroidAction;

  /// No description provided for @otherPlatformDesktopTitle.
  ///
  /// In en, this message translates to:
  /// **'Polypodium on your computer'**
  String get otherPlatformDesktopTitle;

  /// No description provided for @otherPlatformDesktopBody.
  ///
  /// In en, this message translates to:
  /// **'There are also versions for Windows and Linux: a big screen to organize the garden, print labels and go through the history.'**
  String get otherPlatformDesktopBody;

  /// No description provided for @otherPlatformDesktopAction.
  ///
  /// In en, this message translates to:
  /// **'See downloads'**
  String get otherPlatformDesktopAction;

  /// No description provided for @otherPlatformSyncNote.
  ///
  /// In en, this message translates to:
  /// **'To see the same plants on both, connect both to the same server.'**
  String get otherPlatformSyncNote;

  /// No description provided for @dontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get dontShowAgain;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'On, at {time}'**
  String settingsRemindersOn(String time);

  /// No description provided for @settingsRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsRemindersOff;

  /// No description provided for @settingsAppearanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Theme: {theme}'**
  String settingsAppearanceSummary(String theme);

  /// No description provided for @settingsDataSummary.
  ///
  /// In en, this message translates to:
  /// **'Export and import backups'**
  String get settingsDataSummary;

  /// No description provided for @settingsAboutSummary.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsAboutSummary(String version);

  /// No description provided for @settingsAboutSummaryNoVersion.
  ///
  /// In en, this message translates to:
  /// **'Version, updates and links'**
  String get settingsAboutSummaryNoVersion;

  /// No description provided for @appWebsite.
  ///
  /// In en, this message translates to:
  /// **'Polypodium website'**
  String get appWebsite;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get openSourceLicenses;

  /// No description provided for @settingsWeatherOn.
  ///
  /// In en, this message translates to:
  /// **'On, via Open-Meteo'**
  String get settingsWeatherOn;

  /// No description provided for @settingsWeatherOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsWeatherOff;

  /// No description provided for @settingsWeatherServer.
  ///
  /// In en, this message translates to:
  /// **'From the garden\'s server'**
  String get settingsWeatherServer;

  /// No description provided for @weatherAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyze the weather forecast'**
  String get weatherAnalysisTitle;

  /// No description provided for @weatherAnalysisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Postpones watering when it rains on locations exposed to rain, brings it forward on hot days and shows the forecast for each location.'**
  String get weatherAnalysisSubtitle;

  /// No description provided for @weatherThirdPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sends data to a third-party service'**
  String get weatherThirdPartyTitle;

  /// No description provided for @weatherThirdPartyBody.
  ///
  /// In en, this message translates to:
  /// **'When on, the analysis queries Open-Meteo (open-meteo.com), a third-party service, about once a day. It receives this device\'s IP address and the approximate coordinates (rounded to about 1 km) of the locations that have coordinates. Names, plants, photos and entries are never sent.'**
  String get weatherThirdPartyBody;

  /// No description provided for @weatherThirdPartyOff.
  ///
  /// In en, this message translates to:
  /// **'While off, nothing is sent.'**
  String get weatherThirdPartyOff;

  /// No description provided for @weatherEnableDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on the weather analysis?'**
  String get weatherEnableDialogTitle;

  /// No description provided for @weatherEnableDialogFooter.
  ///
  /// In en, this message translates to:
  /// **'You can turn it off at any time; turning it off deletes the forecasts stored on the device.'**
  String get weatherEnableDialogFooter;

  /// No description provided for @weatherEnableConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn on and send'**
  String get weatherEnableConfirm;

  /// No description provided for @weatherStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Forecast updated on {date}'**
  String weatherStatusUpdated(String date);

  /// No description provided for @weatherStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Fetching the first forecast…'**
  String get weatherStatusPending;

  /// No description provided for @weatherStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'The last fetch failed. The app tries again in 1 hour.'**
  String get weatherStatusFailed;

  /// No description provided for @weatherStatusNoCoordinates.
  ///
  /// In en, this message translates to:
  /// **'No location has coordinates yet. Add them on each location\'s screen so it gets a forecast.'**
  String get weatherStatusNoCoordinates;

  /// No description provided for @weatherRulesSection.
  ///
  /// In en, this message translates to:
  /// **'Analysis parameters'**
  String get weatherRulesSection;

  /// No description provided for @weatherRulesSectionHint.
  ///
  /// In en, this message translates to:
  /// **'They apply to the garden that lives on this device only. Changing them recomputes the watering dates right away, without a new fetch.'**
  String get weatherRulesSectionHint;

  /// No description provided for @weatherRemoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Computed by the server'**
  String get weatherRemoteTitle;

  /// No description provided for @weatherRemoteBody.
  ///
  /// In en, this message translates to:
  /// **'In this garden the forecast and the watering adjustment come from the server, and this device sends nothing to Open-Meteo. The server\'s administrator turns the analysis on and tunes it in Server administration.'**
  String get weatherRemoteBody;

  /// No description provided for @weatherRemoteOn.
  ///
  /// In en, this message translates to:
  /// **'The server has the weather forecast on.'**
  String get weatherRemoteOn;

  /// No description provided for @weatherRemoteOff.
  ///
  /// In en, this message translates to:
  /// **'The server has the weather forecast off, or couldn\'t be reached.'**
  String get weatherRemoteOff;

  /// No description provided for @remindersBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked'**
  String get remindersBlockedTitle;

  /// No description provided for @remindersBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'The system doesn\'t let Polypodium show notifications. Allow them to get your reminders.'**
  String get remindersBlockedBody;

  /// No description provided for @remindersAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get remindersAllow;

  /// No description provided for @settingsRemindersBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked by the system'**
  String get settingsRemindersBlocked;

  /// No description provided for @remindersInexactTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders can be a few minutes late'**
  String get remindersInexactTitle;

  /// No description provided for @remindersInexactBody.
  ///
  /// In en, this message translates to:
  /// **'To get them right on time, allow exact alarms in the system settings.'**
  String get remindersInexactBody;

  /// No description provided for @remindersWhileOpenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On this computer they only work while Polypodium is open: at the chosen time, or when you open the app after it, a notice lists the day\'s care.'**
  String get remindersWhileOpenSubtitle;

  /// No description provided for @dueCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s care'**
  String get dueCareTitle;

  /// No description provided for @dueCareNames.
  ///
  /// In en, this message translates to:
  /// **'Needing care: {names}.'**
  String dueCareNames(String names);

  /// No description provided for @dueCareCount.
  ///
  /// In en, this message translates to:
  /// **'{count} plants need care today.'**
  String dueCareCount(int count);

  /// No description provided for @dueCareOpen.
  ///
  /// In en, this message translates to:
  /// **'Open agenda'**
  String get dueCareOpen;

  /// No description provided for @dueCareDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss for today'**
  String get dueCareDismiss;

  /// No description provided for @sessionExpiredBanner.
  ///
  /// In en, this message translates to:
  /// **'Your session in \"{workspace}\" has expired. Nothing syncs until you sign in again.'**
  String sessionExpiredBanner(String workspace);

  /// No description provided for @sessionSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get sessionSignInAgain;

  /// No description provided for @gardenAccessBanner.
  ///
  /// In en, this message translates to:
  /// **'This account no longer has access to the garden \"{workspace}\". The data on this device is still here, but it no longer syncs.'**
  String gardenAccessBanner(String workspace);

  /// No description provided for @gardenAccessOpenWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'See gardens'**
  String get gardenAccessOpenWorkspaces;

  /// No description provided for @startupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Polypodium couldn\'t start'**
  String get startupFailedTitle;

  /// No description provided for @startupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The app\'s settings couldn\'t be read. Your plants and photos were not deleted.'**
  String get startupFailedBody;

  /// No description provided for @startupRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get startupRetry;

  /// No description provided for @exportDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Export diagnostics'**
  String get exportDiagnostics;

  /// No description provided for @exportDiagnosticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A file with versions and the app\'s recent failures, to ask for help. No passwords, tokens or notes.'**
  String get exportDiagnosticsSubtitle;

  /// No description provided for @diagnosticsSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics saved to {path}'**
  String diagnosticsSavedTo(String path);

  /// No description provided for @diagnosticsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the diagnostics.'**
  String get diagnosticsFailed;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your internet connection and the address.'**
  String get errorNoConnection;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorInsecureConnection.
  ///
  /// In en, this message translates to:
  /// **'The secure connection to the server failed. Its certificate may be expired or invalid.'**
  String get errorInsecureConnection;

  /// No description provided for @errorUnexpectedResponse.
  ///
  /// In en, this message translates to:
  /// **'The response isn\'t from a Polypodium server. Check the address, or the proxy in front of the server.'**
  String get errorUnexpectedResponse;

  /// No description provided for @errorConnectionInterrupted.
  ///
  /// In en, this message translates to:
  /// **'The connection to the server was interrupted. Try again.'**
  String get errorConnectionInterrupted;

  /// No description provided for @errorRegistrationTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'This server asks for a registration token to create the first account. It\'s the value of REGISTRATION_TOKEN in its configuration.'**
  String get errorRegistrationTokenRequired;

  /// No description provided for @errorRegistrationTokenWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong registration token.'**
  String get errorRegistrationTokenWrong;

  /// No description provided for @registrationTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Registration token'**
  String get registrationTokenLabel;

  /// No description provided for @serverUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid address'**
  String get serverUrlInvalid;

  /// No description provided for @insecurePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the password unencrypted?'**
  String get insecurePasswordTitle;

  /// No description provided for @insecurePasswordBody.
  ///
  /// In en, this message translates to:
  /// **'The address {host} uses http://, without encryption. Anyone on the same network, or on the way to the server, can read your password. If you can, use https://.'**
  String insecurePasswordBody(String host);

  /// No description provided for @insecurePasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get insecurePasswordConfirm;

  /// No description provided for @copyLocalToExistingBody.
  ///
  /// In en, this message translates to:
  /// **'This device has a garden saved only on it. Do you want to copy it to the garden you signed in to? People sharing that garden will see the data too. What is already there doesn\'t change, and the garden on this device stays as it is.'**
  String get copyLocalToExistingBody;

  /// No description provided for @copyLocalAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLocalAction;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In en, this message translates to:
  /// **'What you filled in hasn\'t been saved yet.'**
  String get discardChangesBody;

  /// No description provided for @discardChangesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChangesConfirm;

  /// No description provided for @discardChangesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get discardChangesKeep;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. {reason}'**
  String saveFailed(String reason);

  /// No description provided for @speciesUseTyped.
  ///
  /// In en, this message translates to:
  /// **'Use \"{name}\"'**
  String speciesUseTyped(String name);

  /// No description provided for @speciesUseTypedHint.
  ///
  /// In en, this message translates to:
  /// **'Creates a species with this name'**
  String get speciesUseTypedHint;

  /// No description provided for @speciesFromGarden.
  ///
  /// In en, this message translates to:
  /// **'Already registered'**
  String get speciesFromGarden;

  /// No description provided for @speciesFromCommonPlants.
  ///
  /// In en, this message translates to:
  /// **'Common plant, with care suggestions'**
  String get speciesFromCommonPlants;

  /// No description provided for @speciesFromFlora.
  ///
  /// In en, this message translates to:
  /// **'Flora do Brasil'**
  String get speciesFromFlora;

  /// No description provided for @speciesSuggestionsFilled.
  ///
  /// In en, this message translates to:
  /// **'We filled in general suggestions for {name}. Check them and adjust to your home.'**
  String speciesSuggestionsFilled(String name);

  /// No description provided for @speciesFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'Not listed? Type the name and tap Use.'**
  String get speciesFieldHelper;

  /// No description provided for @scientificNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get scientificNameHelper;

  /// No description provided for @speciesSuggestionsOnPlant.
  ///
  /// In en, this message translates to:
  /// **'The species {name} will be created with general suggestions for watering, light and humidity. You can adjust everything later.'**
  String speciesSuggestionsOnPlant(String name);

  /// No description provided for @dontKnow.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get dontKnow;

  /// No description provided for @frequencyMissingNote.
  ///
  /// In en, this message translates to:
  /// **'Without an interval you get no reminders to water this plant. Start from a suggestion and adjust it later:'**
  String get frequencyMissingNote;

  /// No description provided for @frequencyFromSpeciesNote.
  ///
  /// In en, this message translates to:
  /// **'Left blank, the species\' interval applies: {days}.'**
  String frequencyFromSpeciesNote(String days);

  /// No description provided for @plantTypeSucculent.
  ///
  /// In en, this message translates to:
  /// **'Succulent or cactus'**
  String get plantTypeSucculent;

  /// No description provided for @plantTypeFoliage.
  ///
  /// In en, this message translates to:
  /// **'Foliage'**
  String get plantTypeFoliage;

  /// No description provided for @plantTypeFlower.
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get plantTypeFlower;

  /// No description provided for @plantTypeVegetable.
  ///
  /// In en, this message translates to:
  /// **'Vegetables and herbs'**
  String get plantTypeVegetable;

  /// No description provided for @frequencyQuickPick.
  ///
  /// In en, this message translates to:
  /// **'{type}: {days}'**
  String frequencyQuickPick(String type, String days);

  /// No description provided for @lastWateringLabel.
  ///
  /// In en, this message translates to:
  /// **'Last watering'**
  String get lastWateringLabel;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @otherDay.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get otherDay;

  /// No description provided for @daysAgoCount.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day ago} other{{days} days ago}}'**
  String daysAgoCount(int days);

  /// No description provided for @plantPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get plantPhotoOptional;

  /// No description provided for @plantPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'It becomes the first photo in the diary.'**
  String get plantPhotoHint;

  /// No description provided for @photoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the photos. Try again.'**
  String get photoPickFailed;

  /// No description provided for @linkedPlantsTitle.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is in use'**
  String linkedPlantsTitle(String name);

  /// No description provided for @speciesInUseBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One plant is of this species, so it can\'t be deleted. Change the plant\'s species or delete the plant first:} other{{count} plants are of this species, so it can\'t be deleted. Change their species or delete them first:}}'**
  String speciesInUseBody(int count);

  /// No description provided for @soilInUseBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One plant uses this soil, so it can\'t be deleted. Change the plant\'s soil or delete the plant first:} other{{count} plants use this soil, so it can\'t be deleted. Change their soil or delete them first:}}'**
  String soilInUseBody(int count);

  /// No description provided for @deleteUnusedSpeciesBody.
  ///
  /// In en, this message translates to:
  /// **'No plant is of this species. Its care sheet will be deleted.'**
  String get deleteUnusedSpeciesBody;

  /// No description provided for @deleteUnusedSoilBody.
  ///
  /// In en, this message translates to:
  /// **'No plant uses this soil. Species that recommend it lose that recommendation.'**
  String get deleteUnusedSoilBody;

  /// No description provided for @introDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data stays with you'**
  String get introDataTitle;

  /// No description provided for @introDataBody.
  ///
  /// In en, this message translates to:
  /// **'Everything works offline, with no account. Plants, photos and diary stay on this device.'**
  String get introDataBody;

  /// No description provided for @introDataBackup.
  ///
  /// In en, this message translates to:
  /// **'Make a backup whenever you want, in Settings.'**
  String get introDataBackup;

  /// No description provided for @introDataServer.
  ///
  /// In en, this message translates to:
  /// **'Want to use more than one device or share the garden? Connect a Polypodium server later, in Manage gardens.'**
  String get introDataServer;

  /// No description provided for @introRemindersDenied.
  ///
  /// In en, this message translates to:
  /// **'The notification permission wasn\'t granted, so reminders are off. You can allow it in the system settings and turn them on in Settings.'**
  String get introRemindersDenied;

  /// No description provided for @introRemindersUnsupported.
  ///
  /// In en, this message translates to:
  /// **'On a computer, reminders show up while the app is open. See the Agenda for what needs care each day.'**
  String get introRemindersUnsupported;

  /// No description provided for @introCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Know when to care'**
  String get introCareTitle;

  /// No description provided for @locationWeatherHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust watering to the weather'**
  String get locationWeatherHintTitle;

  /// No description provided for @locationWeatherHintBody.
  ///
  /// In en, this message translates to:
  /// **'With the coordinates, the app can delay watering when it rains and bring it forward on hot days. You can change this later in Settings.'**
  String get locationWeatherHintBody;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @wateringUndone.
  ///
  /// In en, this message translates to:
  /// **'Watering undone'**
  String get wateringUndone;

  /// No description provided for @undoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t undo. Delete the entry from the plant\'s diary.'**
  String get undoFailed;

  /// No description provided for @irrigationRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t record the watering. Try again.'**
  String get irrigationRecordFailed;

  /// No description provided for @waterMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Water plants'**
  String get waterMenuTooltip;

  /// No description provided for @waterDueCount.
  ///
  /// In en, this message translates to:
  /// **'Water only the ones due ({count})'**
  String waterDueCount(int count);

  /// No description provided for @waterDueNone.
  ///
  /// In en, this message translates to:
  /// **'No plant needs water right now'**
  String get waterDueNone;

  /// No description provided for @waterAllCount.
  ///
  /// In en, this message translates to:
  /// **'Water all ({count})'**
  String waterAllCount(int count);

  /// No description provided for @entrySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the entry. Your data is still here: try again.'**
  String get entrySaveFailed;

  /// No description provided for @productRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the product for this dose'**
  String get productRequired;

  /// No description provided for @numberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get numberInvalid;

  /// No description provided for @photoAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Polypodium can\'t access the camera or photos. Allow it in the device settings.'**
  String get photoAccessDenied;

  /// No description provided for @entryDateTitle.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get entryDateTitle;

  /// No description provided for @entryDateNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get entryDateNow;

  /// No description provided for @entryDatePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get entryDatePick;

  /// No description provided for @entryDateChange.
  ///
  /// In en, this message translates to:
  /// **'Change date and time'**
  String get entryDateChange;

  /// No description provided for @entryDateFuture.
  ///
  /// In en, this message translates to:
  /// **'That time hasn\'t come yet. Pick one in the past.'**
  String get entryDateFuture;

  /// No description provided for @repottingMovesLocked.
  ///
  /// In en, this message translates to:
  /// **'The soil and pot can\'t be changed here: the plant was already moved when the entry was created. To move it again, record a new repotting.'**
  String get repottingMovesLocked;

  /// No description provided for @plantMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String plantMenuTooltip(String name);

  /// No description provided for @plantMenuWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get plantMenuWater;

  /// No description provided for @plantMenuAddEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get plantMenuAddEntry;

  /// No description provided for @plantMenuSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get plantMenuSelect;

  /// No description provided for @selectAllPlants.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAllPlants;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @clearSearchAndFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get clearSearchAndFilters;

  /// No description provided for @noPlantsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No plants match these filters'**
  String get noPlantsMatchFilters;

  /// No description provided for @plantFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get plantFilters;

  /// No description provided for @plantFiltersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String plantFiltersCount(int count);

  /// No description provided for @plantFilterRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove filter: {name}'**
  String plantFilterRemove(String name);

  /// No description provided for @plantFilterGone.
  ///
  /// In en, this message translates to:
  /// **'No longer exists'**
  String get plantFilterGone;

  /// No description provided for @plantFilterCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get plantFilterCondition;

  /// No description provided for @plantFilterNeedsWater.
  ///
  /// In en, this message translates to:
  /// **'Needs water'**
  String get plantFilterNeedsWater;

  /// No description provided for @plantFilterPest.
  ///
  /// In en, this message translates to:
  /// **'With pests'**
  String get plantFilterPest;

  /// No description provided for @plantFilterChlorosis.
  ///
  /// In en, this message translates to:
  /// **'With chlorosis'**
  String get plantFilterChlorosis;

  /// No description provided for @plantFilterLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get plantFilterLocation;

  /// No description provided for @plantFilterNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get plantFilterNoLocation;

  /// No description provided for @plantFilterPot.
  ///
  /// In en, this message translates to:
  /// **'Pot'**
  String get plantFilterPot;

  /// No description provided for @plantFilterNoPot.
  ///
  /// In en, this message translates to:
  /// **'No pot'**
  String get plantFilterNoPot;

  /// No description provided for @plantFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get plantFilterClear;

  /// No description provided for @plantFilterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get plantFilterDone;

  /// No description provided for @plantFilterShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No plants} one{Show {count} plant} other{Show {count} plants}}'**
  String plantFilterShow(int count);

  /// No description provided for @agendaGroupByLocation.
  ///
  /// In en, this message translates to:
  /// **'Group by location'**
  String get agendaGroupByLocation;

  /// No description provided for @agendaGroupByDay.
  ///
  /// In en, this message translates to:
  /// **'Group by day'**
  String get agendaGroupByDay;

  /// No description provided for @agendaPostponeDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Postpone 1 day} other{Postpone {days} days}}'**
  String agendaPostponeDays(int days);

  /// No description provided for @agendaSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this time'**
  String get agendaSkip;

  /// No description provided for @agendaRestore.
  ///
  /// In en, this message translates to:
  /// **'Back to the original date'**
  String get agendaRestore;

  /// No description provided for @agendaPostponed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Task postponed} other{{count} tasks postponed}}'**
  String agendaPostponed(int count);

  /// No description provided for @agendaSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Task skipped this time} other{{count} tasks skipped this time}}'**
  String agendaSkipped(int count);

  /// No description provided for @agendaPostponedTag.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get agendaPostponedTag;

  /// No description provided for @agendaTaskOptions.
  ///
  /// In en, this message translates to:
  /// **'Options: {task}, {plant}'**
  String agendaTaskOptions(String task, String plant);

  /// No description provided for @agendaPostponeSelected.
  ///
  /// In en, this message translates to:
  /// **'Postpone selected'**
  String get agendaPostponeSelected;

  /// No description provided for @agendaMarkSelectedDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get agendaMarkSelectedDone;

  /// No description provided for @agendaDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Task recorded} other{{count} tasks recorded}}'**
  String agendaDoneCount(int count);

  /// No description provided for @agendaDoneUndone.
  ///
  /// In en, this message translates to:
  /// **'Entries undone'**
  String get agendaDoneUndone;

  /// No description provided for @agendaPesticideNeedsForm.
  ///
  /// In en, this message translates to:
  /// **'Record pesticide applications one by one, so you can tell which product was used.'**
  String get agendaPesticideNeedsForm;

  /// No description provided for @entryTypeBloom.
  ///
  /// In en, this message translates to:
  /// **'Flowering'**
  String get entryTypeBloom;

  /// No description provided for @noteHintBloom.
  ///
  /// In en, this message translates to:
  /// **'Colour, how many, scent, for how long...'**
  String get noteHintBloom;

  /// No description provided for @bloomHint.
  ///
  /// In en, this message translates to:
  /// **'How far along are the flowers? (optional)'**
  String get bloomHint;

  /// No description provided for @bloomStageBuds.
  ///
  /// In en, this message translates to:
  /// **'Buds'**
  String get bloomStageBuds;

  /// No description provided for @bloomStageOpen.
  ///
  /// In en, this message translates to:
  /// **'In bloom'**
  String get bloomStageOpen;

  /// No description provided for @bloomStageFading.
  ///
  /// In en, this message translates to:
  /// **'Fading'**
  String get bloomStageFading;

  /// No description provided for @bloomSeenIn.
  ///
  /// In en, this message translates to:
  /// **'Flowered in: {months}.'**
  String bloomSeenIn(String months);

  /// No description provided for @bloomSpeciesIn.
  ///
  /// In en, this message translates to:
  /// **'The species usually flowers in: {months}.'**
  String bloomSpeciesIn(String months);

  /// No description provided for @bloomOutOfSeason.
  ///
  /// In en, this message translates to:
  /// **'Here it happened at another time of year.'**
  String get bloomOutOfSeason;

  /// No description provided for @temperatureAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Cold and heat in the next 48 hours'**
  String get temperatureAlertTitle;

  /// No description provided for @temperatureAlertCold.
  ///
  /// In en, this message translates to:
  /// **'{day}: low of {degrees} °C'**
  String temperatureAlertCold(String day, int degrees);

  /// No description provided for @temperatureAlertHeat.
  ///
  /// In en, this message translates to:
  /// **'{day}: high of {degrees} °C'**
  String temperatureAlertHeat(String day, int degrees);

  /// No description provided for @temperatureAlertScope.
  ///
  /// In en, this message translates to:
  /// **'Only covers locations marked as exposed to rain.'**
  String get temperatureAlertScope;

  /// No description provided for @temperatureAlertSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Warn about cold and heat on the dashboard'**
  String get temperatureAlertSettingTitle;

  /// No description provided for @temperatureAlertSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows a warning when the forecast for the next 48 hours goes past the limits in outdoor locations: the ones marked as exposed to rain and with coordinates.'**
  String get temperatureAlertSettingSubtitle;

  /// No description provided for @temperatureAlertColdAt.
  ///
  /// In en, this message translates to:
  /// **'Cold: low of this or below'**
  String get temperatureAlertColdAt;

  /// No description provided for @temperatureAlertHeatAt.
  ///
  /// In en, this message translates to:
  /// **'Heat: high of this or above'**
  String get temperatureAlertHeatAt;

  /// No description provided for @temperatureDegrees.
  ///
  /// In en, this message translates to:
  /// **'{degrees} °C'**
  String temperatureDegrees(int degrees);

  /// No description provided for @navPlants.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get navPlants;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navRegisters.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navRegisters;

  /// No description provided for @navRegistersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What your plants share: species, places, pots, soils and the products you use.'**
  String get navRegistersSubtitle;

  /// No description provided for @dashboardAdd.
  ///
  /// In en, this message translates to:
  /// **'Record care or add a plant'**
  String get dashboardAdd;

  /// No description provided for @dashboardRecordCare.
  ///
  /// In en, this message translates to:
  /// **'Record care'**
  String get dashboardRecordCare;

  /// No description provided for @dashboardRecordCareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watering, fertilizing, pruning and more, for one or more plants'**
  String get dashboardRecordCareSubtitle;

  /// No description provided for @dashboardNewPlantSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add one more plant to the garden'**
  String get dashboardNewPlantSubtitle;

  /// No description provided for @dashboardPickPlants.
  ///
  /// In en, this message translates to:
  /// **'Which plants?'**
  String get dashboardPickPlants;

  /// No description provided for @dashboardContinueWith.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Pick the plants} =1{Continue with 1 plant} other{Continue with {count} plants}}'**
  String dashboardContinueWith(int count);

  /// No description provided for @errorAccountUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server can\'t do that from the app yet. Update the server and try again.'**
  String get errorAccountUnsupported;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong.'**
  String get errorWrongPassword;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get errorTooManyAttempts;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password too long: the limit is 72 characters, and accented letters and emoji count for more.'**
  String get passwordTooLong;

  /// No description provided for @myGarden.
  ///
  /// In en, this message translates to:
  /// **'My garden'**
  String get myGarden;

  /// No description provided for @gardenOpenThis.
  ///
  /// In en, this message translates to:
  /// **'Open this garden'**
  String get gardenOpenThis;

  /// No description provided for @gardenOpenNow.
  ///
  /// In en, this message translates to:
  /// **'This is the garden open now'**
  String get gardenOpenNow;

  /// No description provided for @gardenDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get gardenDetails;

  /// No description provided for @gardenLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get gardenLastSync;

  /// No description provided for @gardenNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced on this device yet'**
  String get gardenNeverSynced;

  /// No description provided for @gardenStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get gardenStatus;

  /// No description provided for @gardenStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to the server'**
  String get gardenStatusConnected;

  /// No description provided for @gardenStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected: nothing syncs until you sign in again'**
  String get gardenStatusDisconnected;

  /// No description provided for @gardenServerAddress.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get gardenServerAddress;

  /// No description provided for @gardenSpaceUsed.
  ///
  /// In en, this message translates to:
  /// **'Space on this device'**
  String get gardenSpaceUsed;

  /// No description provided for @gardenSectionGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get gardenSectionGarden;

  /// No description provided for @gardenSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get gardenSectionAccount;

  /// No description provided for @gardenSectionServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get gardenSectionServer;

  /// No description provided for @gardenRenameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The name changes only on this device'**
  String get gardenRenameSubtitle;

  /// No description provided for @gardenMembersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who sees and cares for this garden'**
  String get gardenMembersSubtitle;

  /// No description provided for @gardenMcpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect AI assistants to this garden'**
  String get gardenMcpSubtitle;

  /// No description provided for @gardenOpenOtherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This account\'s gardens on the same server'**
  String get gardenOpenOtherSubtitle;

  /// No description provided for @gardenNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creates an empty garden to share'**
  String get gardenNewSubtitle;

  /// No description provided for @gardenAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts, permissions, weather and AI access'**
  String get gardenAdminSubtitle;

  /// No description provided for @gardenDisconnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signs out on this device only; the data stays here'**
  String get gardenDisconnectSubtitle;

  /// No description provided for @gardenRemoveFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove from this device'**
  String get gardenRemoveFromDevice;

  /// No description provided for @gardenRemoveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deletes plants, entries and photos from here; the server doesn\'t change'**
  String get gardenRemoveSubtitle;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your other devices will have to sign in again'**
  String get changePasswordSubtitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat the new password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new one on your other devices.'**
  String get passwordChanged;

  /// No description provided for @logoutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get logoutEverywhere;

  /// No description provided for @logoutEverywhereSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ends every session of your account'**
  String get logoutEverywhereSubtitle;

  /// No description provided for @logoutEverywhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere?'**
  String get logoutEverywhereTitle;

  /// No description provided for @logoutEverywhereBody.
  ///
  /// In en, this message translates to:
  /// **'Every device using the account {email} stops syncing, this one included, until you sign in again with the password. Nothing is deleted. AI (MCP) access keeps working and is revoked separately.'**
  String logoutEverywhereBody(String email);

  /// No description provided for @logoutEverywhereDone.
  ///
  /// In en, this message translates to:
  /// **'Every session has ended.'**
  String get logoutEverywhereDone;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New password for {email}'**
  String resetPasswordTitle(String email);

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'This account\'s sessions end on every device. Give the person the new password; they can change it later.'**
  String get resetPasswordBody;

  /// No description provided for @resetPasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Password of {email} reset.'**
  String resetPasswordDone(String email);

  /// No description provided for @entryAuthorBy.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String entryAuthorBy(String name);

  /// No description provided for @entryAuthorEditedBy.
  ///
  /// In en, this message translates to:
  /// **'edited by {name}'**
  String entryAuthorEditedBy(String name);

  /// No description provided for @entryAuthorYou.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get entryAuthorYou;

  /// No description provided for @entryAuthorGone.
  ///
  /// In en, this message translates to:
  /// **'someone who left the garden'**
  String get entryAuthorGone;

  /// No description provided for @gardensTitle.
  ///
  /// In en, this message translates to:
  /// **'Gardens'**
  String get gardensTitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get loadFailedTitle;

  /// No description provided for @emptyPlantsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your plants to be reminded to water them and keep each one\'s history.'**
  String get emptyPlantsMessage;

  /// No description provided for @emptyPotsMessage.
  ///
  /// In en, this message translates to:
  /// **'Group the plants that share a pot to water and repot them together.'**
  String get emptyPotsMessage;

  /// No description provided for @emptySpeciesMessage.
  ///
  /// In en, this message translates to:
  /// **'A species holds the watering frequency and care that apply to all of its plants.'**
  String get emptySpeciesMessage;

  /// No description provided for @emptySoilsMessage.
  ///
  /// In en, this message translates to:
  /// **'Save the mixes you use to know which soil each plant is in.'**
  String get emptySoilsMessage;

  /// No description provided for @emptyLocationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Sort your plants by room or garden spot to care for one place at a time.'**
  String get emptyLocationsMessage;

  /// No description provided for @emptyDefensivosMessage.
  ///
  /// In en, this message translates to:
  /// **'Save the products you apply, with their waiting period, to be warned before harvesting.'**
  String get emptyDefensivosMessage;

  /// No description provided for @emptyActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get emptyActivityTitle;

  /// No description provided for @emptyActivityMessage.
  ///
  /// In en, this message translates to:
  /// **'Waterings, prunings and notes show up here, day by day, as you log them.'**
  String get emptyActivityMessage;

  /// No description provided for @emptyActivityAction.
  ///
  /// In en, this message translates to:
  /// **'See my plants'**
  String get emptyActivityAction;

  /// No description provided for @emptyAgendaTitle.
  ///
  /// In en, this message translates to:
  /// **'Your agenda starts with a plant'**
  String get emptyAgendaTitle;

  /// No description provided for @emptyAgendaMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a plant and its care shows up here on the right day.'**
  String get emptyAgendaMessage;

  /// No description provided for @agendaNoRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'No watering reminders yet'**
  String get agendaNoRemindersTitle;

  /// No description provided for @agendaNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} plant has no watering reminder} other{{count} plants have no watering reminder}}'**
  String agendaNoSchedule(int count);

  /// No description provided for @agendaNoScheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Set how many days apart to water, on the plant or its species.'**
  String get agendaNoScheduleHint;

  /// No description provided for @agendaNoScheduleAction.
  ///
  /// In en, this message translates to:
  /// **'See plants without a reminder'**
  String get agendaNoScheduleAction;

  /// No description provided for @plantFilterNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No watering reminder'**
  String get plantFilterNoSchedule;

  /// No description provided for @floraBrasilMenu.
  ///
  /// In en, this message translates to:
  /// **'Species database (Flora do Brasil)'**
  String get floraBrasilMenu;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @labelPotNotFound.
  ///
  /// In en, this message translates to:
  /// **'Pot not found in this space'**
  String get labelPotNotFound;

  /// No description provided for @backupLastDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last backup: today} one{Last backup {days} day ago} other{Last backup {days} days ago}}'**
  String backupLastDaysAgo(int days);

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup made on this device'**
  String get backupNever;

  /// No description provided for @backupReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your plants'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is only on this device. Keep a backup file somewhere else so nothing is lost if it breaks or goes missing.'**
  String get backupReminderBody;

  /// No description provided for @backupReminderAction.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupReminderAction;

  /// No description provided for @backupReminderLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get backupReminderLater;

  /// No description provided for @diaryExport.
  ///
  /// In en, this message translates to:
  /// **'Export diary'**
  String get diaryExport;

  /// No description provided for @diaryExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Diary as PDF'**
  String get diaryExportPdf;

  /// No description provided for @diaryExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet (CSV)'**
  String get diaryExportCsv;

  /// No description provided for @diarySavedTo.
  ///
  /// In en, this message translates to:
  /// **'Diary saved to {path}'**
  String diarySavedTo(String path);

  /// No description provided for @diaryFilePrefix.
  ///
  /// In en, this message translates to:
  /// **'diary'**
  String get diaryFilePrefix;

  /// No description provided for @diaryColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get diaryColumnDate;

  /// No description provided for @diaryColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get diaryColumnType;

  /// No description provided for @diaryColumnDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get diaryColumnDetails;

  /// No description provided for @diaryColumnNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get diaryColumnNote;

  /// No description provided for @diaryColumnPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get diaryColumnPhotos;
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
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
