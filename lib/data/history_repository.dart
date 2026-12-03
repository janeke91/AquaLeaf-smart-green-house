import 'dart:async';
import 'models.dart';
import 'refs.dart';

class HistoryRepository {
  const HistoryRepository();

  /// All stored history points (the seed script writes 7 days), oldest first.
  Future<List<HistoryPoint>> loadAll() async {
    final q = await greenhouseRef.collection('history').orderBy('ts').get();
    return q.docs.map((d) => HistoryPoint.fromMap(d.data())).toList();
  }

  /// Live stream: emits again whenever a new reading arrives.
  Stream<List<HistoryPoint>> watchAll() => greenhouseRef
      .collection('history')
      .orderBy('ts')
      .snapshots()
      .map((q) => q.docs.map((d) => HistoryPoint.fromMap(d.data())).toList());
}
