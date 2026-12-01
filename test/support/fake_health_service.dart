import 'package:carbsai/core/health/glucose.dart';
import 'package:carbsai/core/health/health_ledger.dart';
import 'package:carbsai/core/health/health_records.dart';
import 'package:carbsai/core/health/health_service.dart';

/// A [HealthService] that keeps a little health store in memory.
///
/// The real one ends at a platform channel that does not exist under
/// `flutter test`, and the thing worth testing is not the channel — it is
/// whether a corrected meal ends up as one record or two. So this models the
/// store rather than recording calls: [records] is what Apple Health would be
/// showing, and a test that finds two of the same meal in it has found the bug
/// this whole feature has to avoid.
class FakeHealthService implements HealthService {
  HealthAvailability available = HealthAvailability.ready;

  /// What [hasPermissions] answers. Null is what a real iPhone answers.
  bool? permissions = true;

  /// What the permission sheet would come back with.
  bool grant = true;

  bool writeSucceeds = true;
  bool removeSucceeds = true;

  /// The store's contents: what is in Apple Health right now.
  final List<({HealthKind kind, HealthWrite write})> records = [];

  /// Every call, in order, so a test can assert that a delete came *before*
  /// the write that replaced it.
  final List<String> calls = [];

  int permissionRequests = 0;
  int installPrompts = 0;

  Iterable<HealthWrite> of(HealthKind kind) =>
      records.where((r) => r.kind == kind).map((r) => r.write);

  static HealthKind kindOf(HealthWrite write) => switch (write) {
        MealWrite() => HealthKind.meal,
        WaterWrite() => HealthKind.water,
        WeightWrite() => HealthKind.weight,
        WorkoutWrite() => HealthKind.workout,
      };

  @override
  Future<HealthAvailability> availability() async => available;

  @override
  Future<bool?> hasPermissions() async => permissions;

  @override
  Future<bool> requestPermissions() async {
    permissionRequests++;
    if (grant) permissions = true;
    return grant;
  }

  @override
  Future<bool> write(HealthWrite write) async {
    calls.add('write ${write.sourceId}');
    if (!writeSucceeds) return false;
    records.add((kind: kindOf(write), write: write));
    return true;
  }

  @override
  Future<bool> remove(HealthLedgerEntry entry) async {
    calls.add('remove ${entry.kind.name} ${entry.startMs}');
    if (!removeSucceeds) return false;
    // Both platforms delete by type and time window, and only ever reach data
    // this app wrote — so the fake does the same rather than deleting by id,
    // which is a key neither store has.
    records.removeWhere((r) =>
        r.kind == entry.kind &&
        r.write.start.millisecondsSinceEpoch >= entry.startMs &&
        r.write.start.millisecondsSinceEpoch <= entry.endMs);
    return true;
  }

  @override
  Future<void> promptInstall() async => installPrompts++;

  /// What the glucose sheet answers, and the readings the store holds.
  bool grantGlucose = true;
  final List<GlucoseReading> glucose = [];

  @override
  Future<bool> requestGlucose() async => grantGlucose;

  @override
  Future<List<GlucoseReading>> glucoseBetween(DateTime from, DateTime to) async =>
      [
        for (final r in glucose)
          if (!r.at.isBefore(from) && !r.at.isAfter(to)) r,
      ];
}
