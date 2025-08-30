import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'driver_register.dart';
import 'driver_code_input.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'driver_login.dart';
import 'driver_request_sent.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart'; // ✅ لاستدعاء LabeledField و primaryButton
import 'driver_register_screen.dart';
import 'driver_code_input_screen.dart';

class DriverLoginScreen extends StatefulWidget {
  const DriverLoginScreen({super.key});

  @override
  State<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends State<DriverLoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  Future<void> _loginDriver() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال الاسم ورقم الهاتف")),
      );
      return;
    }

    try {
      // ✅ التحقق من وجود السائق في قاعدة البيانات
      var snapshot = await FirebaseFirestore.instance
          .collection("drivers")
          .where("name", isEqualTo: name)
          .where("phone", isEqualTo: phone)
          .where("approved", isEqualTo: true) // فقط المقبولين من المشرف
          .get();

      if (snapshot.docs.isNotEmpty) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DriverCodeInputScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ البيانات غير صحيحة أو لم يتم قبول طلبك بعد")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("حدث خطأ: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول السائق")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              label: "الاسم",
              controller: _nameController,
              hintText: "أدخل اسمك الكامل",
            ),
            const SizedBox(height: 15),

            LabeledField(
              label: "رقم الهاتف",
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              hintText: "07XXXXXXXX",
            ),
            const SizedBox(height: 25),

            primaryButton("تسجيل الدخول", _loginDriver),
            const SizedBox(height: 15),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DriverRegisterScreen()),
                );
              },
              child: const Text("إنشاء حساب جديد"),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart'; // ✅ لاستدعاء LabeledField و primaryButton
import 'driver_request_sent_screen.dart';

class DriverRegisterScreen extends StatefulWidget {
  const DriverRegisterScreen({super.key});

  @override
  State<DriverRegisterScreen> createState() => _DriverRegisterScreenState();
}

class _DriverRegisterScreenState extends State<DriverRegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _bikeTypeController = TextEditingController();

  String? bikeImage;

  Future<void> _registerDriver() async {
    String name = _nameController.text.trim();
    String phone = _phoneController.text.trim();
    String bikeType = _bikeTypeController.text.trim();

    if (name.isEmpty || phone.isEmpty || bikeType.isEmpty || bikeImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ يرجى إدخال جميع البيانات")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection("drivers").add({
        "name": name,
        "phone": phone,
        "bikeType": bikeType,
        "bikeImage": bikeImage,
        "approved": false, // ✅ يحتاج موافقة المشرف
        "createdAt": FieldValue.serverTimestamp(),
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DriverRequestSentScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ خطأ أثناء التسجيل: $e")),
      );
    }
  }

  Future<void> _pickBikeImage() async {
    // ✅ TODO: استخدم image_picker لرفع الصورة الحقيقية
    setState(() {
      bikeImage = "sample_bike_image.jpg"; // مؤقتاً
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ تم اختيار صورة الدراجة")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل السائق")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            LabeledField(
              label: "الاسم",
              controller: _nameController,
              hintText: "أدخل اسمك الكامل",
            ),
            const SizedBox(height: 15),

            LabeledField(
              label: "رقم الهاتف",
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              hintText: "07XXXXXXXX",
            ),
            const SizedBox(height: 15),

            LabeledField(
              label: "نوع الدراجة",
              controller: _bikeTypeController,
              hintText: "مثال: ستوتة / دراجة نارية",
            ),
            const SizedBox(height: 15),

            primaryButton("📸 إضافة صورة الدراجة", _pickBikeImage),
            if (bikeImage != null) ...[
              const SizedBox(height: 10),
              Text("✅ تم اختيار صورة الدراجة", style: TextStyle(color: Colors.green)),
            ],
            const SizedBox(height: 25),

            primaryButton("🚀 التسجيل الآن", _registerDriver),
          ],
        ),
      ),
    );
  }
}


class DriverRequestSentScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تم إرسال الطلب")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "تم إرسال طلبك إلى المشرفين\nسوف يتم الاتصال بك لتوقيع العقد",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => DriverLoginScreen()),
                );
              },
              child: const Text("العودة إلى تسجيل الدخول"),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';

class DriverCodeInputScreen extends StatelessWidget {
  const DriverCodeInputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "أدخل الكود المكون من 4 أرقام",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "XXXX",
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                if (codeController.text == "4321") {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("✅ تم تسجيل الدخول بنجاح")),
                  );
                  // TODO: الانتقال إلى الصفحة الرئيسية للسائق
                  // Navigator.pushReplacement(context,
                  //   MaterialPageRoute(builder: (_) => DriverHomeScreen()));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("❌ الكود غير صحيح")),
                  );
                }
              },
              child: const Text("تأكيد"),
            ),
          ],
        ),
      ),
    );
  }
}
