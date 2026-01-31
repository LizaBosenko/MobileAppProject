// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Todo Planner';

  @override
  String get homeTitle => 'My Tasks';

  @override
  String get addTodo => 'Add task';

  @override
  String get editTodo => 'Edit task';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get mapTitle => 'Map';

  @override
  String get formTitle => 'Form';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get lightMode => 'Light mode';

  @override
  String get systemMode => 'System';

  @override
  String get apiSync => 'Sync from API';

  @override
  String get loadFailed => 'Failed to load data';

  @override
  String get emptyList => 'No tasks yet';

  @override
  String get titleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get dueDateLabel => 'Due date';

  @override
  String get pickDate => 'Pick date';

  @override
  String get pickFile => 'Pick file';

  @override
  String get selectedFile => 'Selected file';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get completed => 'Completed';

  @override
  String get openMap => 'Open map';

  @override
  String get openForm => 'Open form';

  @override
  String get openSettings => 'Open settings';

  @override
  String get locationUnavailable => 'Location unavailable';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String get apiUrlLabel => 'API URL';

  @override
  String get delete => 'Delete';

  @override
  String get requiredField => 'Required';

  @override
  String get dueDateShort => 'Due';

  @override
  String get overdue => 'Overdue';

  @override
  String get dueToday => 'Due today';

  @override
  String get locationLabel => 'Location';

  @override
  String get locationSet => 'Location set';

  @override
  String get noLocation => 'No location';

  @override
  String get selectOnMap => 'Pick on map';

  @override
  String get useThisLocation => 'Use this location';

  @override
  String get openOnMap => 'Open on map';

  @override
  String get apiStatusLabel => 'Rates (USD)';

  @override
  String get apiStatusEmpty => 'No rates available';

  @override
  String get apiStatusLoading => 'Loading rates...';

  @override
  String get apiStatusError => 'Failed to load rates';

  @override
  String get apiStatusRetry => 'Retry';
}
