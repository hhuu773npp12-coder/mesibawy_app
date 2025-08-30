// lib/features/splash/splash_screen.dart
import 'package:flutter/material.dart';
import '../sorting/first_sort_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const FirstSortScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text('مسيباوي', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text('تم إنشاء التطبيق من قبل مجموعة الحسن للبرمجيات والتقنيات الدقيقة ومنظومات الطاقة المتجددة', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
