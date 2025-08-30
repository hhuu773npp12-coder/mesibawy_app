import 'package:flutter/material.dart';
import '../../widgets/ui.dart';

// lib/screens/owner_register.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart';
import 'owner_home.dart';

class OwnerRegister extends StatefulWidget {
  const OwnerRegister({super.key});

  @override
  State<OwnerRegister> createState() => _OwnerRegisterState();
}

class _OwnerRegisterState extends State<OwnerRegister> {
  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();

  Future<void> _registerOwner() async {
    String ownerName = name.text.trim();
    String ownerPhone = phone.text.trim();

    if (ownerName.isEmpty || ownerPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال جميع البيانات")),
      );
      return;
    }

    if (!RegExp(r'^(07\d{9})$').hasMatch(ownerPhone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📵 الرجاء إدخال رقم عراقي صحيح")),
      );
      return;
    }

    // التحقق من العدد
    var snapshot =
        await FirebaseFirestore.instance.collection("owners").get();
    if (snapshot.docs.length >= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🚫 تم الوصول للحد الأقصى (2 مالك)")),
      );
      return;
    }

    // الحفظ في قاعدة البيانات
    await FirebaseFirestore.instance.collection("owners").add({
      "name": ownerName,
      "phone": ownerPhone,
      "createdAt": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ تم التسجيل بنجاح")),
    );

    // الانتقال مباشرة للواجهة الرئيسية
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OwnerHome()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل المالك')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            inputField('اسم المالك', name),
            const SizedBox(height: 8),
            inputField('رقم الهاتف العراقي', phone,
                inputType: TextInputType.phone),
            const SizedBox(height: 12),
            primaryButton('تسجيل', _registerOwner),
          ],
        ),
      ),
    );
  }
}
