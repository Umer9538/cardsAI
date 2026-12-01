import '../models/models.dart';

/// How the app talks in notifications — chosen by the person, in Settings.
///
/// The research on this audience is that tone preferences split: "friendly,
/// conversational" leads (40% of Gen Z in SimpleTexting's 2025 survey), a
/// sizeable minority want something with more personality, and *volume* — not
/// tone — is what makes people switch notifications off. So the person picks
/// the voice, and none of them sends more: the voice changes the words, never
/// how many or when.
///
/// Every voice keeps the rules the reminders have always kept, and
/// `notification_voice_test` holds each one to them: no guilt or streak words,
/// no number on the lock screen, no exclamation mark, a meal reminder that
/// says which meal or what to do. **Deadpan is dry, not mean** — Duolingo's
/// owl showed that a mascot pleading or panicking is guilt with a costume on,
/// and in a food app aimed partly at teenagers that is a line not to go near.
enum NotificationVoice {
  gentle('Gentle', 'Friendly and to the point.'),
  deadpan('Deadpan', 'Dry humour from the avocado.'),
  minimal('Minimal', 'Just the essentials.');

  const NotificationVoice(this.label, this.description);

  final String label;
  final String description;

  /// The stored name, or [gentle] for anything unknown — a value written by
  /// a later version must not stop reminders here.
  static NotificationVoice parse(String? name) {
    for (final voice in values) {
      if (voice.name == name) return voice;
    }
    return gentle;
  }
}

/// The words, per voice. Pure: keyed on the day of the year for rotation, so
/// a test can pin every line.
abstract final class VoiceCopy {
  /// A meal reminder's body for [slot] on [on].
  static String meal(MealSlot slot, NotificationVoice voice, DateTime on) {
    final lines = _meal[voice]![slot]!;
    return lines[_dayOfYear(on) % lines.length];
  }

  /// Every line a voice can use for [slot], for the copy tests.
  static List<String> mealLines(MealSlot slot, NotificationVoice voice) =>
      List.unmodifiable(_meal[voice]![slot]!);

  /// The evening nudge, sent only on a day with fewer than two meals logged.
  static String evening(NotificationVoice voice) => switch (voice) {
    NotificationVoice.gentle =>
      'Anything else to log from today? A full day tells you the most.',
    NotificationVoice.deadpan =>
      'Today’s diary has room for one more plate. The avocado is listening.',
    NotificationVoice.minimal => 'Anything else from today?',
  };

  /// Ramadan mode's suhoor reminder, before dawn. Nothing about the fast
  /// itself — whether and how someone fasts is theirs — only the meal.
  static String suhoor(NotificationVoice voice) => switch (voice) {
    NotificationVoice.gentle =>
      'Suhoor time. Something slow to see you through.',
    NotificationVoice.deadpan =>
      'Suhoor. The avocado is awake too, and no happier about it.',
    NotificationVoice.minimal => 'Suhoor.',
  };

  /// Ramadan mode's iftar reminder, once the fast is broken.
  static String iftar(NotificationVoice voice) => switch (voice) {
    NotificationVoice.gentle => 'Iftar mubarak. Snap your plate when you can.',
    NotificationVoice.deadpan =>
      'The dates have been eaten. The plate is next. Worth a photo.',
    NotificationVoice.minimal => 'Log your iftar.',
  };

  /// A water nudge.
  static String water(NotificationVoice voice) => switch (voice) {
    NotificationVoice.gentle => 'Time for a glass.',
    NotificationVoice.deadpan => 'Water. The original drink. Worth a glass.',
    NotificationVoice.minimal => 'Water.',
  };

  /// The weekly weigh-in.
  static String weighIn(NotificationVoice voice) => switch (voice) {
    NotificationVoice.gentle => 'Step on the scale to keep your trend moving.',
    NotificationVoice.deadpan => 'Scale o’clock. A data point, not a verdict.',
    NotificationVoice.minimal => 'Weigh-in.',
  };

  /// The monthly Plate Recap, on the 1st, about the month just ended.
  static String recap(NotificationVoice voice, String month) => switch (voice) {
    NotificationVoice.gentle => 'Your $month plates, in one frame.',
    NotificationVoice.deadpan =>
      'A month of $month plates walked into a gallery. Have a look.',
    NotificationVoice.minimal => '$month, on a plate.',
  };

  /// What the voice sounds like, for the picker in Settings.
  static String sample(NotificationVoice voice) =>
      meal(MealSlot.lunch, voice, DateTime(2026, 1, 1));

  static int _dayOfYear(DateTime day) =>
      day.difference(DateTime(day.year)).inDays;

  static const Map<NotificationVoice, Map<MealSlot, List<String>>> _meal = {
    // The wording the reminders shipped with, unchanged.
    NotificationVoice.gentle: {
      MealSlot.breakfast: [
        'Snap it before the plate is empty.',
        'One photo now, and breakfast is logged.',
        'A photo takes less time than remembering at noon.',
        'Point the camera at it and Carbs AI does the rest.',
      ],
      MealSlot.lunch: [
        'Snap your lunch before it disappears.',
        'One photo now, and lunch is logged.',
        'Quicker to photograph than to reconstruct tonight.',
        'Point the camera at it and Carbs AI does the rest.',
      ],
      MealSlot.dinner: [
        'Snap it while it is still on the plate.',
        'One photo now, and dinner is logged.',
        'A photo tonight saves rebuilding the day tomorrow.',
        'Point the camera at it and Carbs AI does the rest.',
      ],
      MealSlot.snack: ['One photo now, and it is logged.'],
    },
    NotificationVoice.deadpan: {
      MealSlot.breakfast: [
        'Breakfast exists. Allegedly. A photo would prove it.',
        'The avocado would like to see breakfast. For science.',
        'Snap breakfast. The avocado promises not to judge.',
        'Your camera and your breakfast should meet.',
      ],
      MealSlot.lunch: [
        'Lunch o’clock. Same bowl as yesterday?',
        'Snap your lunch. The avocado is curious, not nosy.',
        'Lunch is happening. The camera would like a word.',
        'A photo of lunch now beats a guess at midnight.',
      ],
      MealSlot.dinner: [
        'Dinner: photographed, or it did not happen.',
        'The avocado is pretending not to wait for dinner.',
        'Snap dinner before it becomes a memory.',
        'Dinner deserves a photo. Your camera agrees.',
      ],
      MealSlot.snack: ['Snack spotted. One photo and it is logged.'],
    },
    NotificationVoice.minimal: {
      MealSlot.breakfast: ['Breakfast. Snap it.'],
      MealSlot.lunch: ['Lunch. Snap it.'],
      MealSlot.dinner: ['Dinner. Snap it.'],
      MealSlot.snack: ['Snack. Snap it.'],
    },
  };
}
