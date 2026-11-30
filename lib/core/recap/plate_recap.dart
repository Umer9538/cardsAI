import '../models/models.dart';

/// A month of someone's own meal photographs, as one shareable frame.
///
/// The idea is Spotify Wrapped's — a personal recap made to be shared, which
/// in 2025 reached 200M people in a day and 500M shares — applied to the one
/// thing this app has that no other tracker does: the person's own photos of
/// their food. It is deliberately **photos and nothing else**. No calories, no
/// weight, no "best" or "worst" day, nothing to compare a body or an intake
/// against: research on young users of calorie trackers is that numbers and
/// comparison are where tracking turns harmful, and the advice is to favour a
/// photo journal over figures. The only numbers are how many plates and how
/// many days — what was logged, not what was eaten.
///
/// Pure, so what goes into the frame is pinned by `plate_recap_test`.
class PlateRecap {
  const PlateRecap({
    required this.month,
    required this.photos,
    required this.plates,
    required this.days,
  });

  /// The first of the month this recap is for.
  final DateTime month;

  /// The photographs in the frame, oldest first, spread across the month.
  final List<String> photos;

  /// Meals logged in the month, and the days that had at least one.
  final int plates;
  final int days;

  /// Photos a recap needs before it is offered. Fewer than this is a sparse
  /// grid that looks like a failure rather than a month.
  static const int minimumPhotos = 4;

  /// Photos in the frame: a 3 x 4 grid, which reads at a glance and fits a
  /// story-shaped share card.
  static const int framePhotos = 12;

  /// [month]'s recap from [meals], or null with too few photos to make one.
  static PlateRecap? forMonth(Iterable<Meal> meals, DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final inMonth = [
      for (final meal in meals)
        if (!meal.eatenAt.isBefore(start) && meal.eatenAt.isBefore(end)) meal,
    ]..sort((a, b) => a.eatenAt.compareTo(b.eatenAt));

    final withPhotos = [
      for (final meal in inMonth)
        if (meal.photoPath case final path? when path.isNotEmpty) path,
    ];
    if (withPhotos.length < minimumPhotos) return null;

    return PlateRecap(
      month: start,
      photos: spread(withPhotos, framePhotos),
      plates: inMonth.length,
      days: {
        for (final meal in inMonth)
          DateTime(meal.eatenAt.year, meal.eatenAt.month, meal.eatenAt.day),
      }.length,
    );
  }

  /// Up to [count] of [items], evenly spaced from first to last — a month
  /// rather than its first week.
  static List<T> spread<T>(List<T> items, int count) {
    if (items.length <= count) return List.of(items);
    return [
      for (var i = 0; i < count; i++)
        items[(i * (items.length - 1) / (count - 1)).round()],
    ];
  }

  /// "November".
  static String monthName(DateTime month) => const [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ][month.month - 1];

  /// The month a recap notification on [day] is about: the one just ended.
  static DateTime previousMonth(DateTime day) =>
      DateTime(day.year, day.month - 1);
}

/// When to send the monthly Plate Recap notification, or null for not yet.
///
/// 18:00 on the 1st, about the month just ended — only when that is inside
/// the week the reminders are planned for (they are re-planned on every
/// open, so it is picked up in time), and only when the month already has
/// enough photos for a recap: a notification that opens "Not enough plates
/// yet" is a let-down sent on purpose.
DateTime? recapDue(
  Iterable<Meal> meals,
  DateTime now, {
  required bool enabled,
  int horizonDays = 7,
}) {
  if (!enabled) return null;
  final at = DateTime(now.year, now.month + 1, 1, 18);
  if (at.difference(now) > Duration(days: horizonDays)) return null;
  return PlateRecap.forMonth(meals, now) == null ? null : at;
}
