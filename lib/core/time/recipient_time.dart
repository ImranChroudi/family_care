import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const String defaultRecipientTimeZone = 'Africa/Casablanca';

bool _initialized = false;

/// Loads the embedded IANA time zone database once.
void ensureRecipientTimeZonesInitialized() {
  if (_initialized) {
    return;
  }
  tz_data.initializeTimeZones();
  _initialized = true;
}

/// Resolves an IANA time zone name, falling back to the default recipient
/// zone and finally UTC so an invalid stored value never crashes a screen.
tz.Location recipientLocation(String? timeZone) {
  ensureRecipientTimeZonesInitialized();
  final name = timeZone?.trim();
  if (name != null && name.isNotEmpty) {
    if (name == 'UTC') {
      return tz.UTC;
    }
    try {
      return tz.getLocation(name);
    } on Object {
      // Fall through to the default recipient zone.
    }
  }
  try {
    return tz.getLocation(defaultRecipientTimeZone);
  } on Object {
    return tz.UTC;
  }
}

/// The instant converted to the recipient's local time zone.
tz.TZDateTime recipientLocalTime(DateTime instant, String? timeZone) {
  return tz.TZDateTime.from(instant.toUtc(), recipientLocation(timeZone));
}

/// `yyyy-MM-dd` in the recipient's time zone, matching doses.localDate.
String recipientLocalDate(DateTime instant, String? timeZone) {
  final local = recipientLocalTime(instant, timeZone);
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Converts a local calendar date to the end of that day in the recipient's
/// time zone, stored as UTC. Used for optional task due dates.
DateTime recipientEndOfDayUtc(DateTime localDate, String? timeZone) {
  final location = recipientLocation(timeZone);
  return tz.TZDateTime(
    location,
    localDate.year,
    localDate.month,
    localDate.day,
    23,
    59,
    59,
  ).toUtc();
}

/// Converts a local calendar date and clock time in the recipient's time zone
/// to a UTC instant. Used for appointment start times.
DateTime recipientLocalDateTimeToUtc({
  required DateTime localDate,
  required int hour,
  required int minute,
  required String? timeZone,
}) {
  final location = recipientLocation(timeZone);
  return tz.TZDateTime(
    location,
    localDate.year,
    localDate.month,
    localDate.day,
    hour,
    minute,
  ).toUtc();
}

/// Formats an instant as a local `HH:mm` in the recipient's time zone.
String recipientLocalTimeLabel(DateTime instant, String? timeZone) {
  final local = recipientLocalTime(instant, timeZone);
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
