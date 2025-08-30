// lib/features/sorting/first_sort_screen.dart
import 'package:flutter/material.dart';
import '../auth/citizen_login.dart';
import '../sorting/admin_sort_screen.dart';
import '../sorting/vehicle_sort_screen.dart';
import '../sorting/crafts_sort_screen.dart';
import '../auth/restaurant_login.dart';

class FirstSortScreen extends StatelessWidget {
  const FirstSortScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('مواطن', Icons.person, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CitizenLogin()))),
      ('أدمن', Icons.admin_panel_settings, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminSortScreen()))),
      ('صاحب مركبة', Icons.local_taxi, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VehicleSortScreen()))),
      ('صاحب حرفة', Icons.build, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CraftsSortScreen()))),
      ('صاحب مطعم', Icons.restaurant, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestaurantLogin()))),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('اختيار نوع المستخدم')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: items.map((e) => Card(
          child: InkWell(onTap: e.$3, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(e.$2, size: 48),
            const SizedBox(height: 8),
            Text(e.$1),
          ]))),
        )).toList(),
      ),
    );
  }
}
