import 'models.dart';
import 'refs.dart';

class AlertsRepository {
  const AlertsRepository();

  Stream<List<AlertItem>> watch() => greenhouseRef
      .collection('alerts')
      .orderBy('ts', descending: true)
      .snapshots()
      .map((q) => q.docs.map((d) => AlertItem.fromDoc(d)).toList());
}
