// lib/features/auth/provider_login.dart
import 'package:flutter/material.dart';
import '../provider/provider_dashboard.dart';
import '../../widgets/ui.dart';

class ProviderLogin extends StatefulWidget {
  final String role;
  const ProviderLogin({super.key, required this.role});

  @override
  State<ProviderLogin> createState() => _ProviderLoginState();
}

class _ProviderLoginState extends State<ProviderLogin> {
  final name = TextEditingController();
  final phone = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تسجيل دخول ${widget.role}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          LabeledField('الاسم', name),
          const SizedBox(height: 8),
          LabeledField('رقم الهاتف', phone, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          primaryButton('تسجيل', () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=> ProviderDashboard(driverId: phone.text.isEmpty ? 'driver_demo' : phone.text)));
          }),
        ]),
      ),
    );
  }
}