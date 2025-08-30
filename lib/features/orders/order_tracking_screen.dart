// lib/features/orders/order_tracking_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/firebase_driver_service.dart';

class OrderTrackingScreen extends StatefulWidget {
  final LatLng origin;
  final LatLng destination;
  final String driverId;
  final int price;
  final int commission;
  const OrderTrackingScreen({
    super.key,
    required this.origin,
    required this.destination,
    required this.driverId,
    required this.price,
    required this.commission,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  GoogleMapController? _map;
  final FirebaseDriverService _service = FirebaseDriverService();
  StreamSubscription<Map<String, dynamic>?>? _sub;
  LatLng? _driverPos;

  @override
  void initState() {
    super.initState();
    _sub = _service.listenToDriver(widget.driverId).listen((data) {
      if (data == null) return;
      final pos = LatLng(data['lat'], data['lng']);
      setState(()=> _driverPos = pos);
      if (_map != null) {
        _map!.animateCamera(CameraUpdate.newLatLng(pos));
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{
      Marker(markerId: const MarkerId('origin'), position: widget.origin, infoWindow: const InfoWindow(title: 'الانطلاق')),
      Marker(markerId: const MarkerId('dest'), position: widget.destination, infoWindow: const InfoWindow(title: 'الوجهة')),
    };
    if (_driverPos != null) {
      markers.add(Marker(markerId: const MarkerId('driver'), position: _driverPos!, icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure), infoWindow: const InfoWindow(title: 'السائق')));
    }

    return Scaffold(
      appBar: AppBar(title: Text('متابعة الطلب - السعر ${widget.price} د.ع (العمولة ${widget.commission})')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: widget.origin, zoom: 14),
        onMapCreated: (c)=> _map = c,
        markers: markers,
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
      ),
    );
  }
}
