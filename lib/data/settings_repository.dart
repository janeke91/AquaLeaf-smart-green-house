import 'models.dart';
import 'refs.dart';

class SettingsRepository {
  const SettingsRepository();

  Stream<Thresholds> watchThresholds() => greenhouseRef
      .collection('settings')
      .doc('thresholds')
      .snapshots()
      .map((s) => Thresholds.fromMap(s.data() ?? {}));

  /// Save one threshold (used by the sliders on the Control screen).
  Future<void> setThreshold(String field, num value) =>
      greenhouseRef.collection('settings').doc('thresholds').update({field: value});
  Future<void> setSchedule(List<String> times) =>
      greenhouseRef.collection('settings').doc('thresholds').update({'schedule': times});
}
