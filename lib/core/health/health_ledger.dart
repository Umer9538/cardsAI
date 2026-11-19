import 'package:flutter/foundation.dart';

import 'health_records.dart';

/// Which family of records a ledger entry stands for, so a removal knows what
/// to delete without re-reading the diary entry that is already gone.
enum HealthKind { meal, water, weight, workout }

/// One record this app has put into the platform health store.
@immutable
class HealthLedgerEntry {
  const HealthLedgerEntry({
    required this.kind,
    required this.fingerprint,
    required this.startMs,
    required this.endMs,
  });

  final HealthKind kind;

  /// What was written, from [HealthWrite.fingerprint]. Compared rather than
  /// trusted: equal means "already there, leave it alone".
  final String fingerprint;

  /// The exact window the samples occupy, kept because a removal has to name
  /// it and the diary entry may no longer exist to ask.
  final int startMs;
  final int endMs;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'fp': fingerprint,
        'from': startMs,
        'to': endMs,
      };

  static HealthLedgerEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = raw.cast<String, dynamic>();
    final kind = HealthKind.values
        .where((k) => k.name == json['kind'])
        .firstOrNull;
    final fingerprint = json['fp'];
    final from = json['from'];
    final to = json['to'];
    if (kind == null || fingerprint is! String || from is! int || to is! int) {
      return null;
    }
    return HealthLedgerEntry(
      kind: kind,
      fingerprint: fingerprint,
      startMs: from,
      endMs: to,
    );
  }
}

/// What has already been written, keyed by the diary entry's own id.
///
/// **This is the only thing stopping duplicate samples on iPhone.** Health
/// Connect de-duplicates by `clientRecordId` on the platform's own side, so on
/// Android the ledger is belt and braces; HealthKit has no such key, so a
/// second write of the same meal there is a second meal, and somebody's day
/// reads 4,000 kcal because they corrected a portion.
///
/// Device-scoped on purpose. The health store is this handset's — the samples
/// written on a phone are not on the tablet — so a ledger synced through the
/// account would claim records that this device never wrote and silently skip
/// them forever.
@immutable
class HealthLedger {
  const HealthLedger(this.entries);

  static const HealthLedger empty = HealthLedger({});

  final Map<String, HealthLedgerEntry> entries;

  /// The most entries kept. At four meals, six drinks and a weigh-in a day
  /// this is about a year, in roughly a hundred kilobytes of preferences.
  /// Older entries fall off oldest-window-first; the only consequence is that
  /// a diary entry older than that, if it were ever edited, would be written
  /// again rather than replaced.
  static const int maxEntries = 2000;

  HealthLedgerEntry? operator [](String sourceId) => entries[sourceId];

  /// True when [write] is already in the store, unchanged, and can be skipped.
  bool holds(HealthWrite write) =>
      entries[write.sourceId]?.fingerprint == write.fingerprint;

  HealthLedger recording(
    String sourceId,
    HealthKind kind,
    HealthWrite write,
  ) =>
      HealthLedger({
        ...entries,
        sourceId: HealthLedgerEntry(
          kind: kind,
          fingerprint: write.fingerprint,
          startMs: write.start.millisecondsSinceEpoch,
          endMs: write.end.millisecondsSinceEpoch,
        ),
      });

  HealthLedger forgetting(Iterable<String> sourceIds) {
    final next = Map<String, HealthLedgerEntry>.of(entries);
    for (final id in sourceIds) {
      next.remove(id);
    }
    return HealthLedger(next);
  }

  /// Ids this ledger holds for [kind] whose window starts inside
  /// [from]..[to] — the set a reconcile pass compares against the diary, so a
  /// meal someone deleted can be taken out of the health store too.
  Iterable<String> idsIn(HealthKind kind, DateTime from, DateTime to) {
    final fromMs = from.millisecondsSinceEpoch;
    final toMs = to.millisecondsSinceEpoch;
    return entries.entries
        .where((e) =>
            e.value.kind == kind &&
            e.value.startMs >= fromMs &&
            e.value.startMs <= toMs)
        .map((e) => e.key);
  }

  /// Trimmed to [maxEntries], keeping the most recent windows.
  HealthLedger pruned() {
    if (entries.length <= maxEntries) return this;
    final sorted = entries.entries.toList()
      ..sort((a, b) => b.value.startMs.compareTo(a.value.startMs));
    return HealthLedger(
      Map.fromEntries(sorted.take(maxEntries)),
    );
  }

  Map<String, dynamic> toJson() =>
      {for (final e in entries.entries) e.key: e.value.toJson()};

  factory HealthLedger.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    final out = <String, HealthLedgerEntry>{};
    for (final entry in json.entries) {
      final value = HealthLedgerEntry.fromJson(entry.value);
      // A record written by an incompatible build is dropped rather than
      // guessed at. The cost is one duplicate sample for that entry; the cost
      // of guessing is a delete aimed at the wrong window.
      if (value != null) out[entry.key] = value;
    }
    return HealthLedger(out);
  }
}
