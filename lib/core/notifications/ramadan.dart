import 'dart:math' as math;

/// Ramadan mode: the day's two meals are suhoor before dawn and iftar after
/// sunset, so meal reminders at breakfast, lunch and dinner are wrong for a
/// month — and a water reminder at noon is a reminder to break a fast.
///
/// For the people this app is built around (Pakistan, the Gulf, the
/// diaspora), that is a month a year in which every reminder it sends would
/// otherwise be noise. With the mode on, the planner sends a suhoor reminder
/// an hour before dawn, an iftar one after sunset, and water only between
/// iftar and midnight.
///
/// **No location permission.** Dawn and sunset are computed for the main city
/// of the phone's own time zone ([RamadanPlace.forZone]), which is minutes off
/// across a country — fine for a reminder, and why nothing here claims to be a
/// prayer time. Asking for location to time a notification is a prompt most
/// people would rightly refuse.
class RamadanPlace {
  const RamadanPlace(this.city, this.latitude, this.longitude);

  /// What the settings card names: "Times for Karachi".
  final String city;

  /// Degrees, north and east positive.
  final double latitude;
  final double longitude;

  /// The place for an IANA zone, or null when this table does not know it —
  /// in which case the switch says so rather than guessing a hemisphere.
  static RamadanPlace? forZone(String? zone) =>
      zone == null ? null : _zones[zone];

  /// Dawn (astronomical, the sun 18° below the horizon — the angle the
  /// Karachi and Muslim World League conventions use) and sunset, in minutes
  /// after local midnight on [day], for a place whose clocks run
  /// [utcOffset] ahead of UTC.
  ///
  /// NOAA's low-precision solar equations, good to a minute or two. Where the
  /// sun never gets 18° below the horizon — a British June — dawn falls back
  /// to the "one-seventh of the night" rule many communities use there.
  SunTimes sunOn(DateTime day, Duration utcOffset) {
    final n =
        DateTime.utc(
          day.year,
          day.month,
          day.day,
        ).difference(DateTime.utc(day.year)).inDays +
        1;
    final g = 2 * math.pi / 365 * (n - 1);
    final eqTime =
        229.18 *
        (0.000075 +
            0.001868 * math.cos(g) -
            0.032077 * math.sin(g) -
            0.014615 * math.cos(2 * g) -
            0.040849 * math.sin(2 * g));
    final decl =
        0.006918 -
        0.399912 * math.cos(g) +
        0.070257 * math.sin(g) -
        0.006758 * math.cos(2 * g) +
        0.000907 * math.sin(2 * g) -
        0.002697 * math.cos(3 * g) +
        0.00148 * math.sin(3 * g);
    final lat = latitude * math.pi / 180;

    /// Hour angle, in degrees, at which the sun's zenith is [zenith]°; null
    /// when it never gets there today.
    double? hourAngle(double zenith) {
      final cosH =
          math.cos(zenith * math.pi / 180) / (math.cos(lat) * math.cos(decl)) -
          math.tan(lat) * math.tan(decl);
      if (cosH < -1 || cosH > 1) return null;
      return math.acos(cosH) * 180 / math.pi;
    }

    final noon = 720 - 4 * longitude - eqTime + utcOffset.inMinutes;
    final horizon = hourAngle(90.833) ?? 90;
    final sunrise = noon - 4 * horizon;
    final sunset = noon + 4 * horizon;
    final twilight = hourAngle(108);
    final dawn = twilight != null
        ? noon - 4 * twilight
        : sunrise - (sunrise + 1440 - sunset) / 7;
    return SunTimes(dawn: dawn.round(), sunset: sunset.round());
  }
}

/// Minutes after local midnight.
class SunTimes {
  const SunTimes({required this.dawn, required this.sunset});
  final int dawn;
  final int sunset;
}

/// What Ramadan mode schedules on one day.
abstract final class RamadanSchedule {
  /// The suhoor reminder, this long before dawn: time to wake and eat.
  static const int suhoorLead = 60;

  /// The iftar reminder, this long after sunset: after the fast is broken and
  /// the first plate is eaten, which is when there is something to log.
  static const int iftarLag = 40;

  /// Water, at most this many, every [waterGap] minutes from iftar.
  static const int maxWater = 3;
  static const int waterGap = 60;

  /// Water nudges stop before this, minute of day: past midnight is sleep,
  /// not hydration.
  static const int waterCutoff = 23 * 60 + 30;

  /// (suhoor, iftar) as minutes after midnight on [day].
  static (int, int) mealsOn(RamadanPlace place, DateTime day) {
    final sun = place.sunOn(day, _offsetOn(day));
    return (
      (sun.dawn - suhoorLead).clamp(0, 1439),
      (sun.sunset + iftarLag).clamp(0, 1439),
    );
  }

