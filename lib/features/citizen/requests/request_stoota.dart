// lib/features/citizen/requests/request_taxi.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../widgets/ui.dart';
import '../../../services/fare_calculator.dart';
import '../../orders/order_tracking_screen.dart';

class RequestTaxi extends StatefulWidget {
  const RequestTaxi({super.key});
  @override
  State<RequestTaxi> createState() => _RequestTaxiState();
}

class _RequestTaxiState extends State<RequestTaxi> {
  final name = TextEditingController();
  final phone = TextEditingController();
  LatLng? origin;
  LatLng? destination;
  int? fare;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلب ستوتة  ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          LabeledField('الاسم', name),
          const SizedBox(height: 8),
          LabeledField('رقم الهاتف العراقي', phone, keyboardType: TextInputType.phone),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: (){
              setState(()=> origin = const LatLng(32.788, 44.3)); // نقطة افتراضية
            }, child: Text(origin==null ? 'تحديد نقطة الانطلاق' : 'تم التحديد'))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(onPressed: (){
              setState(()=> destination = const LatLng(32.78, 44.31));
            }, child: Text(destination==null ? 'تحديد الوجهة' : 'تم التحديد'))),
          ]),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: (){
            // مسافة افتراضية 3.2 كم لأغراض العرض
            final meters = 3200;
            final price = FareCalculator.taxi(meters);
            setState(()=> fare = price.toInt());
          }, child: const Text('حساب السعر')),
          if (fare!=null) Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text('السعر: $fare د.ع'),
          ),
          const SizedBox(height: 8),
          if (origin!=null && destination!=null && fare!=null) primaryButton('تأكيد الطلب', (){
            Navigator.push(context, MaterialPageRoute(builder: (_)=> OrderTrackingScreen(
              origin: origin!, destination: destination!, driverId: 'driver_demo_0770',
              price: fare!, commission: (fare!*0.1).round(),
            )));
          }),
        ]),
      ),
    );
  }
}
