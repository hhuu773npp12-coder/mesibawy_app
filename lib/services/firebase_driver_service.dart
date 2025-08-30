// lib/services/firebase_driver_service.dart
import 'package:firebase_database/firebase_database.dart';

class FirebaseDriverService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  DatabaseReference driverLocationRef(String driverId) =>
      _db.ref('drivers/$driverId/location');

  Future<void> updateLocation(String driverId, double lat, double lng) async {
    await driverLocationRef(driverId).set({
      'lat': lat,
      'lng': lng,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> clearLocation(String driverId) async {
    await driverLocationRef(driverId).remove();
  }

  Stream<Map<String, dynamic>?> listenToDriver(String driverId) {
    return driverLocationRef(driverId).onValue.map((event) {
      final data = event.snapshot.value;
      if (data is Map) {
        return {
          'lat': (data['lat'] as num).toDouble(),
          'lng': (data['lng'] as num).toDouble(),
          'ts': data['ts'],
        };
      }
      return null;
    });
  }
}
