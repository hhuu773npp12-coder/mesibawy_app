// lib/features/citizen/requests/request_solar.dart
import 'package:flutter/material.dart';
import '../../../widgets/ui.dart';

class RequestSolar extends StatefulWidget {
  const RequestSolar({super.key});
  @override
  State<RequestSolar> createState() => _RequestSolarState();
}

class _RequestSolarState extends State<RequestSolar> {
  final name = TextEditingController();
  final amperDay = TextEditingController();
  final amperNight = TextEditingController();
  final brand = TextEditingController();
  final phone = TextEditingController();
  bool chooseBrand = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلب منظومة طاقة شمسية')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const Text('ملاحظة: نستخدم فقط ماركات درجة أولى، لا نتعامل بالتجاري.'),
          const SizedBox(height: 12),
          LabeledField('الاسم', name),
          const SizedBox(height: 8),
          LabeledField('الأمبيرية - نهاري', amperDay, keyboardType: TextInputType.number),
          const SizedBox(height: 8),
          LabeledField('الأمبيرية - ليلي', amperNight, keyboardType: TextInputType.number),
          const SizedBox(height: 8),
          Row(children: [
            const Text('هل ترغب بماركة محددة؟'),
            const SizedBox(width: 12),
            Switch(value: chooseBrand, onChanged: (v)=> setState(()=> chooseBrand = v)),
          ]),
          if (chooseBrand) ...[
            const SizedBox(height: 8),
            LabeledField('أدخل الماركة', brand),
          ],
          const SizedBox(height: 8),
          LabeledField('رقم الهاتف العراقي', phone, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          primaryButton('تأكيد الطلب', (){
            showDialog(context: context, builder: (_)=> AlertDialog(
              content: const Text('تم إرسال طلبك، سيتم الاتصال بك قريبًا لتأكيد الطلب.'),
              actions: [TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('حسناً'))],
            ));
          }),
        ]),
      ),
    );
  }
}
