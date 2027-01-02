// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navMyPlants => 'My Plants';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navSpecies => 'Species';

  @override
  String get navLocations => 'Locations';

  @override
  String get navSoils => 'Soils';

  @override
  String get navDefensivos => 'Pesticides';

  @override
  String get navSettings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAction => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get create => 'Create';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get notNow => 'Not now';

  @override
  String get all => 'All';

  @override
  String get optional => 'Optional';

  @override
  String get requiredField => 'Required field';

  @override
  String get requiredShort => 'Required';

  @override
  String get unknown => 'Unknown';

  @override
  String get none => 'None';

  @override
  String get defaultValue => 'Default';

  @override
  String get notInformed => 'Not set';

  @override
  String get notAllowed => 'Not allowed.';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get share => 'Share';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get rename => 'Rename';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get migrate => 'Migrate';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get positiveNumberRequired => 'Enter a positive number';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get nameRequired => 'Enter a name';

  @override
  String get nameLabel => 'Name';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get introSkip => 'Skip';

  @override
  String get introGetStarted => 'Get started';

  @override
  String get introWelcomeTitle => 'Welcome to Polypodium';

  @override
  String get introWelcomeBody =>
      'A care journal for your plant collection: what each one needs, everything you\'ve done for it and when it\'s time to water, all in one place. Getting started takes less than a minute.';

  @override
  String get introRemindersTitle => 'Watering reminders';

  @override
  String get introRemindersBody =>
      'Get a notification when it\'s time to water, following each plant\'s own schedule, at the time of day you choose.';

  @override
  String get introRemindersTimeLabel => 'Remind me at';

  @override
  String get introRemindersEnable => 'Turn on reminders';

  @override
  String get introRemindersEnabled => 'Reminders on!';

  @override
  String get introRemindersLaterNote =>
      'You can change this anytime in Settings.';

  @override
  String get dateFormatPattern => 'M/d/yyyy';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0';
  }

  @override
  String errorGeneric(String error) {
    return 'Error: $error';
  }

  @override
  String syncDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates synced',
      one: '1 update synced',
    );
    return '$_temp0';
  }

  @override
  String get syncOffline => 'No connection to the server — using local data';

  @override
  String get syncEssentialsTitle => 'Downloading your garden';

  @override
  String get syncEssentialsBody =>
      'Plants, species and locations first. The history keeps coming in the background afterwards.';

  @override
  String get syncInBackground =>
      'Syncing in the background — data may be incomplete';

  @override
  String syncProgressCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get pendingSync => 'Pending sync';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncing => 'Syncing...';

  @override
  String get allSynced => 'Everything synced';

  @override
  String pendingEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending events',
      one: '$count pending event',
    );
    return '$_temp0';
  }

  @override
  String get autoSync => 'Automatic sync';

  @override
  String get autoSyncOnSubtitle =>
      'Every 5 minutes (30 in battery saver on Android)';

  @override
  String get autoSyncOffSubtitle => 'Disabled — sync manually';

  @override
  String get localWorkspaceNoSync => 'Garden on this device only, no syncing';

  @override
  String get manageWorkspaces => 'Manage gardens';

  @override
  String get errorSessionExpired => 'Session expired. Please sign in again.';

  @override
  String get errorSyncReceive => 'Error receiving data from the server';

  @override
  String get errorSyncSend => 'Error sending data to the server';

  @override
  String get errorNotAuthenticated => 'Not authenticated';

  @override
  String get errorServerUnavailable => 'Server unavailable or invalid URL';

  @override
  String get errorAdminForbidden => 'You do not have administrator permission.';

  @override
  String get errorLoginFailed => 'Failed to sign in';

  @override
  String get errorRegisterFailed => 'Failed to create account';

  @override
  String get errorServerCommunication => 'Error communicating with the server';

  @override
  String get errorSpeciesInUse =>
      'A species with linked plants cannot be deleted.';

  @override
  String get errorSoilInUse => 'A soil with linked plants cannot be deleted.';

  @override
  String get locationUnsupportedPlatform =>
      'Geolocation is not supported on Linux desktop.';

  @override
  String get locationServiceDisabled =>
      'GPS is turned off. Enable it and try again.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get locationPermissionDeniedForever =>
      'Location permission permanently denied. Enable it in the device settings.';

  @override
  String locationFetchError(String error) {
    return 'Could not get the location: $error';
  }

  @override
  String get galleryPermissionDenied =>
      'Permission to access the gallery was denied';

  @override
  String get imageSavedToGallery => 'Image saved to gallery';

  @override
  String imageSaveError(String error) {
    return 'Error saving image: $error';
  }

  @override
  String shareError(String error) {
    return 'Error sharing: $error';
  }

  @override
  String get saveToGallery => 'Save to gallery';

  @override
  String get irrigationChannelName => 'Watering';

  @override
  String get irrigationChannelDescription =>
      'Watering reminders for your plants';

  @override
  String get irrigationNotificationTitle => 'Time to water! 🌿';

  @override
  String irrigationNotificationBody(String nickname) {
    return '$nickname needs to be watered today.';
  }

  @override
  String irrigationNotificationBodyMany(int count, String names) {
    return '$count plants need watering today: $names.';
  }

  @override
  String irrigationNotificationBodyCount(int count) {
    return '$count plants need water today.';
  }

  @override
  String get pesticideChannelName => 'Pesticides';

  @override
  String get pesticideChannelDescription => 'Pesticide reapplication reminders';

  @override
  String get pesticideNotificationTitle => 'Time to reapply! 🧪';

  @override
  String pesticideNotificationBody(String nickname) {
    return '$nickname needs a pesticide reapplication today.';
  }

  @override
  String pesticideNotificationBodyMany(int count, String names) {
    return '$count plants need reapplication today: $names.';
  }

  @override
  String pesticideNotificationBodyCount(int count) {
    return '$count plants need reapplication today.';
  }

  @override
  String get notificationActionWatered => 'Watered';

  @override
  String get notificationActionSnooze => 'Remind in 3 h';

  @override
  String get careChannelName => 'Other reminders';

  @override
  String get careChannelDescription =>
      'Recurring fertilizing, pruning and other care reminders';

  @override
  String careNotificationTitle(String type, String emoji) {
    return 'Reminder: $type $emoji';
  }

  @override
  String careNotificationBody(String nickname) {
    return 'Due today for $nickname.';
  }

  @override
  String careNotificationBodyMany(int count, String names) {
    return 'Due today for $count plants: $names.';
  }

  @override
  String careNotificationBodyCount(int count) {
    return 'Due today for $count plants.';
  }

  @override
  String get remindersSectionTitle => 'Reminders';

  @override
  String get remindersEmpty =>
      'No recurring reminders. Add one here, or fill in \"Repeat every\" when recording fertilizing, pruning, repotting or pesticide.';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get reminderTypeLabel => 'Care';

  @override
  String get reminderIntervalLabel => 'Every how many days';

  @override
  String get reminderIntervalInvalid =>
      'Enter a number of days between 1 and 365';

  @override
  String get reminderEnabledLabel => 'Enabled';

  @override
  String get reminderPaused => 'Paused';

  @override
  String reminderEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String reminderNextDate(String date) {
    return 'Next: $date';
  }

  @override
  String reminderOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue by $days days',
      one: 'Overdue by $days day',
    );
    return '$_temp0';
  }

  @override
  String reminderLastDone(String date) {
    return 'Last: $date';
  }

  @override
  String get reminderNeverDone => 'Not recorded yet';

  @override
  String get agendaOverdue => 'Overdue';

  @override
  String get agendaToday => 'Today';

  @override
  String agendaNextDays(int days) {
    return 'Next $days days';
  }

  @override
  String get agendaTomorrow => 'Tomorrow';

  @override
  String get agendaRecord => 'Record';

  @override
  String get agendaPesticideTask => 'Pesticide reapplication';

  @override
  String get agendaAllCaughtUp => 'All caught up! 🌿';

  @override
  String agendaAllCaughtUpHint(int days) {
    return 'No care due in the next $days days.';
  }

  @override
  String homeWidgetDueCount(int count) {
    return '$count due today';
  }

  @override
  String homeWidgetOverdue(int days) {
    return '$days d late';
  }

  @override
  String get homeWidgetToday => 'today';

  @override
  String homeWidgetMore(int count) {
    return '+$count more';
  }

  @override
  String get deleteReminderTitle => 'Delete reminder?';

  @override
  String get deleteReminderBody =>
      'The diary entries are kept; only the reminder is removed.';

  @override
  String get historyPlantAdded => 'Plant added to the system:';

  @override
  String get historyFieldNickname => 'Nickname';

  @override
  String get historyFieldSpecies => 'Species';

  @override
  String get historyFieldSoil => 'Soil';

  @override
  String get historyFieldLocation => 'Location';

  @override
  String get historyFieldAcquisitionDate => 'Acquisition date';

  @override
  String get historyFieldWateringFrequency => 'Watering frequency';

  @override
  String get historyAcquiredOn => 'Acquired on';

  @override
  String historyCustomWatering(String days) {
    return 'Custom watering: $days';
  }

  @override
  String get historyUpdatedHeader => 'Updated information:';

  @override
  String get searchPlantsHint => 'Search plants...';

  @override
  String get searchSpeciesHint => 'Search species...';

  @override
  String get searchSoilsHint => 'Search soils...';

  @override
  String get searchLocationsHint => 'Search locations...';

  @override
  String get sortWateringNeeds => 'Watering needs';

  @override
  String get sortNameAZ => 'Name (A-Z)';

  @override
  String get sortNameZA => 'Name (Z-A)';

  @override
  String get sortLastWatered => 'Last watered';

  @override
  String get sortDateAdded => 'Date added';

  @override
  String get sortPopularNameAZ => 'Popular Name (A-Z)';

  @override
  String get sortPopularNameZA => 'Popular Name (Z-A)';

  @override
  String get sortScientificNameAZ => 'Scientific Name (A-Z)';

  @override
  String get sortScientificNameZA => 'Scientific Name (Z-A)';

  @override
  String get sortNewestFirst => 'Newest first';

  @override
  String get sortOldestFirst => 'Oldest first';

  @override
  String get sortByType => 'By type';

  @override
  String get sortTooltip => 'Sort';

  @override
  String errorLoadingPlants(String error) {
    return 'Error loading plants: $error';
  }

  @override
  String get noPlantsFound => 'No plants found';

  @override
  String get noPlantsRegistered => 'No plants registered';

  @override
  String get allPlantsArchived => 'All plants are archived';

  @override
  String get allPlantsArchivedHint =>
      'Turn on \"Show archived\" in the menu to see them, or tap + to add a new plant.';

  @override
  String deletePlantsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count plants?',
      one: 'Delete $count plant?',
    );
    return '$_temp0';
  }

  @override
  String get deletePlantsBody => 'All records of these plants will be removed.';

  @override
  String get deletePlantTitle => 'Delete plant?';

  @override
  String get deletePlantBody => 'All records of this plant will be removed.';

  @override
  String get deletePlantArchiveHint =>
      'To keep its diary, consider archiving it instead.';

  @override
  String get deletePlantsArchiveHint =>
      'To keep their diaries, consider archiving them instead.';

  @override
  String get plantStatusActive => 'Active';

  @override
  String get plantStatusDead => 'Dead';

  @override
  String get plantStatusDonated => 'Donated';

  @override
  String get plantStatusArchived => 'Archived';

  @override
  String get plantStatusMarkDead => 'Mark as dead';

  @override
  String get plantStatusMarkDonated => 'Mark as donated';

  @override
  String get plantStatusArchive => 'Archive';

  @override
  String get plantStatusReactivate => 'Reactivate';

  @override
  String get plantStatusChange => 'Change status';

  @override
  String plantStatusSince(String status, String date) {
    return '$status since $date';
  }

  @override
  String get plantInactiveHint =>
      'No reminders while inactive. The diary is kept.';

  @override
  String get showArchivedPlants => 'Show archived';

  @override
  String get historyFieldStatus => 'Status';

  @override
  String get historyFieldParent => 'Cutting of';

  @override
  String speciesSurvivalRate(int total, int percent, int alive) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Survival: $percent% ($alive of $total plants)',
      one: 'Survival: $percent% ($alive of $total plant)',
    );
    return '$_temp0';
  }

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String get bulkEntryButton => 'Bulk entry';

  @override
  String get waterSelected => 'Water selected';

  @override
  String get bulkEntrySelected => 'Add entry for selected';

  @override
  String get waterAll => 'Water all';

  @override
  String irrigationRecordedForPlants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Watering recorded for $count plants',
      one: 'Watering recorded for $count plant',
    );
    return '$_temp0';
  }

  @override
  String get noPlantsAtLocation => 'No plants at this location';

  @override
  String get plantsAtLocationHint =>
      'Assign this location to a plant to see it here.';

  @override
  String get noPlantsOfSpecies => 'No plants of this species';

  @override
  String get plantsOfSpeciesHint =>
      'Add a plant of this species to see it here.';

  @override
  String get editPlant => 'Edit plant';

  @override
  String get newPlant => 'New plant';

  @override
  String get addPlant => 'Add plant';

  @override
  String get sectionIdentification => 'Identification';

  @override
  String get sectionCare => 'Care';

  @override
  String get sectionDetails => 'Details';

  @override
  String get sectionInformation => 'Information';

  @override
  String get sectionCoordinates => 'Coordinates';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameHint => 'E.g.: Living room fern';

  @override
  String get nicknameRequired => 'Enter a nickname';

  @override
  String get speciesRequired => 'Select a species';

  @override
  String get selectSpeciesFromList => 'Select a species from the list';

  @override
  String get newSoilType => 'New soil type';

  @override
  String get newLocation => 'New location';

  @override
  String get irrigationFrequencyLabel => 'Watering frequency (days)';

  @override
  String get irrigationFrequencyShort => 'Watering frequency';

  @override
  String get irrigationFrequencyHelper =>
      'If set, the app will send watering reminders.';

  @override
  String get recommendedSuffix => '(recommended)';

  @override
  String get locationLabel => 'Location';

  @override
  String get acquisitionDateLabel => 'Acquisition date';

  @override
  String get acquiredOnLabel => 'Acquired on';

  @override
  String get plantNotFound => 'Plant not found';

  @override
  String get soilLabel => 'Soil';

  @override
  String get needsWater => 'Needs water!';

  @override
  String get lastWateringNotRecorded => 'Last watering not recorded';

  @override
  String daysOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '$days day overdue',
    );
    return '$_temp0';
  }

  @override
  String get wateredNow => 'Watered now';

  @override
  String get irrigationRecorded => 'Watering recorded!';

  @override
  String get entriesTitle => 'Entries';

  @override
  String get entryTypesTitle => 'Entry types';

  @override
  String get filterTypes => 'Filter types';

  @override
  String get noEntriesFound => 'No entries found';

  @override
  String get deleteEntryTitle => 'Delete entry?';

  @override
  String get severityMild => 'Mild';

  @override
  String get severityModerate => 'Moderate';

  @override
  String get severitySevere => 'Severe';

  @override
  String get severityActive => 'Active';

  @override
  String get pestBadge => 'Pest';

  @override
  String get pesticideActiveControlBadge => 'Pest control';

  @override
  String get pesticideReapplyBadge => 'Reapply';

  @override
  String get waterBadge => 'Water';

  @override
  String get dueToday => 'Due today';

  @override
  String nextPesticideApplication(String date) {
    return 'Next application: $date';
  }

  @override
  String get needsPesticideApplication => 'Apply pesticide!';

  @override
  String get pesticideApproachingTitle => 'Pesticide due soon';

  @override
  String nextPesticideInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Next application in $days days',
      one: 'Next application in $days day',
    );
    return '$_temp0';
  }

  @override
  String get entryTypeIrrigation => 'Watering';

  @override
  String get entryTypeFertilizer => 'Fertilizing';

  @override
  String get entryTypePruning => 'Pruning';

  @override
  String get entryTypeObservation => 'Observation';

  @override
  String get entryTypeHeight => 'Height';

  @override
  String get entryTypeChlorosis => 'Chlorosis';

  @override
  String get entryTypePest => 'Pests';

  @override
  String get entryTypePesticide => 'Pesticides';

  @override
  String get entryTypeOther => 'Other';

  @override
  String get entryTypeHistory => 'History';

  @override
  String get entryTypeRepotting => 'Repotting';

  @override
  String get newEntryTitle => 'New Entry';

  @override
  String newBulkEntryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New entry ($count plants)',
      one: 'New entry ($count plant)',
    );
    return '$_temp0';
  }

  @override
  String get entryTypeCardTitle => 'Entry type';

  @override
  String get notesTitle => 'Notes';

  @override
  String get noteHintIrrigation => 'Anything in the water? Any observations?';

  @override
  String get noteHintFertilizer => 'Frequency, application method...';

  @override
  String get noteHintPruning => 'How was the plant before pruning?';

  @override
  String get noteHintObservation => 'How is the plant today?';

  @override
  String get noteHintHeight => 'Any observations about growth?';

  @override
  String get noteHintChlorosis => 'Which leaves are affected?';

  @override
  String get noteHintPest => 'Where was it found? Any treatment?';

  @override
  String get noteHintPesticide =>
      'Where was it applied? Any reaction from the plant?';

  @override
  String get noteHintRepotting => 'How were the roots? Was the plant divided?';

  @override
  String get noteHintDefault => 'Optional notes...';

  @override
  String get photoTitle => 'Photo';

  @override
  String get saveEntry => 'Save entry';

  @override
  String saveEntryForPlants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save for $count plants',
      one: 'Save for $count plant',
    );
    return '$_temp0';
  }

  @override
  String get pruningFormation => 'Formation';

  @override
  String get pruningCleaning => 'Cleaning';

  @override
  String get pruningRejuvenation => 'Rejuvenation';

  @override
  String get pruningHarvest => 'Harvest';

  @override
  String get pruningReasonHint => 'Reason (optional)';

  @override
  String get irrigationScarce => 'Scarce';

  @override
  String get irrigationScarceDesc => 'Soil slightly moist';

  @override
  String get irrigationModerate => 'Moderate';

  @override
  String get irrigationModerateDesc => 'Normal watering, soil well moistened';

  @override
  String get irrigationIntense => 'Intense';

  @override
  String get irrigationIntenseDesc => 'Soaked soil / long duration';

  @override
  String get irrigationIntensityHint => 'Watering intensity (optional)';

  @override
  String get fertilizerProductsHint => 'Product(s) used — optional';

  @override
  String get productLabel => 'Product';

  @override
  String get productHint => 'E.g.: Growth fertilizer';

  @override
  String get doseLabel => 'Dose';

  @override
  String get addProduct => 'Add product';

  @override
  String get pesticideProductsHint => 'Applied pesticide(s)';

  @override
  String get pesticideDoseLabel => 'Dose/Amount';

  @override
  String get pesticideDoseHint => 'E.g.: 2ml/L';

  @override
  String get addDefensivo => 'Add pesticide';

  @override
  String get defensivoRequired => 'Select a pesticide';

  @override
  String get pesticideRecurrenceLabel => 'Repeat application in (optional)';

  @override
  String get pesticideRecurrenceHint =>
      'Leave blank to skip the reapplication reminder.';

  @override
  String get entryReminderLabel => 'Repeat every (optional)';

  @override
  String get entryReminderHint =>
      'Creates or updates this care\'s reminder, shown under Reminders and in the agenda. Leave blank to keep it as is.';

  @override
  String get pesticideReminderInfoTitle => 'Pesticide reapplication';

  @override
  String get pesticideReminderInfoBody =>
      'This reminder comes from the latest pesticide entry. To change it, record a new application with another interval, or with none to end it.';

  @override
  String get pesticideReminderRecord => 'Record application';

  @override
  String get daysSuffix => 'days';

  @override
  String get healthScoreHint => 'Plant health score (optional)';

  @override
  String get healthCritical => 'Critical';

  @override
  String get healthBad => 'Bad';

  @override
  String get healthRegular => 'Fair';

  @override
  String get healthGood => 'Good';

  @override
  String get healthExcellent => 'Excellent';

  @override
  String healthSummary(int score) {
    return 'Health $score/5';
  }

  @override
  String get heightSectionTitle => 'Plant height';

  @override
  String get heightCmLabel => 'Height in cm';

  @override
  String get heightHint => 'E.g.: 32.5';

  @override
  String get heightInvalid => 'Enter a valid height in cm';

  @override
  String get heightMeasureHint =>
      'Measure from soil level to the tallest leaf.';

  @override
  String get severitySelectHint => 'Select the severity *';

  @override
  String get chlorosisCured => 'Cured';

  @override
  String get chlorosisCuredDesc => 'Plant with no active chlorosis';

  @override
  String get chlorosisMildDesc => 'Few yellowing leaves';

  @override
  String get chlorosisModerateDesc => 'Several leaves affected';

  @override
  String get chlorosisSevereDesc => 'Most leaves affected';

  @override
  String get pestTypeLabel => 'Pest type';

  @override
  String get pestTypeHint => 'E.g.: Mealybug, Aphid, Mite...';

  @override
  String get pestTypeRequired => 'Enter the pest type';

  @override
  String get pestSeverityHint => 'Infestation severity *';

  @override
  String get pestEradicated => 'Eradicated';

  @override
  String get pestEradicatedDesc => 'Plant free of pests';

  @override
  String get pestMildDesc => 'Few individuals / small area';

  @override
  String get pestModerateDesc => 'Several areas affected';

  @override
  String get pestSevereDesc => 'Widespread infestation';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '$count product',
    );
    return '$_temp0';
  }

  @override
  String get viewDiary => 'Diary';

  @override
  String get viewCharts => 'Charts';

  @override
  String get viewPhotos => 'Photos';

  @override
  String get chartGrowthTitle => 'Growth';

  @override
  String get chartHealthTitle => 'Overall health';

  @override
  String get chartWateringTitle => 'Watering regularity';

  @override
  String get chartNeedTwoHeights =>
      'Record the height at least twice to see the growth curve.';

  @override
  String get chartNeedTwoHealth =>
      'Record observations with a health score to see the trend.';

  @override
  String get chartNeedTwoWaterings =>
      'Record at least two waterings to see the intervals.';

  @override
  String get chartsEmpty =>
      'No chart data yet. Log heights, health scores and waterings in the diary.';

  @override
  String get photosEmpty =>
      'No photos in the entries yet. Add photos to entries to build the visual timeline.';

  @override
  String chartWateringSummary(String avg, int ideal) {
    return 'Average: every $avg days · Ideal: every $ideal days';
  }

  @override
  String chartWateringAvgOnly(String avg) {
    return 'Average: every $avg days';
  }

  @override
  String get chartIdealLabel => 'Ideal';

  @override
  String get editSpecies => 'Edit species';

  @override
  String get newSpecies => 'New species';

  @override
  String get addSpecies => 'Add species';

  @override
  String get popularNameLabel => 'Popular name';

  @override
  String get scientificNameLabel => 'Scientific name';

  @override
  String get scientificNameHint => 'E.g.: Nephrolepis exaltata';

  @override
  String get defaultIrrigationFrequencyLabel =>
      'Default watering frequency (days)';

  @override
  String get recommendedSoils => 'Recommended soils';

  @override
  String get speciesFieldLabel => 'Species';

  @override
  String get speciesSearchFieldHint =>
      'Search the official or local database...';

  @override
  String get noSpeciesFound => 'No species found';

  @override
  String get noSpeciesRegistered => 'No species registered';

  @override
  String get deleteSpeciesTitle => 'Delete species?';

  @override
  String get floraBrasilBanner =>
      'Using official data from Flora e Funga do Brasil (JBRJ).';

  @override
  String totalSpeciesAvailable(String count) {
    return 'Total species available: $count';
  }

  @override
  String lastUpdate(String date) {
    return 'Last update: $date';
  }

  @override
  String get downloadUpdatedDataset => 'Download updated version (JBRJ)';

  @override
  String get datasetDownloadStarted =>
      'Starting download of the official dataset...';

  @override
  String get datasetUpdated => 'Dataset updated successfully!';

  @override
  String datasetUpdateError(String error) {
    return 'Error updating: $error';
  }

  @override
  String get speciesCareTitle => 'Species care';

  @override
  String get lightLabel => 'Light';

  @override
  String get lightFullSun => 'Full sun';

  @override
  String get lightPartialShade => 'Partial shade';

  @override
  String get lightIndirectBright => 'Bright indirect light';

  @override
  String get lightShade => 'Shade';

  @override
  String get humidityLabel => 'Humidity';

  @override
  String get humidityLow => 'Low';

  @override
  String get humidityMedium => 'Medium';

  @override
  String get humidityHigh => 'High';

  @override
  String get petToxicityLabel => 'Pet toxicity';

  @override
  String get petToxicityUnknown => 'Unknown';

  @override
  String get petToxicityNonToxic => 'Non-toxic';

  @override
  String get petToxicityToxic => 'Toxic';

  @override
  String get toxicToPetsBadge => 'Toxic to pets';

  @override
  String get floweringLabel => 'Flowering months';

  @override
  String floweringIn(String months) {
    return 'Flowers in: $months';
  }

  @override
  String get careNotesLabel => 'Care notes';

  @override
  String get soilSandy => 'Sandy';

  @override
  String get soilClay => 'Clay';

  @override
  String get soilLoamy => 'Loam';

  @override
  String get soilPeaty => 'Peaty';

  @override
  String get soilChalky => 'Chalky';

  @override
  String get soilSilty => 'Silty';

  @override
  String get soilLatosol => 'Latosol';

  @override
  String get soilArgisol => 'Argisol';

  @override
  String get soilTerraRoxa => 'Terra Roxa';

  @override
  String get soilMassape => 'Massapê';

  @override
  String get soilAlluvial => 'Alluvial/Floodplain';

  @override
  String get soilTerraVegetal => 'Topsoil';

  @override
  String get soilPottingMix => 'Potting Mix';

  @override
  String get soilWormCastings => 'Worm Castings';

  @override
  String get soilSucculentMix => 'Succulent Mix';

  @override
  String get soilCoconutFiber => 'Coconut Fiber';

  @override
  String get soilManure => 'Aged Manure';

  @override
  String get soilSandyDesc => 'High drainage, low nutrient retention.';

  @override
  String get soilClayDesc => 'High water retention, tends to compact.';

  @override
  String get soilLoamyDesc => 'Balanced mix of sand, silt and clay.';

  @override
  String get soilPeatyDesc =>
      'Rich in organic matter, retains a lot of moisture.';

  @override
  String get soilChalkyDesc => 'Stony and alkaline, good drainage.';

  @override
  String get soilSiltyDesc => 'Retains moisture well, fertile and soft.';

  @override
  String get soilLatosolDesc =>
      'Rich in iron and aluminum. Very porous and well drained.';

  @override
  String get soilArgisolDesc => 'Clay accumulation at depth. Erosion risk.';

  @override
  String get soilTerraRoxaDesc =>
      'Volcanic origin. Extremely fertile with a reddish color.';

  @override
  String get soilMassapeDesc =>
      'Dark, very clayey and fertile. Typical of NE Brazil.';

  @override
  String get soilAlluvialDesc =>
      'River sediments. Naturally fertile and young.';

  @override
  String get soilTerraVegetalDesc =>
      'Mineral soil mixed with decomposed plant matter.';

  @override
  String get soilPottingMixDesc =>
      'Balanced mix of peat, pine bark and perlite.';

  @override
  String get soilWormCastingsDesc =>
      'Rich in NPK and microorganisms. Great fertilizer.';

  @override
  String get soilSucculentMixDesc =>
      'High drainage. 50% organic and 50% sand or perlite.';

  @override
  String get soilCoconutFiberDesc =>
      'Improves aeration and keeps moisture controlled.';

  @override
  String get soilManureDesc =>
      'Rich organic fertilizer. Always use it decomposed.';

  @override
  String get editSoil => 'Edit soil';

  @override
  String get newSoil => 'New Soil';

  @override
  String get createSoil => 'Create soil';

  @override
  String get selectSoilTitle => 'Select Soil';

  @override
  String get soilTypeLabel => 'Soil type';

  @override
  String get soilNameLabel => 'Soil Name';

  @override
  String get soilNameHint => 'E.g.: Premium Organic Soil';

  @override
  String get compositionLabel => 'Composition (optional)';

  @override
  String get compositionHint =>
      'E.g.: 40% humus, 30% perlite, 30% coconut fiber';

  @override
  String get compositionHelper => 'One line describing the mix.';

  @override
  String get imageSourceLabel => 'Image Source (optional)';

  @override
  String get imageSourceHint => 'E.g.: https://example.com/photo';

  @override
  String imageSource(String source) {
    return 'Source: $source';
  }

  @override
  String get tapToChangeImage => 'Tap to change the image';

  @override
  String get noSoilsFound => 'No soils found';

  @override
  String get noSoilsRegistered => 'No soil types registered';

  @override
  String get deleteSoilTitle => 'Delete soil?';

  @override
  String get editDefensivo => 'Edit pesticide';

  @override
  String get newDefensivo => 'New Pesticide';

  @override
  String get createDefensivo => 'Create pesticide';

  @override
  String get selectDefensivoTitle => 'Select Pesticide';

  @override
  String get defensivoFieldLabel => 'Pesticide';

  @override
  String get defensivoNameLabel => 'Pesticide Name';

  @override
  String get defensivoNameHint => 'E.g.: Bordeaux mixture';

  @override
  String get defensivoCategoryLabel => 'Category';

  @override
  String get defensivoCategoryInsecticide => 'Insecticide';

  @override
  String get defensivoCategoryFungicide => 'Fungicide';

  @override
  String get defensivoCategoryHerbicide => 'Herbicide';

  @override
  String get defensivoCategoryAcaricide => 'Acaricide';

  @override
  String get defensivoCategoryBactericide => 'Bactericide';

  @override
  String get defensivoCategoryNematicide => 'Nematicide';

  @override
  String get defensivoCategoryCustom => 'Other';

  @override
  String get defensivoCustomCategoryLabel => 'Custom category';

  @override
  String get defensivoCustomCategoryHint => 'E.g.: Biological';

  @override
  String get defensivoCompositionLabel =>
      'Composition and application instructions (optional)';

  @override
  String get defensivoCompositionHint =>
      'E.g.: Active ingredient, recommended dose, how to apply';

  @override
  String get defensivoCarenciaLabel =>
      'Withdrawal / re-entry period (optional)';

  @override
  String get defensivoCarenciaHint => 'Days';

  @override
  String get searchDefensivosHint => 'Search pesticides...';

  @override
  String get noDefensivosFound => 'No pesticides found';

  @override
  String get noDefensivosRegistered => 'No pesticides registered';

  @override
  String get deleteDefensivoTitle => 'Delete pesticide?';

  @override
  String get deleteDefensivoBody =>
      'Records that already used this pesticide will not be affected.';

  @override
  String get editLocation => 'Edit location';

  @override
  String get addLocation => 'Add location';

  @override
  String get locationNameHint => 'E.g.: Living room, Balcony, Bedroom';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String outOfRange(String min, String max) {
    return 'Out of range [$min, $max]';
  }

  @override
  String get gettingLocation => 'Getting location...';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String get noLocationsFound => 'No locations found';

  @override
  String get noLocationsRegistered => 'No locations registered';

  @override
  String get deleteLocationTitle => 'Delete location?';

  @override
  String get deleteLocationBody =>
      'Plants linked to this location will not be deleted, but will be left without a location.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsSync => 'Sync';

  @override
  String get settingsData => 'Data';

  @override
  String get wateringNotifications => 'Watering Notifications';

  @override
  String get wateringNotificationsSubtitle => 'Enable or disable reminders';

  @override
  String get notificationTime => 'Reminder time';

  @override
  String get notificationTimeSubtitle => 'When watering reminders are shown';

  @override
  String get transparencyAndBlur => 'Transparency and Blur';

  @override
  String get transparencyAndBlurSubtitle => 'Visual effects on cards and menus';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get noRemoteWorkspaces =>
      'No garden on a server yet. To use the same garden on several devices, connect to the address of a Polypodium server. Don\'t have a server? The documentation shows how to run your own.';

  @override
  String get addRemoteWorkspace => 'Connect to a server';

  @override
  String reconnectWorkspace(String name) {
    return 'Reconnect \"$name\"';
  }

  @override
  String get disconnectBody =>
      'You\'ll be signed out on this device. The data already downloaded stays here, but it stops syncing until you sign in again. Nothing is deleted on the server.';

  @override
  String deleteWorkspaceTitle(String name) {
    return 'Remove \"$name\" from this device?';
  }

  @override
  String get deleteWorkspaceBody =>
      'This erases this garden\'s plants, records and photos from this device. Your account and the data on the server are not affected: connect again to download them.\n\nChanges that haven\'t synced yet will be lost.';

  @override
  String get adminPermissionLost =>
      'You no longer have administrator permission.';

  @override
  String get renameWorkspace => 'Rename garden';

  @override
  String get localChip => 'Local';

  @override
  String get localNoSync => 'Local — does not sync';

  @override
  String get dataOnlyOnDevice => 'Data only on this device';

  @override
  String diskUsage(String total, String photos) {
    return 'On this device: $total (photos $photos)';
  }

  @override
  String diskUsageTotal(String total) {
    return 'All gardens on this device: $total';
  }

  @override
  String get serverAdministration => 'Server administration';

  @override
  String get serverAddressTitle => 'Server address';

  @override
  String get createFirstAccountTitle => 'Create the server\'s first account';

  @override
  String get migrateLocalDataTitle => 'Migrate local data?';

  @override
  String get migrateLocalDataBody =>
      'This device has a garden saved only on it. Do you want to copy it to this server now? Your plants, species, locations, records and photos are sent, and the garden on this device stays as it is.';

  @override
  String get serverUrlLabel => 'Server URL';

  @override
  String get firstAccountInfo =>
      'This server has no accounts yet. The account you create now becomes the server\'s administrator: it signs in here and creates the accounts of everyone else.';

  @override
  String get workspaceNameLabel => 'Garden name';

  @override
  String get workspaceNameHint => 'E.g.: Home greenhouse';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordMinChars => 'At least 8 characters';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get unexpectedConnectError => 'Unexpected error while connecting.';

  @override
  String get unexpectedLoginError => 'Unexpected error while signing in.';

  @override
  String get unexpectedRegisterError =>
      'Unexpected error while creating the account.';

  @override
  String get unexpectedMigrateError =>
      'Unexpected error while migrating the data.';

  @override
  String get promoteToAdminTitle => 'Promote to admin?';

  @override
  String get demoteToMemberTitle => 'Demote to member?';

  @override
  String promoteToAdminBody(String email) {
    return '$email will get full server administration access.';
  }

  @override
  String demoteToMemberBody(String email) {
    return '$email will lose server administration access.';
  }

  @override
  String get promote => 'Promote';

  @override
  String get demote => 'Demote';

  @override
  String get promoteToAdmin => 'Promote to admin';

  @override
  String get demoteToMember => 'Demote to member';

  @override
  String get disableAccountTitle => 'Disable account?';

  @override
  String get enableAccountTitle => 'Re-enable account?';

  @override
  String disableAccountBody(String email) {
    return '$email will no longer be able to sign in. The data is kept.';
  }

  @override
  String enableAccountBody(String email) {
    return '$email will be able to sign in again.';
  }

  @override
  String get disable => 'Disable';

  @override
  String get enable => 'Re-enable';

  @override
  String get disableAccount => 'Disable account';

  @override
  String get enableAccount => 'Re-enable account';

  @override
  String get addUser => 'Add user';

  @override
  String errorLoadingUsers(String error) {
    return 'Error loading users: $error';
  }

  @override
  String errorLoadingStatus(String error) {
    return 'Error loading status: $error';
  }

  @override
  String errorLoadingPermissions(String error) {
    return 'Error loading permissions: $error';
  }

  @override
  String get serverCardTitle => 'Server';

  @override
  String serverUptime(String uptime) {
    return 'Uptime: $uptime';
  }

  @override
  String serverVersion(String version) {
    return 'Version: $version';
  }

  @override
  String serverUsers(String count) {
    return 'Users: $count';
  }

  @override
  String get memberPermissions => 'Member permissions';

  @override
  String get memberExportSubtitle => 'Members can export their own data';

  @override
  String get memberImportSubtitle => 'Members can import data from a backup';

  @override
  String get youChip => 'You';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Member';

  @override
  String get accountDisabled => 'Disabled';

  @override
  String get exportData => 'Export data';

  @override
  String get importData => 'Import data';

  @override
  String get exportDataSubtitle =>
      'Creates a .zip file with the data and photos';

  @override
  String get importDataSubtitle =>
      'Merges an exported backup with the current data';

  @override
  String get checkingPermission => 'Checking permission...';

  @override
  String get permissionCheckFailed =>
      'Could not verify the permission with the server.';

  @override
  String get connectToTransfer => 'Connect to the server to export or import.';

  @override
  String get disabledByAdmin => 'Disabled by the server administrator.';

  @override
  String dataExportedTo(String path) {
    return 'Data exported to $path';
  }

  @override
  String exportError(String error) {
    return 'Error exporting: $error';
  }

  @override
  String get importDataTitle => 'Import data?';

  @override
  String importDataBody(String fileName) {
    return 'The data from \"$fileName\" will be merged into this garden\'s data. Items edited more recently in the app are kept.';
  }

  @override
  String get importAction => 'Import';

  @override
  String importDone(int applied) {
    String _temp0 = intl.Intl.pluralLogic(
      applied,
      locale: localeName,
      other: 'Import complete: $applied items applied.',
      one: 'Import complete: $applied item applied.',
    );
    return '$_temp0';
  }

  @override
  String importDoneWithSkipped(int applied, int skipped) {
    return 'Import complete: $applied item(s) applied, $skipped skipped for being older.';
  }

  @override
  String get backupCorrupt => 'Invalid backup file.';

  @override
  String get backupUnrecognized =>
      'Unrecognized file: expected a backup .zip or .json.';

  @override
  String get backupNotPolypodium => 'This file is not a Polypodium backup.';

  @override
  String get backupNewerVersion =>
      'Backup created by a newer version of the app. Update Polypodium to import it.';

  @override
  String entryPhotoLabel(String date) {
    return 'Photo from $date';
  }

  @override
  String plantPhotoLabel(String name) {
    return 'Photo of $name';
  }

  @override
  String get removeAction => 'Remove';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String selectPlant(String name) {
    return 'Select $name';
  }

  @override
  String get addSoil => 'Add soil';

  @override
  String get deletePlant => 'Delete plant';

  @override
  String get changeImage => 'Change image';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String chartGrowthSemantics(int count, String first, String last) {
    return 'Growth chart: $count height records, from $first cm to $last cm';
  }

  @override
  String chartHealthSemantics(int count, int score) {
    return 'Health chart: $count scores, most recent $score/5';
  }

  @override
  String chartWateringSemantics(int count, String summary) {
    return 'Watering chart: $count intervals between waterings. $summary';
  }

  @override
  String get repottingHint => 'The new pot and, if it changed, the soil.';

  @override
  String get potDiameterLabel => 'Pot diameter';

  @override
  String get potMaterialLabel => 'Pot material';

  @override
  String get potMaterialPlastic => 'Plastic';

  @override
  String get potMaterialClay => 'Clay';

  @override
  String get potMaterialCeramic => 'Ceramic';

  @override
  String get potMaterialFabric => 'Fabric';

  @override
  String get potMaterialOther => 'Other';

  @override
  String get newSoilLabel => 'New soil';

  @override
  String get newSoilHint => 'Also changes the plant\'s soil.';

  @override
  String get keepCurrentSoil => 'Keep the current soil';

  @override
  String potDiameterSummary(String diameter) {
    return '$diameter cm pot';
  }

  @override
  String get parentPlantLabel => 'Cutting of';

  @override
  String get parentPlantHelper => 'The plant this one was propagated from.';

  @override
  String get cuttingsLabel => 'Cuttings';

  @override
  String get createCutting => 'Create cutting';

  @override
  String cuttingNicknameSuggestion(String name) {
    return '$name (cutting)';
  }

  @override
  String get parentPlantRemoved => 'Removed plant';

  @override
  String carenciaUntil(String date) {
    return 'Pre-harvest interval until $date';
  }

  @override
  String carenciaBadge(String date) {
    return 'Interval until $date';
  }

  @override
  String carenciaDoNotHarvest(String date) {
    return 'Do not harvest until $date';
  }

  @override
  String carenciaDoNotHarvestProducts(String products) {
    return 'Do not harvest — $products';
  }

  @override
  String get entryTypeHarvest => 'Harvest';

  @override
  String get noteHintHarvest => 'Ripeness, quality, where it went...';

  @override
  String get harvestHint => 'How much was harvested.';

  @override
  String get harvestQuantityLabel => 'Quantity';

  @override
  String get harvestUnitLabel => 'Unit';

  @override
  String get harvestUnitG => 'g';

  @override
  String get harvestUnitKg => 'kg';

  @override
  String get harvestUnitUnits => 'units';

  @override
  String get harvestUnitBunches => 'bunches';

  @override
  String harvestAmountG(String quantity) {
    return '$quantity g';
  }

  @override
  String harvestAmountKg(String quantity) {
    return '$quantity kg';
  }

  @override
  String harvestAmountUnits(num count, String quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$quantity units',
      one: '$quantity unit',
    );
    return '$_temp0';
  }

  @override
  String harvestAmountBunches(num count, String quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$quantity bunches',
      one: '$quantity bunch',
    );
    return '$_temp0';
  }

  @override
  String get harvestDuringCarencia =>
      'Harvested during the pre-harvest interval';

  @override
  String get harvestCarenciaDialogTitle =>
      'Harvest during the pre-harvest interval?';

  @override
  String harvestCarenciaDialogBody(String date) {
    return 'This plant is in the pre-harvest interval until $date. Harvesting now may leave pesticide residue.';
  }

  @override
  String harvestCarenciaDialogBulkBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count plants are in the pre-harvest interval. Harvesting them now may leave pesticide residue:',
      one:
          '1 plant is in the pre-harvest interval. Harvesting it now may leave pesticide residue:',
    );
    return '$_temp0';
  }

  @override
  String harvestCarenciaPlantLine(String plant, String date) {
    return '$plant: until $date';
  }

  @override
  String carenciaProductsLine(String products) {
    return 'Products: $products';
  }

  @override
  String get harvestCarenciaQuestion =>
      'Record the harvest anyway? It will be marked as made during the interval.';

  @override
  String get harvestCarenciaConfirm => 'Record anyway';

  @override
  String get harvestTotalsTitle => 'Harvests';

  @override
  String harvestTotalsSummary(String amounts) {
    return 'Harvested in total: $amounts';
  }

  @override
  String get setAsCover => 'Set as cover';

  @override
  String get useLatestAsCover => 'Use the latest photo as cover';

  @override
  String get coverBadge => 'Cover';

  @override
  String coverPhotoLabel(String date) {
    return 'Cover photo from $date';
  }

  @override
  String get photoOptionsHint => 'show photo options';

  @override
  String get coverPhotoUpdated => 'Cover updated';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get photosTitle => 'Photos';

  @override
  String photosCounter(int count, int max) {
    return '$count of $max';
  }

  @override
  String photoNumberLabel(int index, int total) {
    return 'Photo $index of $total';
  }

  @override
  String removePhotoNumber(int index) {
    return 'Remove photo $index';
  }

  @override
  String entryPhotoNumberLabel(int index, int total, String date) {
    return 'Photo $index of $total from $date';
  }

  @override
  String photoPosition(int index, int total) {
    return '$index of $total';
  }

  @override
  String get compareWithFirst => 'Compare with the first photo';

  @override
  String get compareWithOther => 'Compare with another photo';

  @override
  String get pickPhotoToCompare => 'Pick another photo to compare';

  @override
  String get comparisonTitle => 'Before and after';

  @override
  String comparisonBefore(String date) {
    return 'Before · $date';
  }

  @override
  String comparisonAfter(String date) {
    return 'After · $date';
  }

  @override
  String get comparisonSideBySide => 'Side by side';

  @override
  String get comparisonSlider => 'Slider';

  @override
  String get comparisonDivider => 'Divider between the photos';

  @override
  String get labelsGenerate => 'Generate labels';

  @override
  String labelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '1 label',
    );
    return '$_temp0';
  }

  @override
  String labelsPages(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Fits on $pages A4 pages',
      one: 'Fits on 1 A4 page',
    );
    return '$_temp0';
  }

  @override
  String get labelsSheetLayout => 'Sheet layout';

  @override
  String get labelsPresetA4x24 => '24 per sheet · 70 × 37 mm';

  @override
  String get labelsPresetA4x10 => '10 per sheet · 99 × 57 mm';

  @override
  String get labelsShowLocation => 'Show location';

  @override
  String get labelsShowAcquisitionDate => 'Show acquisition date';

  @override
  String labelsAcquiredOn(String date) {
    return 'Since $date';
  }

  @override
  String get labelsPrint => 'Print';

  @override
  String get labelsSharePdf => 'Share PDF';

  @override
  String get labelsSavePdf => 'Save PDF';

  @override
  String labelsSavedTo(String path) {
    return 'Labels saved to $path';
  }

  @override
  String labelsError(String error) {
    return 'Couldn\'t create the labels: $error';
  }

  @override
  String get labelsPreview => 'Label preview';

  @override
  String get labelScan => 'Scan label';

  @override
  String get labelScanHint => 'Point the camera at a plant or pot label';

  @override
  String get labelScanCameraError => 'Couldn\'t open the camera';

  @override
  String get labelScanInvalid => 'This code isn\'t a Polypodium label';

  @override
  String get labelPlantNotFound => 'Plant not found in this space';

  @override
  String plantShortCode(String code) {
    return 'Code $code';
  }

  @override
  String get plantShortCodeHint =>
      'Printed on the label. Type it in the plant search to find this plant without the QR code';

  @override
  String get gardenMembers => 'Garden members';

  @override
  String get gardenPersonal => 'Personal garden';

  @override
  String gardenOf(String email) {
    return '$email\'s garden';
  }

  @override
  String get gardenRoleOwner => 'Owner';

  @override
  String get gardenRoleMember => 'Member';

  @override
  String gardenYou(String email) {
    return '$email (you)';
  }

  @override
  String get gardenYouAreOwner => 'You own this garden';

  @override
  String get gardenYouAreMember => 'You are a member of this garden';

  @override
  String get gardenAddMember => 'Add member';

  @override
  String get gardenAddMemberHint =>
      'The member needs an account on this server, created by its administrator.';

  @override
  String gardenMemberAdded(String email) {
    return '$email added.';
  }

  @override
  String gardenRemoveMemberTooltip(String email) {
    return 'Remove $email';
  }

  @override
  String get gardenRemoveMemberTitle => 'Remove member?';

  @override
  String gardenRemoveMemberBody(String email) {
    return '$email will no longer sync this garden. What they recorded stays in it.';
  }

  @override
  String get gardenRemove => 'Remove';

  @override
  String get gardenLeave => 'Leave garden';

  @override
  String get gardenLeaveBody =>
      'You stop taking part in this garden, and this device stops syncing with it. The data already downloaded stays here.';

  @override
  String get gardenLeft => 'You left the garden.';

  @override
  String get newSharedGarden => 'New shared garden';

  @override
  String get newSharedGardenBody =>
      'Creates an empty garden on this server and opens it here. Then invite people under \"Garden members\" to share it.';

  @override
  String get gardenNameLabel => 'Garden name';

  @override
  String get openGarden => 'Open another garden';

  @override
  String get pickGardenTitle => 'Which garden?';

  @override
  String get pickGardenBody =>
      'This account takes part in shared gardens on this server. Pick the one to open; you can open the others later.';

  @override
  String get errorGardenAccessDenied =>
      'You are no longer a member of this garden.';

  @override
  String get errorGardensUnsupported =>
      'This server doesn\'t support shared gardens yet. Update it to use them.';

  @override
  String get errorGardenAccountNotFound =>
      'No account with this e-mail on this server.';

  @override
  String get errorGardenAlreadyMember => 'This account is already a member.';

  @override
  String get gardenRetry => 'Try again';

  @override
  String get mcpAccess => 'AI access (MCP)';

  @override
  String get mcpIntro =>
      'Connect AI assistants such as Claude or Cursor to this garden over MCP. Each token reaches only this garden, with your account\'s access.';

  @override
  String get mcpEndpoint => 'MCP server address';

  @override
  String get mcpCopy => 'Copy';

  @override
  String get mcpCopied => 'Copied.';

  @override
  String get mcpNoTokens => 'No tokens yet.';

  @override
  String get mcpNewToken => 'New token';

  @override
  String get mcpTokenNameLabel => 'Name (e.g. Claude on my laptop)';

  @override
  String get mcpAllowWrite => 'Allow changes';

  @override
  String get mcpAllowWriteHint =>
      'The assistant can record waterings and create or edit plants. Otherwise it only reads.';

  @override
  String get mcpCreate => 'Create';

  @override
  String get mcpReadWrite => 'Read and write';

  @override
  String get mcpReadOnly => 'Read only';

  @override
  String get mcpNeverUsed => 'Never used';

  @override
  String mcpLastUsed(String date) {
    return 'Last used on $date';
  }

  @override
  String get mcpTokenCreatedTitle => 'Token created';

  @override
  String get mcpTokenCreatedBody =>
      'Copy it now: it won\'t be shown again. Anyone holding this token can reach the garden.';

  @override
  String get mcpClaudeCodeCommand => 'Command for Claude Code';

  @override
  String get mcpDone => 'Done';

  @override
  String get mcpRevoke => 'Revoke';

  @override
  String mcpRevokeTooltip(String name) {
    return 'Revoke $name';
  }

  @override
  String get mcpRevokeTitle => 'Revoke token?';

  @override
  String mcpRevokeBody(String name) {
    return 'Assistants using \"$name\" lose access right away.';
  }

  @override
  String get mcpAllowOnServer => 'Allow AI assistants (MCP)';

  @override
  String get mcpAllowOnServerSubtitle =>
      'Members can create tokens that let assistants such as Claude read and, if allowed, change their gardens. Turning it off blocks every token at once.';

  @override
  String get mcpDisabledOnServer => 'MCP access is turned off on this server.';

  @override
  String get mcpDisabledOnServerHint =>
      'A server administrator can turn it on under Server administration. Existing tokens work again once it is on.';

  @override
  String get errorMcpUnsupported =>
      'This server doesn\'t offer MCP access yet. Update it to use it.';

  @override
  String get navHome => 'Home';

  @override
  String get dashboardGoodMorning => 'Good morning';

  @override
  String get dashboardGoodAfternoon => 'Good afternoon';

  @override
  String get dashboardGoodEvening => 'Good evening';

  @override
  String dashboardSummaryDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count care tasks due today',
      one: '1 care task due today',
    );
    return '$_temp0';
  }

  @override
  String get dashboardSummaryClear => 'Everything is up to date 🌿';

  @override
  String get dashboardTodayTitle => 'Today\'s care';

  @override
  String get dashboardSeeAgenda => 'See agenda';

  @override
  String dashboardMoreTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more tasks',
      one: '+1 more task',
    );
    return '$_temp0';
  }

  @override
  String get dashboardNothingDue => 'Nothing due today.';

  @override
  String dashboardUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks in the coming days',
      one: '1 task in the coming days',
    );
    return '$_temp0';
  }

  @override
  String get dashboardHealthTitle => 'Garden health';

  @override
  String get dashboardHealthy => 'healthy';

  @override
  String dashboardHealthyLabel(int percent) {
    return '$percent% of the plants are healthy';
  }

  @override
  String get dashboardAllHealthy => 'Every plant is doing well.';

  @override
  String get dashboardNeedWater => 'Need water';

  @override
  String get dashboardWithPests => 'With pests';

  @override
  String get dashboardWithChlorosis => 'With chlorosis';

  @override
  String get dashboardPesticideDue => 'Pesticide due';

  @override
  String get navActivity => 'Activity';

  @override
  String activityStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get dashboardYourGarden => 'Your garden';

  @override
  String get dashboardSeeAll => 'See all';

  @override
  String get activityYesterday => 'Yesterday';

  @override
  String get dashboardEmptyTitle => 'Welcome to your garden';

  @override
  String get dashboardEmptyBody =>
      'Add your first plant to follow its care, health and activity here.';

  @override
  String get activityRangeMonth => '30 days';

  @override
  String get activityRangeQuarter => '3 months';

  @override
  String get activityRangeYear => '1 year';

  @override
  String get activityRangeEmpty => 'Nothing logged in this period.';

  @override
  String activityHeatmapTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries in the last year',
      one: '1 entry in the last year',
      zero: 'No entries in the last year',
    );
    return '$_temp0';
  }

  @override
  String activityHeatmapLabel(int count, int days, int range) {
    return '$count entries on $days of the last $range days';
  }

  @override
  String activityDayTooltip(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0 · $date';
  }

  @override
  String get activityLess => 'Less';

  @override
  String get activityMore => 'More';

  @override
  String get weatherForecastTitle => 'Weather forecast';

  @override
  String get weatherFetchForLocations => 'Fetch forecasts for locations';

  @override
  String get weatherFetchSubtitle =>
      'Locations with coordinates get a daily forecast. Nearby locations share a single lookup.';

  @override
  String weatherRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regions',
      one: '1 region',
      zero: 'No regions yet',
    );
    return '$_temp0';
  }

  @override
  String get weatherNeverFetched => 'Not fetched yet';

  @override
  String weatherLastFetched(String date) {
    return 'Last update: $date';
  }

  @override
  String weatherFailingRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regions failed their last fetch',
      one: '1 region failed its last fetch',
    );
    return '$_temp0';
  }

  @override
  String get weatherRefreshNow => 'Update now';

  @override
  String get weatherSetupTitle => 'Weather forecast';

  @override
  String get weatherSetupBody =>
      'This server can fetch the weather forecast every day for locations that have coordinates. Turn it on? You can change this later in the server administration.';

  @override
  String get weatherSetupPrivacy =>
      'The approximate coordinates of your locations are sent to the Open-Meteo service.';

  @override
  String get weatherSetupEnable => 'Turn on';

  @override
  String get localWeatherTitle => 'Weather forecast';

  @override
  String get weatherToday => 'Today';

  @override
  String get weatherClear => 'Clear sky';

  @override
  String get weatherPartlyCloudy => 'Partly cloudy';

  @override
  String get weatherCloudy => 'Overcast';

  @override
  String get weatherFog => 'Fog';

  @override
  String get weatherDrizzle => 'Drizzle';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherSnow => 'Snow';

  @override
  String get weatherShowers => 'Rain showers';

  @override
  String get weatherThunderstorm => 'Thunderstorm';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonAutumn => 'Autumn';

  @override
  String get seasonWinter => 'Winter';

  @override
  String seasonNextIn(String season, String next, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
      zero: 'less than a day',
    );
    return '$season · $next in $_temp0';
  }

  @override
  String get navPots => 'Pots';

  @override
  String get potKindPot => 'Pot';

  @override
  String get potKindPlanter => 'Planter';

  @override
  String get potKindBed => 'Bed';

  @override
  String get potKindOther => 'Other';

  @override
  String get potKindLabel => 'Kind';

  @override
  String get addPot => 'Add pot';

  @override
  String get editPot => 'Edit pot';

  @override
  String get newPotTitle => 'New pot';

  @override
  String get potNameHint => 'e.g. Big blue pot';

  @override
  String get potNameRequired => 'Enter a name';

  @override
  String get potDiameterField => 'Diameter';

  @override
  String get potNotesLabel => 'Notes';

  @override
  String get potLocationCascadeHint =>
      'Changing the location also moves the plants in this pot.';

  @override
  String get searchPotsHint => 'Search pots...';

  @override
  String get sortMostPlants => 'Most plants';

  @override
  String get noPotsFound => 'No pots found';

  @override
  String get noPotsRegistered => 'No pots registered';

  @override
  String potPlantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants',
      one: '1 plant',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get deletePotTitle => 'Delete pot?';

  @override
  String deletePotBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The $count plants in this pot will not be deleted; they will be left without a pot.',
      one:
          'The plant in this pot will not be deleted; it will be left without a pot.',
      zero: 'The pot is empty.',
    );
    return '$_temp0';
  }

  @override
  String get potPlantsTitle => 'Plants in this pot';

  @override
  String get potEmptyHint => 'No plants in this pot yet';

  @override
  String get addPlantsToPot => 'Add plants';

  @override
  String addPlantsToPotTitle(String pot) {
    return 'Add plants to $pot';
  }

  @override
  String moveHereCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move here ($count)',
      zero: 'Move here',
    );
    return '$_temp0';
  }

  @override
  String get movePlantToOtherPot => 'Move to another pot';

  @override
  String get removePlantFromPot => 'Take out of the pot';

  @override
  String get moveAllPlantsTo => 'Move all to…';

  @override
  String get movePotToLocation => 'Move pot to…';

  @override
  String get chooseLocationTitle => 'Choose a location';

  @override
  String get potLabel => 'Pot';

  @override
  String get noPot => 'No pot';

  @override
  String get newPotEllipsis => 'New pot…';

  @override
  String get changePot => 'Change pot';

  @override
  String get choosePotTitle => 'Choose a pot';

  @override
  String sharesPotWith(String names) {
    return 'Shares the pot with: $names';
  }

  @override
  String repottingMovedToPot(String pot) {
    return 'Moved to pot $pot';
  }

  @override
  String get repottingRemovedFromPot => 'Taken out of its pot';

  @override
  String get repottingPotHint =>
      'Picking a pot moves the plant into it when saved. A new pot takes the diameter and material above.';

  @override
  String get historyFieldPot => 'Pot';

  @override
  String plantsMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants moved',
      one: '1 plant moved',
      zero: 'No plant moved',
    );
    return '$_temp0';
  }

  @override
  String get potEntryAction => 'New entry for the pot';

  @override
  String potEntryTitle(String pot, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Entry in $pot — $count plants',
      one: 'Entry in $pot — 1 plant',
    );
    return '$_temp0';
  }

  @override
  String get potEntryEmptyHint =>
      'Add plants to the pot to record entries for it';

  @override
  String get waterPot => 'Water the pot';

  @override
  String potPlantPickerOtherPot(String pot) {
    return 'In another pot: $pot';
  }

  @override
  String get keepCurrentPot => 'Keep the current pot';

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String get updateAvailableNoVersion => 'A new version is available';

  @override
  String get updateInstall => 'Update';

  @override
  String get updateDismiss => 'Skip this version';

  @override
  String get updateCheck => 'Check for updates';

  @override
  String updateCurrentVersion(String version) {
    return 'Current version: $version';
  }

  @override
  String get updateUpToDate => 'You have the latest version';

  @override
  String get updateCheckFailed => 'Couldn\'t check for updates';

  @override
  String get updateFound => 'A new version is available';

  @override
  String serverUpdateAvailable(String version) {
    return 'Version $version of the server is available';
  }

  @override
  String serverOutdatedBanner(String current, String latest) {
    return 'Server outdated: $current → $latest';
  }

  @override
  String get serverOutdatedDismiss => 'Hide this notice';

  @override
  String wateringPostponedRain(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Watering postponed $_temp0 for rain';
  }

  @override
  String wateringPostponedCool(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Watering postponed $_temp0 for cool weather';
  }

  @override
  String wateringAdvancedHeat(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return 'Watering brought forward $_temp0 for heat';
  }

  @override
  String wateringRainDetail(String mm) {
    return '$mm mm of rain since the last watering or forecast';
  }

  @override
  String get wateringCoolDetail =>
      'Cooler days than usual: the plant uses less water';

  @override
  String get wateringHeatDetail =>
      'Hotter, drier days than usual: the plant uses more water';

  @override
  String nextWateringOn(String date) {
    return 'Next watering: $date';
  }

  @override
  String get locationExposedToRain => 'Exposed to rain';

  @override
  String get locationExposedToRainHint =>
      'Plants here get rain (outdoors, uncovered). With the weather forecast on, rain can postpone their watering and the dashboard warns about strong cold and heat.';

  @override
  String get wateringRulesTitle => 'Weather-adjusted watering';

  @override
  String get wateringRulesEnable => 'Adjust watering to the weather';

  @override
  String get wateringRulesEnableSubtitle =>
      'Postpones watering when it rains on plants in locations exposed to rain, and brings it forward on hot days.';

  @override
  String get wateringRuleMinRain => 'Minimum rain';

  @override
  String get wateringRuleMinRainHint => 'Daily rain below this is ignored';

  @override
  String get wateringRuleRainEfficiency => 'Rain that counts';

  @override
  String get wateringRuleRainEfficiencyHint =>
      'Share of the rain that reaches the roots. 0% means rain never postpones';

  @override
  String get wateringRuleMaxPostpone => 'Postpone at most';

  @override
  String get wateringRuleMaxPostponeHint =>
      'Never more than the plant\'s own interval either. 0 turns postponing off';

  @override
  String get wateringRuleMaxAdvance => 'Bring forward at most';

  @override
  String get wateringRuleMaxAdvanceHint =>
      'Never more than half the plant\'s interval either. 0 turns bringing forward off';

  @override
  String get wateringRuleMinDemand => 'Least water used on a mild day';

  @override
  String get wateringRuleMinDemandHint =>
      'Compared with a typical day. 100% means mild days never postpone';

  @override
  String get wateringRuleMaxDemand => 'Most water used on a hot day';

  @override
  String get wateringRuleMaxDemandHint =>
      'Compared with a typical day. 100% means heat never brings watering forward';

  @override
  String get wateringRulesReset => 'Restore defaults';

  @override
  String wateringRuleDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
      zero: 'off',
    );
    return '$_temp0';
  }

  @override
  String wateringRuleMm(String mm) {
    return '$mm mm';
  }

  @override
  String wateringRuleDefault(String value) {
    return 'Default: $value';
  }

  @override
  String linkOpenFailed(String url) {
    return 'Couldn\'t open $url';
  }

  @override
  String get viewDocumentation => 'View documentation';

  @override
  String get workspacesHelp => 'Help';

  @override
  String get workspacesIntro =>
      'A garden is a separate set of plants and records. It can live on this device only or on a Polypodium server, your own or one someone invited you to, so you can use several devices, keep a backup and share it with other people.';

  @override
  String get serverStepBody =>
      'Enter the address of the Polypodium server you want to sync with. It can be a server you run yourself or one whose administrator gave you an account.';

  @override
  String get serverUrlHelper =>
      'For example, my-server.com or http://192.168.0.10:8080';

  @override
  String get noServerYet => 'No server yet? See how to set one up';

  @override
  String get loginStepBody =>
      'Sign in with your account on this server. If you don\'t have one, ask the server\'s administrator: they create accounts in the app.';

  @override
  String disconnectWorkspaceTitle(String name) {
    return 'Disconnect \"$name\"?';
  }

  @override
  String get renameWorkspaceHelper => 'The name only changes on this device.';

  @override
  String get otherPlatformAndroidTitle => 'Polypodium on your phone';

  @override
  String get otherPlatformAndroidBody =>
      'Take your garden with you: on Android you record care right next to the plant, scan labels with the camera and see today\'s watering in a home screen widget. Scan the code with your phone or open Google Play.';

  @override
  String get otherPlatformAndroidAction => 'Open Google Play';

  @override
  String get otherPlatformDesktopTitle => 'Polypodium on your computer';

  @override
  String get otherPlatformDesktopBody =>
      'There are also versions for Windows and Linux: a big screen to organize the garden, print labels and go through the history.';

  @override
  String get otherPlatformDesktopAction => 'See downloads';

  @override
  String get otherPlatformSyncNote =>
      'To see the same plants on both, connect both to the same server.';

  @override
  String get dontShowAgain => 'Don\'t show again';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsRemindersOn(String time) {
    return 'On, at $time';
  }

  @override
  String get settingsRemindersOff => 'Off';

  @override
  String settingsAppearanceSummary(String theme) {
    return 'Theme: $theme';
  }

  @override
  String get settingsDataSummary => 'Export and import backups';

  @override
  String settingsAboutSummary(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAboutSummaryNoVersion => 'Version, updates and links';

  @override
  String get appWebsite => 'Polypodium website';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get settingsWeatherOn => 'On, via Open-Meteo';

  @override
  String get settingsWeatherOff => 'Off';

  @override
  String get settingsWeatherServer => 'From the garden\'s server';

  @override
  String get weatherAnalysisTitle => 'Analyze the weather forecast';

  @override
  String get weatherAnalysisSubtitle =>
      'Postpones watering when it rains on locations exposed to rain, brings it forward on hot days and shows the forecast for each location.';

  @override
  String get weatherThirdPartyTitle => 'Sends data to a third-party service';

  @override
  String get weatherThirdPartyBody =>
      'When on, the analysis queries Open-Meteo (open-meteo.com), a third-party service, about once a day. It receives this device\'s IP address and the approximate coordinates (rounded to about 1 km) of the locations that have coordinates. Names, plants, photos and entries are never sent.';

  @override
  String get weatherThirdPartyOff => 'While off, nothing is sent.';

  @override
  String get weatherEnableDialogTitle => 'Turn on the weather analysis?';

  @override
  String get weatherEnableDialogFooter =>
      'You can turn it off at any time; turning it off deletes the forecasts stored on the device.';

  @override
  String get weatherEnableConfirm => 'Turn on and send';

  @override
  String weatherStatusUpdated(String date) {
    return 'Forecast updated on $date';
  }

  @override
  String get weatherStatusPending => 'Fetching the first forecast…';

  @override
  String get weatherStatusFailed =>
      'The last fetch failed. The app tries again in 1 hour.';

  @override
  String get weatherStatusNoCoordinates =>
      'No location has coordinates yet. Add them on each location\'s screen so it gets a forecast.';

  @override
  String get weatherRulesSection => 'Analysis parameters';

  @override
  String get weatherRulesSectionHint =>
      'They apply to the garden that lives on this device only. Changing them recomputes the watering dates right away, without a new fetch.';

  @override
  String get weatherRemoteTitle => 'Computed by the server';

  @override
  String get weatherRemoteBody =>
      'In this garden the forecast and the watering adjustment come from the server, and this device sends nothing to Open-Meteo. The server\'s administrator turns the analysis on and tunes it in Server administration.';

  @override
  String get weatherRemoteOn => 'The server has the weather forecast on.';

  @override
  String get weatherRemoteOff =>
      'The server has the weather forecast off, or couldn\'t be reached.';

  @override
  String get remindersBlockedTitle => 'Notifications are blocked';

  @override
  String get remindersBlockedBody =>
      'The system doesn\'t let Polypodium show notifications. Allow them to get your reminders.';

  @override
  String get remindersAllow => 'Allow';

  @override
  String get settingsRemindersBlocked => 'Blocked by the system';

  @override
  String get remindersInexactTitle => 'Reminders can be a few minutes late';

  @override
  String get remindersInexactBody =>
      'To get them right on time, allow exact alarms in the system settings.';

  @override
  String get remindersWhileOpenSubtitle =>
      'On this computer they only work while Polypodium is open: at the chosen time, or when you open the app after it, a notice lists the day\'s care.';

  @override
  String get dueCareTitle => 'Today\'s care';

  @override
  String dueCareNames(String names) {
    return 'Needing care: $names.';
  }

  @override
  String dueCareCount(int count) {
    return '$count plants need care today.';
  }

  @override
  String get dueCareOpen => 'Open agenda';

  @override
  String get dueCareDismiss => 'Dismiss for today';

  @override
  String sessionExpiredBanner(String workspace) {
    return 'Your session in \"$workspace\" has expired. Nothing syncs until you sign in again.';
  }

  @override
  String get sessionSignInAgain => 'Sign in again';

  @override
  String gardenAccessBanner(String workspace) {
    return 'This account no longer has access to the garden \"$workspace\". The data on this device is still here, but it no longer syncs.';
  }

  @override
  String get gardenAccessOpenWorkspaces => 'See gardens';

  @override
  String get startupFailedTitle => 'Polypodium couldn\'t start';

  @override
  String get startupFailedBody =>
      'The app\'s settings couldn\'t be read. Your plants and photos were not deleted.';

  @override
  String get startupRetry => 'Try again';

  @override
  String get exportDiagnostics => 'Export diagnostics';

  @override
  String get exportDiagnosticsSubtitle =>
      'A file with versions and the app\'s recent failures, to ask for help. No passwords, tokens or notes.';

  @override
  String diagnosticsSavedTo(String path) {
    return 'Diagnostics saved to $path';
  }

  @override
  String get diagnosticsFailed => 'Couldn\'t export the diagnostics.';

  @override
  String get errorNoConnection =>
      'Couldn\'t reach the server. Check your internet connection and the address.';

  @override
  String get errorTimeout => 'The server took too long to answer. Try again.';

  @override
  String get errorInsecureConnection =>
      'The secure connection to the server failed. Its certificate may be expired or invalid.';

  @override
  String get errorUnexpectedResponse =>
      'The response isn\'t from a Polypodium server. Check the address, or the proxy in front of the server.';

  @override
  String get errorConnectionInterrupted =>
      'The connection to the server was interrupted. Try again.';

  @override
  String get errorRegistrationTokenRequired =>
      'This server asks for a registration token to create the first account. It\'s the value of REGISTRATION_TOKEN in its configuration.';

  @override
  String get errorRegistrationTokenWrong => 'Wrong registration token.';

  @override
  String get registrationTokenLabel => 'Registration token';

  @override
  String get serverUrlInvalid => 'Invalid address';

  @override
  String get insecurePasswordTitle => 'Send the password unencrypted?';

  @override
  String insecurePasswordBody(String host) {
    return 'The address $host uses http://, without encryption. Anyone on the same network, or on the way to the server, can read your password. If you can, use https://.';
  }

  @override
  String get insecurePasswordConfirm => 'Send anyway';

  @override
  String get copyLocalToExistingBody =>
      'This device has a garden saved only on it. Do you want to copy it to the garden you signed in to? People sharing that garden will see the data too. What is already there doesn\'t change, and the garden on this device stays as it is.';

  @override
  String get copyLocalAction => 'Copy';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesBody => 'What you filled in hasn\'t been saved yet.';

  @override
  String get discardChangesConfirm => 'Discard';

  @override
  String get discardChangesKeep => 'Keep editing';

  @override
  String saveFailed(String reason) {
    return 'Couldn\'t save. $reason';
  }

  @override
  String speciesUseTyped(String name) {
    return 'Use \"$name\"';
  }

  @override
  String get speciesUseTypedHint => 'Creates a species with this name';

  @override
  String get speciesFromGarden => 'Already registered';

  @override
  String get speciesFromCommonPlants => 'Common plant, with care suggestions';

  @override
  String get speciesFromFlora => 'Flora do Brasil';

  @override
  String speciesSuggestionsFilled(String name) {
    return 'We filled in general suggestions for $name. Check them and adjust to your home.';
  }

  @override
  String get speciesFieldHelper => 'Not listed? Type the name and tap Use.';

  @override
  String get scientificNameHelper => 'Optional';

  @override
  String speciesSuggestionsOnPlant(String name) {
    return 'The species $name will be created with general suggestions for watering, light and humidity. You can adjust everything later.';
  }

  @override
  String get dontKnow => 'I don\'t know';

  @override
  String get frequencyMissingNote =>
      'Without an interval you get no reminders to water this plant. Start from a suggestion and adjust it later:';

  @override
  String frequencyFromSpeciesNote(String days) {
    return 'Left blank, the species\' interval applies: $days.';
  }

  @override
  String get plantTypeSucculent => 'Succulent or cactus';

  @override
  String get plantTypeFoliage => 'Foliage';

  @override
  String get plantTypeFlower => 'Flower';

  @override
  String get plantTypeVegetable => 'Vegetables and herbs';

  @override
  String frequencyQuickPick(String type, String days) {
    return '$type: $days';
  }

  @override
  String get lastWateringLabel => 'Last watering';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get otherDay => 'Another day';

  @override
  String daysAgoCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '$days day ago',
    );
    return '$_temp0';
  }

  @override
  String get plantPhotoOptional => 'Photo (optional)';

  @override
  String get plantPhotoHint => 'It becomes the first photo in the diary.';

  @override
  String get photoPickFailed => 'Couldn\'t get the photos. Try again.';

  @override
  String linkedPlantsTitle(String name) {
    return '\"$name\" is in use';
  }

  @override
  String speciesInUseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count plants are of this species, so it can\'t be deleted. Change their species or delete them first:',
      one:
          'One plant is of this species, so it can\'t be deleted. Change the plant\'s species or delete the plant first:',
    );
    return '$_temp0';
  }

  @override
  String soilInUseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count plants use this soil, so it can\'t be deleted. Change their soil or delete them first:',
      one:
          'One plant uses this soil, so it can\'t be deleted. Change the plant\'s soil or delete the plant first:',
    );
    return '$_temp0';
  }

  @override
  String get deleteUnusedSpeciesBody =>
      'No plant is of this species. Its care sheet will be deleted.';

  @override
  String get deleteUnusedSoilBody =>
      'No plant uses this soil. Species that recommend it lose that recommendation.';

  @override
  String get introDataTitle => 'Your data stays with you';

  @override
  String get introDataBody =>
      'Everything works offline, with no account. Plants, photos and diary stay on this device.';

  @override
  String get introDataBackup => 'Make a backup whenever you want, in Settings.';

  @override
  String get introDataServer =>
      'Want to use more than one device or share the garden? Connect a Polypodium server later, in Manage gardens.';

  @override
  String get introRemindersDenied =>
      'The notification permission wasn\'t granted, so reminders are off. You can allow it in the system settings and turn them on in Settings.';

  @override
  String get introRemindersUnsupported =>
      'On a computer, reminders show up while the app is open. See the Agenda for what needs care each day.';

  @override
  String get introCareTitle => 'Know when to care';

  @override
  String get locationWeatherHintTitle => 'Adjust watering to the weather';

  @override
  String get locationWeatherHintBody =>
      'With the coordinates, the app can delay watering when it rains and bring it forward on hot days. You can change this later in Settings.';

  @override
  String get undo => 'Undo';

  @override
  String get wateringUndone => 'Watering undone';

  @override
  String get undoFailed =>
      'Couldn\'t undo. Delete the entry from the plant\'s diary.';

  @override
  String get irrigationRecordFailed =>
      'Couldn\'t record the watering. Try again.';

  @override
  String get waterMenuTooltip => 'Water plants';

  @override
  String waterDueCount(int count) {
    return 'Water only the ones due ($count)';
  }

  @override
  String get waterDueNone => 'No plant needs water right now';

  @override
  String waterAllCount(int count) {
    return 'Water all ($count)';
  }

  @override
  String get entrySaveFailed =>
      'Couldn\'t save the entry. Your data is still here: try again.';

  @override
  String get productRequired => 'Enter the product for this dose';

  @override
  String get numberInvalid => 'Invalid number';

  @override
  String get photoAccessDenied =>
      'Polypodium can\'t access the camera or photos. Allow it in the device settings.';

  @override
  String get entryDateTitle => 'When';

  @override
  String get entryDateNow => 'Now';

  @override
  String get entryDatePick => 'Pick a date';

  @override
  String get entryDateChange => 'Change date and time';

  @override
  String get entryDateFuture =>
      'That time hasn\'t come yet. Pick one in the past.';

  @override
  String get repottingMovesLocked =>
      'The soil and pot can\'t be changed here: the plant was already moved when the entry was created. To move it again, record a new repotting.';

  @override
  String plantMenuTooltip(String name) {
    return 'Options for $name';
  }

  @override
  String get plantMenuWater => 'Water';

  @override
  String get plantMenuAddEntry => 'New entry';

  @override
  String get plantMenuSelect => 'Select';

  @override
  String get selectAllPlants => 'Select all';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get clearSearchAndFilters => 'Clear search and filters';

  @override
  String get noPlantsMatchFilters => 'No plants match these filters';

  @override
  String get plantFilters => 'Filters';

  @override
  String plantFiltersCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String plantFilterRemove(String name) {
    return 'Remove filter: $name';
  }

  @override
  String get plantFilterGone => 'No longer exists';

  @override
  String get plantFilterCondition => 'Condition';

  @override
  String get plantFilterNeedsWater => 'Needs water';

  @override
  String get plantFilterPest => 'With pests';

  @override
  String get plantFilterChlorosis => 'With chlorosis';

  @override
  String get plantFilterLocation => 'Location';

  @override
  String get plantFilterNoLocation => 'No location';

  @override
  String get plantFilterPot => 'Pot';

  @override
  String get plantFilterNoPot => 'No pot';

  @override
  String get plantFilterClear => 'Clear filters';

  @override
  String get plantFilterDone => 'Done';

  @override
  String plantFilterShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count plants',
      one: 'Show $count plant',
      zero: 'No plants',
    );
    return '$_temp0';
  }

  @override
  String get agendaGroupByLocation => 'Group by location';

  @override
  String get agendaGroupByDay => 'Group by day';

  @override
  String agendaPostponeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Postpone $days days',
      one: 'Postpone 1 day',
    );
    return '$_temp0';
  }

  @override
  String get agendaSkip => 'Skip this time';

  @override
  String get agendaRestore => 'Back to the original date';

  @override
  String agendaPostponed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks postponed',
      one: 'Task postponed',
    );
    return '$_temp0';
  }

  @override
  String agendaSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks skipped this time',
      one: 'Task skipped this time',
    );
    return '$_temp0';
  }

  @override
  String get agendaPostponedTag => 'Postponed';

  @override
  String agendaTaskOptions(String task, String plant) {
    return 'Options: $task, $plant';
  }

  @override
  String get agendaPostponeSelected => 'Postpone selected';

  @override
  String get agendaMarkSelectedDone => 'Mark as done';

  @override
  String agendaDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks recorded',
      one: 'Task recorded',
    );
    return '$_temp0';
  }

  @override
  String get agendaDoneUndone => 'Entries undone';

  @override
  String get agendaPesticideNeedsForm =>
      'Record pesticide applications one by one, so you can tell which product was used.';

  @override
  String get entryTypeBloom => 'Flowering';

  @override
  String get noteHintBloom => 'Colour, how many, scent, for how long...';

  @override
  String get bloomHint => 'How far along are the flowers? (optional)';

  @override
  String get bloomStageBuds => 'Buds';

  @override
  String get bloomStageOpen => 'In bloom';

  @override
  String get bloomStageFading => 'Fading';

  @override
  String bloomSeenIn(String months) {
    return 'Flowered in: $months.';
  }

  @override
  String bloomSpeciesIn(String months) {
    return 'The species usually flowers in: $months.';
  }

  @override
  String get bloomOutOfSeason => 'Here it happened at another time of year.';

  @override
  String get temperatureAlertTitle => 'Cold and heat in the next 48 hours';

  @override
  String temperatureAlertCold(String day, int degrees) {
    return '$day: low of $degrees °C';
  }

  @override
  String temperatureAlertHeat(String day, int degrees) {
    return '$day: high of $degrees °C';
  }

  @override
  String get temperatureAlertScope =>
      'Only covers locations marked as exposed to rain.';

  @override
  String get temperatureAlertSettingTitle =>
      'Warn about cold and heat on the dashboard';

  @override
  String get temperatureAlertSettingSubtitle =>
      'Shows a warning when the forecast for the next 48 hours goes past the limits in outdoor locations: the ones marked as exposed to rain and with coordinates.';

  @override
  String get temperatureAlertColdAt => 'Cold: low of this or below';

  @override
  String get temperatureAlertHeatAt => 'Heat: high of this or above';

  @override
  String temperatureDegrees(int degrees) {
    return '$degrees °C';
  }

  @override
  String get navPlants => 'Plants';

  @override
  String get navMore => 'More';

  @override
  String get navRegisters => 'Library';

  @override
  String get navRegistersSubtitle =>
      'What your plants share: species, places, pots, soils and the products you use.';

  @override
  String get dashboardAdd => 'Record care or add a plant';

  @override
  String get dashboardRecordCare => 'Record care';

  @override
  String get dashboardRecordCareSubtitle =>
      'Watering, fertilizing, pruning and more, for one or more plants';

  @override
  String get dashboardNewPlantSubtitle => 'Add one more plant to the garden';

  @override
  String get dashboardPickPlants => 'Which plants?';

  @override
  String dashboardContinueWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue with $count plants',
      one: 'Continue with 1 plant',
      zero: 'Pick the plants',
    );
    return '$_temp0';
  }

  @override
  String get errorAccountUnsupported =>
      'This server can\'t do that from the app yet. Update the server and try again.';

  @override
  String get errorWrongPassword => 'The current password is wrong.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get passwordTooLong =>
      'Password too long: the limit is 72 characters, and accented letters and emoji count for more.';

  @override
  String get myGarden => 'My garden';

  @override
  String get gardenOpenThis => 'Open this garden';

  @override
  String get gardenOpenNow => 'This is the garden open now';

  @override
  String get gardenDetails => 'See details';

  @override
  String get gardenLastSync => 'Last sync';

  @override
  String get gardenNeverSynced => 'Not synced on this device yet';

  @override
  String get gardenStatus => 'Status';

  @override
  String get gardenStatusConnected => 'Connected to the server';

  @override
  String get gardenStatusDisconnected =>
      'Disconnected: nothing syncs until you sign in again';

  @override
  String get gardenServerAddress => 'Server';

  @override
  String get gardenSpaceUsed => 'Space on this device';

  @override
  String get gardenSectionGarden => 'Garden';

  @override
  String get gardenSectionAccount => 'Account';

  @override
  String get gardenSectionServer => 'Server';

  @override
  String get gardenRenameSubtitle => 'The name changes only on this device';

  @override
  String get gardenMembersSubtitle => 'Who sees and cares for this garden';

  @override
  String get gardenMcpSubtitle => 'Connect AI assistants to this garden';

  @override
  String get gardenOpenOtherSubtitle =>
      'This account\'s gardens on the same server';

  @override
  String get gardenNewSubtitle => 'Creates an empty garden to share';

  @override
  String get gardenAdminSubtitle =>
      'Accounts, permissions, weather and AI access';

  @override
  String get gardenDisconnectSubtitle =>
      'Signs out on this device only; the data stays here';

  @override
  String get gardenRemoveFromDevice => 'Remove from this device';

  @override
  String get gardenRemoveSubtitle =>
      'Deletes plants, entries and photos from here; the server doesn\'t change';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordSubtitle =>
      'Your other devices will have to sign in again';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmNewPasswordLabel => 'Repeat the new password';

  @override
  String get passwordChanged =>
      'Password changed. Sign in with the new one on your other devices.';

  @override
  String get logoutEverywhere => 'Sign out everywhere';

  @override
  String get logoutEverywhereSubtitle => 'Ends every session of your account';

  @override
  String get logoutEverywhereTitle => 'Sign out everywhere?';

  @override
  String logoutEverywhereBody(String email) {
    return 'Every device using the account $email stops syncing, this one included, until you sign in again with the password. Nothing is deleted. AI (MCP) access keeps working and is revoked separately.';
  }

  @override
  String get logoutEverywhereDone => 'Every session has ended.';

  @override
  String get resetPassword => 'Reset password';

  @override
  String resetPasswordTitle(String email) {
    return 'New password for $email';
  }

  @override
  String get resetPasswordBody =>
      'This account\'s sessions end on every device. Give the person the new password; they can change it later.';

  @override
  String resetPasswordDone(String email) {
    return 'Password of $email reset.';
  }

  @override
  String entryAuthorBy(String name) {
    return 'By $name';
  }

  @override
  String entryAuthorEditedBy(String name) {
    return 'edited by $name';
  }

  @override
  String get entryAuthorYou => 'you';

  @override
  String get entryAuthorGone => 'someone who left the garden';

  @override
  String get gardensTitle => 'Gardens';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loadFailedTitle => 'Couldn\'t load this';

  @override
  String get emptyPlantsMessage =>
      'Add your plants to be reminded to water them and keep each one\'s history.';

  @override
  String get emptyPotsMessage =>
      'Group the plants that share a pot to water and repot them together.';

  @override
  String get emptySpeciesMessage =>
      'A species holds the watering frequency and care that apply to all of its plants.';

  @override
  String get emptySoilsMessage =>
      'Save the mixes you use to know which soil each plant is in.';

  @override
  String get emptyLocationsMessage =>
      'Sort your plants by room or garden spot to care for one place at a time.';

  @override
  String get emptyDefensivosMessage =>
      'Save the products you apply, with their waiting period, to be warned before harvesting.';

  @override
  String get emptyActivityTitle => 'No entries yet';

  @override
  String get emptyActivityMessage =>
      'Waterings, prunings and notes show up here, day by day, as you log them.';

  @override
  String get emptyActivityAction => 'See my plants';

  @override
  String get emptyAgendaTitle => 'Your agenda starts with a plant';

  @override
  String get emptyAgendaMessage =>
      'Add a plant and its care shows up here on the right day.';

  @override
  String get agendaNoRemindersTitle => 'No watering reminders yet';

  @override
  String agendaNoSchedule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants have no watering reminder',
      one: '$count plant has no watering reminder',
    );
    return '$_temp0';
  }

  @override
  String get agendaNoScheduleHint =>
      'Set how many days apart to water, on the plant or its species.';

  @override
  String get agendaNoScheduleAction => 'See plants without a reminder';

  @override
  String get plantFilterNoSchedule => 'No watering reminder';

  @override
  String get floraBrasilMenu => 'Species database (Flora do Brasil)';

  @override
  String get moreOptions => 'More options';

  @override
  String get labelPotNotFound => 'Pot not found in this space';

  @override
  String backupLastDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last backup $days days ago',
      one: 'Last backup $days day ago',
      zero: 'Last backup: today',
    );
    return '$_temp0';
  }

  @override
  String get backupNever => 'No backup made on this device';

  @override
  String get backupReminderTitle => 'Back up your plants';

  @override
  String get backupReminderBody =>
      'Your data is only on this device. Keep a backup file somewhere else so nothing is lost if it breaks or goes missing.';

  @override
  String get backupReminderAction => 'Back up';

  @override
  String get backupReminderLater => 'Remind me later';

  @override
  String get diaryExport => 'Export diary';

  @override
  String get diaryExportPdf => 'Diary as PDF';

  @override
  String get diaryExportCsv => 'Spreadsheet (CSV)';

  @override
  String diarySavedTo(String path) {
    return 'Diary saved to $path';
  }

  @override
  String get diaryFilePrefix => 'diary';

  @override
  String get diaryColumnDate => 'Date';

  @override
  String get diaryColumnType => 'Type';

  @override
  String get diaryColumnDetails => 'Details';

  @override
  String get diaryColumnNote => 'Note';

  @override
  String get diaryColumnPhotos => 'Photos';
}
