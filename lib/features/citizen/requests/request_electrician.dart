
// lib/features/citizen/requests/request_electrician.dart
import 'package:flutter/material.dart';
import '../../../widgets/ui.dart';
import '../../../services/fare_calculator.dart';

class RequestElectrician extends StatefulWidget {
  const RequestElectrician({super.key});
  @override
  State<RequestElectrician> createState() => _RequestElectricianState();
}

class _RequestElectricianState extends State<RequestElectrician> {
  final name = TextEditingController();
  final details = TextEditingController();
  int workers = 0;
  int price = 50000;

  void _calc() {
    setState(() => price = FareCalculator.craftsmanBase(workers));
  }

  @override
  Widget build(BuildContext context) {
    _calc();
    return Scaffold(
      appBar: AppBar(title: const Text('طلب كهربائي')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          LabeledField('الاسم', name),
          const SizedBox(height: 8),
          LabeledField('تفاصيل العمل', details, maxLines: 4),
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: Text('عدد العمال:')),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('فقط كهربائي'), selected: workers==0, onSelected: (_){ workers=0; _calc(); }),
            ChoiceChip(label: const Text('مع عامل'), selected: workers==1, onSelected: (_){ workers=1; _calc(); }),
            ChoiceChip(label: const Text('مع عاملان'), selected: workers==2, onSelected: (_){ workers=2; _calc(); }),
          ]),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: Text('السعر التقديري: $price د.ع')),
          const SizedBox(height: 12),
          primaryButton('اطلب الآن', (){
            showDialog(context: context, builder: (_)=> AlertDialog(
              content: const Text('تم إرسال طلبك، سيتم الاتصال بك لتأكيد الطلب.'),
              actions: [TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('رجوع'))],
            ));
          }),
          const SizedBox(height: 8),
          const Text('ملاحظة: السعر لا يشمل المواد'),
        ]),
      ),
    );
  }
}
