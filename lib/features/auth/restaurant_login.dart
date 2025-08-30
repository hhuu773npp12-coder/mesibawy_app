import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'restaurant_register.dart';
import 'restaurant_code.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'restaurant_pending.dart';
import 'package:flutter/material.dart';
import 'restaurant_login.dart';
// lib/screens/restaurant_login_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/ui.dart';
import 'restaurant_register_screen.dart';
import 'restaurant_code_screen.dart';

class RestaurantLoginScreen extends StatefulWidget {
  const RestaurantLoginScreen({super.key});

  @override
  State<RestaurantLoginScreen> createState() => _RestaurantLoginScreenState();
}

class _RestaurantLoginScreenState extends State<RestaurantLoginScreen> {
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  void _login() async {
    String owner = _ownerNameController.text.trim();
    String phone = _phoneController.text.trim();

    if (owner.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إدخال جميع الحقول")),
      );
      return;
    }

    var snapshot = await FirebaseFirestore.instance
        .collection("restaurants")
        .where("ownerName", isEqualTo: owner)
        .where("phone", isEqualTo: phone)
        .get();

    if (snapshot.docs.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RestaurantCodeScreen(phone: phone),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("المعلومات غير صحيحة")),
      );
    }
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RestaurantRegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل دخول صاحب المطعم")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            LabeledField(
              label: "اسم صاحب المطعم",
              controller: _ownerNameController,
            ),
            const SizedBox(height: 15),
            PhoneField(controller: _phoneController),
            const SizedBox(height: 25),
            primaryButton("تسجيل الدخول", _login),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _goToRegister,
              child: const Text("تسجيل مطعم جديد"),
            ),
          ],
        ),
      ),
    );
  }
}


// lib/screens/restaurant_register_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../widgets/ui.dart';
import 'restaurant_pending_screen.dart';

class RestaurantRegisterScreen extends StatefulWidget {
  const RestaurantRegisterScreen({super.key});

  @override
  State<RestaurantRegisterScreen> createState() =>
      _RestaurantRegisterScreenState();
}

class _RestaurantRegisterScreenState extends State<RestaurantRegisterScreen> {
  final TextEditingController _restaurantNameController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  File? _licenseImage;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _licenseImage = File(picked.path);
      });
    }
  }

  Future<void> _register() async {
    String restaurant = _restaurantNameController.text.trim();
    String owner = _ownerNameController.text.trim();
    String phone = _phoneController.text.trim();

    if (restaurant.isEmpty || owner.isEmpty || phone.isEmpty || _licenseImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى إدخال جميع البيانات")),
      );
      return;
    }

    await FirebaseFirestore.instance.collection("restaurants").add({
      "restaurantName": restaurant,
      "ownerName": owner,
      "phone": phone,
      "licenseImage": _licenseImage!.path, // لاحقاً: ترفع إلى Firebase Storage
      "status": "pending",
      "createdAt": FieldValue.serverTimestamp(),
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RestaurantPendingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تسجيل مطعم جديد")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                label: "اسم المطعم",
                controller: _restaurantNameController,
              ),
              const SizedBox(height: 15),
              LabeledField(
                label: "اسم صاحب المطعم",
                controller: _ownerNameController,
              ),
              const SizedBox(height: 15),
              PhoneField(controller: _phoneController),
              const SizedBox(height: 20),
              Text("صورة الإجازة", style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              _licenseImage == null
                  ? const Text("لم يتم اختيار صورة")
                  : Image.file(_licenseImage!, height: 120),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo),
                label: const Text("إضافة صورة الإجازة"),
              ),
              const SizedBox(height: 20),
              primaryButton("تسجيل", _register),
            ],
          ),
        ),
      ),
    );
  }
}



class RestaurantPendingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("طلب قيد المراجعة")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "تم إرسال طلبك إلى المشرفين\nسوف يتم الاتصال بك لتوقيع عقد مع الشركة",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => RestaurantLoginScreen()),
                );
              },
              child: const Text("العودة لتسجيل الدخول"),
            ),
          ],
        ),
      ),
    );
  }
}


// lib/screens/restaurant_code_screen.dart
import 'package:flutter/material.dart';
import '../widgets/ui.dart';

class RestaurantCodeScreen extends StatefulWidget {
  final String phone;
  const RestaurantCodeScreen({super.key, required this.phone});

  @override
  State<RestaurantCodeScreen> createState() => _RestaurantCodeScreenState();
}

class _RestaurantCodeScreenState extends State<RestaurantCodeScreen> {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  void _verifyCode() {
    String code = _controllers.map((c) => c.text).join();
    if (code.length == 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ تم التحقق من الكود")),
      );
      // TODO: هنا تنقله للواجهة الرئيسية للمطعم
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ الكود غير صحيح")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إدخال الكود")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("أدخل الكود المرسل إلى: ${widget.phone}"),
            const SizedBox(height: 20),
            CodeInput(controllers: _controllers),
            const SizedBox(height: 20),
            primaryButton("تأكيد", _verifyCode),
          ],
        ),
      ),
    );
  }
}
