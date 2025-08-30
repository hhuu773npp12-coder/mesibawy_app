// lib/features/provider/provider_dashboard.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/firebase_driver_service.dart';

class ProviderDashboard extends StatefulWidget {
  final String driverId;
  const ProviderDashboard({super.key, required this.driverId});

  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  final FirebaseDriverService _service = FirebaseDriverService();
  StreamSubscription<Position>? _sub;
  bool _sharing = false;

  Future<void> _start() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رجاءً فعّل خدمة الموقع')));
      }
      return;
    }
    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return;

    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5),
    ).listen((pos) {
      _service.updateLocation(widget.driverId, pos.latitude, pos.longitude);
    });
    setState(()=> _sharing = true);
  }

  Future<void> _stop() async {
    await _sub?.cancel();
    await _service.clearLocation(widget.driverId);
    setState(()=> _sharing = false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة السائق')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_sharing ? 'جاري مشاركة الموقع...' : 'الموقع غير مشارك'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _sharing ? _stop : _start, child: Text(_sharing ? 'إيقاف المشاركة' : 'بدء مشاركة الموقع'))
          ],
        ),
      ),
    );
  }
}
