import 'package:cloud_firestore/cloud_firestore.dart';

double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;
DateTime? _t(dynamic v) => v is Timestamp ? v.toDate() : null;

/// greenhouses/{id}/state/current
class Readings {
  final double airTemp;
  final double airHumidity;
  final double soilMoisture;
  final double lightLux;
  final double poolPh;
  final double poolChlorine;
  final double poolWaterTemp;
  final DateTime? updatedAt;

  const Readings({
    required this.airTemp,
    required this.airHumidity,
    required this.soilMoisture,
    required this.lightLux,
    required this.poolPh,
    required this.poolChlorine,
    required this.poolWaterTemp,
    required this.updatedAt,
  });

  factory Readings.fromMap(Map<String, dynamic> m) => Readings(
        airTemp: _d(m['airTemp']),
        airHumidity: _d(m['airHumidity']),
        soilMoisture: _d(m['soilMoisture']),
        lightLux: _d(m['lightLux']),
        poolPh: _d(m['poolPh']),
        poolChlorine: _d(m['poolChlorine']),
        poolWaterTemp: _d(m['poolWaterTemp']),
        updatedAt: DateTime.now(), // when the app received these values
      );
}

/// greenhouses/{id}/devices/{deviceId}
class Device {
  final String id;
  final bool isOn;
  final String mode;

  const Device({required this.id, required this.isOn, required this.mode});

  factory Device.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Device(
      id: d.id,
      isOn: m['isOn'] == true,
      mode: (m['mode'] ?? 'manual') as String,
    );
  }
}

/// greenhouses/{id}/settings/thresholds
class Thresholds {
  final double airTempMin;
  final double airTempMax;
  final double soilMoistureMin;
  final double airHumidityMax;
  final double poolPhMin;
  final double poolPhMax;
  final double irrigationMinutes;
  final List<String> schedule;
  final double waterTariff;
  final double energyTariff;

  const Thresholds({
    required this.airTempMin,
    required this.airTempMax,
    required this.soilMoistureMin,
    required this.airHumidityMax,
    required this.poolPhMin,
    required this.poolPhMax,
    required this.irrigationMinutes,
    required this.schedule,
    this.waterTariff = 90,
    this.energyTariff = 25,
  });

  factory Thresholds.fromMap(Map<String, dynamic> m) => Thresholds(
        airTempMin: _d(m['airTempMin']),
        airTempMax: _d(m['airTempMax']),
        soilMoistureMin: _d(m['soilMoistureMin']),
        airHumidityMax: _d(m['airHumidityMax']),
        poolPhMin: _d(m['poolPhMin']),
        poolPhMax: _d(m['poolPhMax']),
        irrigationMinutes: _d(m['irrigationMinutes']),
        schedule: ((m['schedule'] as List?) ?? const []).map((e) => '$e').toList(),
        waterTariff: (m['waterTariff'] as num?)?.toDouble() ?? 90,
        energyTariff: (m['energyTariff'] as num?)?.toDouble() ?? 25,
      );
}

/// greenhouses/{id}/history/{autoId}
class HistoryPoint {
  final DateTime ts;
  final double airTemp;
  final double airHumidity;
  final double soilMoisture;
  final double poolPh;
  final double waterUsedL;
  final double energyKwh;

  const HistoryPoint({
    required this.ts,
    required this.airTemp,
    required this.airHumidity,
    required this.soilMoisture,
    required this.poolPh,
    this.waterUsedL = 0,
    this.energyKwh = 0,
  });

  factory HistoryPoint.fromMap(Map<String, dynamic> m) => HistoryPoint(
        ts: _t(m['ts']) ?? DateTime.now(),
        airTemp: _d(m['airTemp']),
        airHumidity: _d(m['airHumidity']),
        soilMoisture: _d(m['soilMoisture']),
        poolPh: _d(m['poolPh']),
        waterUsedL: _d(m['waterUsedL']),
        energyKwh: _d(m['energyKwh']),
      );
}

/// greenhouses/{id}/alerts/{autoId}
class AlertItem {
  final String id;
  final String type;
  final String severity;
  final String message;
  final DateTime? ts;
  final bool isActive;

  const AlertItem({
    required this.id,
    required this.type,
    required this.severity,
    required this.message,
    required this.ts,
    required this.isActive,
  });

  factory AlertItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AlertItem(
      id: d.id,
      type: (m['type'] ?? '') as String,
      severity: (m['severity'] ?? 'info') as String,
      message: (m['message'] ?? '') as String,
      ts: _t(m['ts']),
      isActive: m['isActive'] == true,
    );
  }
}
