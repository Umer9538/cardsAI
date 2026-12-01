/// Blood glucose around a meal, read from the phone's health store — what a
/// CGM (Dexcom, Libre) or a meter app has already written there.
///
/// The research behind this: people with diabetes ask a food app for the
/// thing a diary alone cannot show them, which is what a meal *did*. They
/// are equally clear that an AI carb figure is not a dosing tool. So this
/// shows readings and nothing else — no advice, no target ranges, no
/// "spike" judgement, no insulin — and the readings never leave the phone:
/// they are read when a meal is opened, drawn, and dropped.
library;

/// One reading, in mg/dL (the unit both health stores normalise to).
class GlucoseReading {
  const GlucoseReading(this.at, this.mgdl);
  final DateTime at;
  final double mgdl;
}

enum GlucoseUnit {
  mgdl('mg/dL'),
  mmol('mmol/L');

  const GlucoseUnit(this.label);
  final String label;

  /// mmol/L where that is what clinics and meters use; mg/dL everywhere
  /// else, which includes Pakistan, India, the Gulf and the United States.
  static GlucoseUnit forCountry(String? country) =>
      _mmolCountries.contains(country?.toUpperCase())
      ? GlucoseUnit.mmol
      : GlucoseUnit.mgdl;

  static const _mmolCountries = {
    'GB', 'IE', 'AU', 'NZ', 'CA', 'ZA', 'SE', 'NO', 'DK', 'FI', 'IS', 'NL',
    'CH', 'CZ', 'SK', 'HU', 'SI', 'HR', 'RU', 'UA', 'KZ', 'CN', 'HK', 'MY',
    'SG', 'EE', 'LV', 'LT', 'JM', 'TT',
  };

  /// "98" or "5.4".
  String format(double mgdl) => this == GlucoseUnit.mgdl
      ? mgdl.round().toString()
      : (mgdl / 18.0182).toStringAsFixed(1);
}

/// The readings that say what one meal did: the last one before it, and the
/// highest in the [after] window that follows.
class GlucoseAroundMeal {
  const GlucoseAroundMeal({this.before, this.peak});

  final GlucoseReading? before;
  final GlucoseReading? peak;

  /// How far before the meal a reading still counts as "before".
  static const Duration lead = Duration(minutes: 45);

  /// How long after the meal its peak is looked for.
  static const Duration after = Duration(hours: 3);

  bool get isEmpty => before == null && peak == null;

  /// Minutes from [eatenAt] to the peak.
  int? peakMinutesAfter(DateTime eatenAt) =>
      peak?.at.difference(eatenAt).inMinutes;

  static GlucoseAroundMeal of(
    Iterable<GlucoseReading> readings,
    DateTime eatenAt,
  ) {
    GlucoseReading? before;
    GlucoseReading? peak;
    for (final r in readings) {
      if (!r.at.isAfter(eatenAt) && eatenAt.difference(r.at) <= lead) {
        if (before == null || r.at.isAfter(before.at)) before = r;
      } else if (r.at.isAfter(eatenAt) && r.at.difference(eatenAt) <= after) {
        if (peak == null || r.mgdl > peak.mgdl) peak = r;
      }
    }
    return GlucoseAroundMeal(before: before, peak: peak);
  }

  /// One line for the meal sheet, or null with nothing to say.
  /// "Glucose 98 before, 162 at its highest, 55 min after (mg/dL)".
  String? describe(DateTime eatenAt, GlucoseUnit unit) {
    if (isEmpty) return null;
    final parts = <String>[
      if (before != null) '${unit.format(before!.mgdl)} before',
      if (peak != null)
        '${unit.format(peak!.mgdl)} at its highest, '
            '${peakMinutesAfter(eatenAt)} min after',
    ];
    return 'Glucose ${parts.join(', ')} (${unit.label})';
  }
}
