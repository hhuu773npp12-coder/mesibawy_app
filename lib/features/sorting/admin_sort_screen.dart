// lib/features/sorting/admin_sort_screen.dart
import 'package:flutter/material.dart';
import '../auth/admin_register.dart';
import '../auth/owner_register.dart';

class AdminSortScreen extends StatelessWidget {
  const AdminSortScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فرز الأدمن')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          ListTile(leading: const Icon(Icons.admin_panel_settings), title: const Text('مشرف (أدمن)'),
            onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const AdminRegister()))),
          ListTile(leading: const Icon(Icons.verified_user), title: const Text('مالك'),
            onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const OwnerRegister()))),
        ]),
      ),
    );
  }
}
