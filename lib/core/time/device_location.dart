import 'dart:developer' as developer;

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

part 'device_location.g.dart';

/// Looks up the device's current time zone.
typedef LocationResolver = Future<tz.Location> Function();

@Riverpod(keepAlive: true)
LocationResolver locationResolver(Ref ref) => resolveDeviceLocation;

bool _initialized = false;

Future<tz.Location> resolveDeviceLocation() async {
  if (!_initialized) {
    tz_data.initializeTimeZones();
    _initialized = true;
  }
  try {
    final info = await FlutterTimezone.getLocalTimezone();
    return tz.getLocation(info.identifier);
  } on Exception catch (error, stackTrace) {
    // Unusual names such as "GMT+02:00" are not in the time zone database. The
    // current offset is right until the next daylight saving change.
    developer.log(
      'Falling back to the current UTC offset',
      name: 'time_zone',
      error: error,
      stackTrace: stackTrace,
    );
    return fixedOffsetLocation(DateTime.now().timeZoneOffset);
  }
}

tz.Location fixedOffsetLocation(Duration offset) => tz.Location(
  'Device',
  [tz.minTime],
  [0],
  [tz.TimeZone(offset, isDst: false, abbreviation: 'Device')],
);