  /// Water times on [day]: after iftar, none in the fasting hours.
  static List<int> waterOn(RamadanPlace place, DateTime day, int count) {
    final sunset = place.sunOn(day, _offsetOn(day)).sunset;
    return [
      for (var i = 1; i <= math.min(count, maxWater); i++)
        if (sunset + i * waterGap <= waterCutoff) sunset + i * waterGap,
    ];
  }

  /// The device's offset on [day], so a daylight-saving change mid-month is
  /// followed. The place came from this device's zone, so its clock is ours.
  static Duration _offsetOn(DateTime day) =>
      DateTime(day.year, day.month, day.day, 12).timeZoneOffset;
}

/// The main city of each time zone the audience lives in. A zone not listed
/// leaves the mode unavailable rather than wrong.
const _zones = <String, RamadanPlace>{
  // South Asia.
  'Asia/Karachi': RamadanPlace('Karachi', 24.86, 67.01),
  'Asia/Kolkata': RamadanPlace('Delhi', 28.61, 77.21),
  'Asia/Calcutta': RamadanPlace('Delhi', 28.61, 77.21),
  'Asia/Dhaka': RamadanPlace('Dhaka', 23.81, 90.41),
  'Asia/Kabul': RamadanPlace('Kabul', 34.53, 69.17),
  'Asia/Colombo': RamadanPlace('Colombo', 6.93, 79.86),
  'Indian/Maldives': RamadanPlace('Malé', 4.18, 73.51),
  // The Gulf and the Middle East.
  'Asia/Riyadh': RamadanPlace('Riyadh', 24.71, 46.68),
  'Asia/Dubai': RamadanPlace('Dubai', 25.20, 55.27),
  'Asia/Qatar': RamadanPlace('Doha', 25.29, 51.53),
  'Asia/Kuwait': RamadanPlace('Kuwait City', 29.38, 47.99),
  'Asia/Bahrain': RamadanPlace('Manama', 26.23, 50.59),
  'Asia/Muscat': RamadanPlace('Muscat', 23.59, 58.41),
  'Asia/Aden': RamadanPlace('Aden', 12.79, 45.04),
  'Asia/Baghdad': RamadanPlace('Baghdad', 33.31, 44.36),
  'Asia/Amman': RamadanPlace('Amman', 31.95, 35.93),
  'Asia/Beirut': RamadanPlace('Beirut', 33.89, 35.50),
  'Asia/Damascus': RamadanPlace('Damascus', 33.51, 36.29),
  'Asia/Jerusalem': RamadanPlace('Jerusalem', 31.77, 35.21),
  'Asia/Gaza': RamadanPlace('Gaza', 31.50, 34.47),
  'Asia/Tehran': RamadanPlace('Tehran', 35.69, 51.39),
  'Europe/Istanbul': RamadanPlace('Istanbul', 41.01, 28.98),
  'Africa/Cairo': RamadanPlace('Cairo', 30.04, 31.24),
  'Africa/Casablanca': RamadanPlace('Casablanca', 33.57, -7.59),
  'Africa/Algiers': RamadanPlace('Algiers', 36.75, 3.06),
  'Africa/Tunis': RamadanPlace('Tunis', 36.81, 10.18),
  'Africa/Khartoum': RamadanPlace('Khartoum', 15.50, 32.56),
  'Africa/Lagos': RamadanPlace('Lagos', 6.52, 3.38),
  // South-east Asia.
  'Asia/Jakarta': RamadanPlace('Jakarta', -6.21, 106.85),
  'Asia/Kuala_Lumpur': RamadanPlace('Kuala Lumpur', 3.14, 101.69),
  'Asia/Singapore': RamadanPlace('Singapore', 1.35, 103.82),
  // The diaspora.
  'Europe/London': RamadanPlace('London', 51.51, -0.13),
  'Europe/Paris': RamadanPlace('Paris', 48.86, 2.35),
  'Europe/Berlin': RamadanPlace('Berlin', 52.52, 13.40),
  'Europe/Amsterdam': RamadanPlace('Amsterdam', 52.37, 4.90),
  'Europe/Brussels': RamadanPlace('Brussels', 50.85, 4.35),
  'Europe/Stockholm': RamadanPlace('Stockholm', 59.33, 18.07),
  'America/New_York': RamadanPlace('New York', 40.71, -74.01),
  'America/Toronto': RamadanPlace('Toronto', 43.65, -79.38),
  'America/Chicago': RamadanPlace('Chicago', 41.88, -87.63),
  'America/Denver': RamadanPlace('Denver', 39.74, -104.99),
  'America/Los_Angeles': RamadanPlace('Los Angeles', 34.05, -118.24),
  'Australia/Sydney': RamadanPlace('Sydney', -33.87, 151.21),
  'Australia/Melbourne': RamadanPlace('Melbourne', -37.81, 144.96),
};
