import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class TimezoneUtil {
  static final TimezoneUtil _instance = TimezoneUtil._();

  factory TimezoneUtil() => _instance;

  TimezoneUtil._() {
    tz.initializeTimeZones();
  }

  Duration timezoneOffset(
    double latitude,
    double longitude,
    DateTime dateTime,
  ) {
    final timezone = latLngToTimezoneString(latitude, longitude);
    final location = tz.getLocation(timezone);
    final time = tz.TZDateTime.from(dateTime, location);
    return time.timeZoneOffset;
  }
}
