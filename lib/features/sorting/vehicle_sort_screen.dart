
// lib/features/sorting/vehicle_sort_screen.dart
import 'package:flutter/material.dart';
import '../auth/provider_login.dart';

class VehicleSortScreen extends StatelessWidget {
  const VehicleSortScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      'صاحب التكسي',
      'صاحب التكتك',
      'صاحب كيا حمل',
      'صاحب ستوتة',
      'صاحب كيا نقل الركاب',
      'صاحب دراجة',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('هل أنت:')),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __)=> const Divider(height: 1),
        itemBuilder: (_, i)=> ListTile(
          title: Text(items[i]),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> ProviderLogin(role: items[i]))),
        ),
      ),
    );
  }
}
