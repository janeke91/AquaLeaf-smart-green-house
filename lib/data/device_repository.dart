import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';
import 'refs.dart';

class DeviceRepository {
  const DeviceRepository();

  Stream<List<Device>> watchAll() => greenhouseRef
      .collection('devices')
      .snapshots()
      .map((q) => q.docs.map((d) => Device.fromDoc(d)).toList()
        ..sort((a, b) => a.id.compareTo(b.id)));

  /// Switch a device on or off and log the change in `events`.
  Future<void> setDevice(String id, bool isOn) async {
    await greenhouseRef.collection('devices').doc(id).update({
      'isOn': isOn,
      'mode': 'manual',
      'updatedBy': 'user',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await greenhouseRef.collection('events').add({
      'deviceId': id,
      'action': isOn ? 'on' : 'off',
      'source': 'user',
      'ts': FieldValue.serverTimestamp(),
    });
  }
}
