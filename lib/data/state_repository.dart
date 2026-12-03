import 'models.dart';
import 'refs.dart';

class StateRepository {
  const StateRepository();

  /// Live current readings (updates when the document changes in Firestore).
  Stream<Readings> watch() => greenhouseRef
      .collection('state')
      .doc('current')
      .snapshots()
      .map((s) => Readings.fromMap(s.data() ?? {}));
}
